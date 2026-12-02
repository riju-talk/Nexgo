import { AsyncLocalStorage } from 'node:async_hooks';

/**
 * Shared brake for calls to a courier aggregator. Many bookings run at once (the queues start dozens), and the aggregator answers HTTP 429 when it is
 * asked for too much. This lets a lot of calls run side by side. When a burst of 429s comes, the allowance is halved ONCE for that burst (a burst
 * of eight 429s is one signal, not eight), and after a few quiet seconds it grows back quickly (x1.5 every few good calls) up to the ceiling.
 * A 5xx from a struggling aggregator is a softer signal (-25%): one stray 502 used to halve a 1,000-order batch for many seconds.
 *
 * Two lanes. Bookings, cancels and anything a person waits for use the normal lane. Background work (routing codes for labels, the tracking poll,
 * weight-dispute import, balance checks) runs inside `inBackground()` and only gets a slot when no normal call is waiting, and never more than half
 * of the allowance: measured on a 1,000-order batch, the label routing lookup alone was a quarter of all calls and made every booking wait for a slot.
 */
const background = new AsyncLocalStorage<boolean>();
/** Runs `fn` with every aggregator call inside it in the background lane. */
export const inBackground = <T>(fn: () => Promise<T>): Promise<T> => background.run(true, fn);

export class AdaptiveLimiter {
  private active = 0;
  private lowActive = 0;
  private allowed: number;
  private okStreak = 0;
  private lastTooMany = 0;
  private readonly waiters: Array<() => void> = [];
  private readonly lowWaiters: Array<() => void> = [];

  constructor(private readonly max: number, private readonly min = 4, start = 24, private readonly now: () => number = Date.now) {
    this.allowed = Math.max(min, Math.min(start, max));
  }

  private lowRoom() { return this.active < this.allowed && this.lowActive < Math.max(1, Math.floor(this.allowed / 2)) && !this.waiters.length; }

  /** Runs `fn` as soon as a slot is free (first come, first served; background work only after every waiting normal call). */
  async run<T>(fn: () => Promise<T>): Promise<T> {
    const low = background.getStore() === true;
    if (low) {
      if (this.lowRoom()) { this.active += 1; this.lowActive += 1; }
      else await new Promise<void>((resolve) => this.lowWaiters.push(resolve));
    } else if (this.active >= this.allowed) await new Promise<void>((resolve) => this.waiters.push(resolve));
    else this.active += 1;
    try { return await fn(); }
    finally { this.active -= 1; if (low) this.lowActive -= 1; this.drain(); }
  }

  /** The aggregator said "too many requests": halve the allowance (never below the floor), at most once per 1.5 s so a whole burst counts once. */
  tooMany() { this.backOff(0.5); }

  /** The aggregator answered 5xx (it is struggling, not refusing): ease off by a quarter, once per burst. */
  strained() { this.backOff(0.75); }

  private backOff(factor: number) {
    const t = this.now();
    if (t - this.lastTooMany < 1500) return;
    this.lastTooMany = t;
    this.allowed = Math.max(this.min, Math.floor(this.allowed * factor));
    this.okStreak = 0;
  }

  /** A call went through: after a few good calls and a quiet pause since the last 429, grow by half again (never above the ceiling). */
  ok() {
    this.okStreak += 1;
    if (this.okStreak >= 5 && this.allowed < this.max && this.now() - this.lastTooMany > 3000) {
      this.allowed = Math.min(this.max, Math.ceil(this.allowed * 1.5));
      this.okStreak = 0;
      this.drain();
    }
  }

  get state() { return { allowed: this.allowed, active: this.active, waiting: this.waiters.length, background: this.lowActive, backgroundWaiting: this.lowWaiters.length }; }

  // Hands freed slots to waiting calls, normal ones first. A slot is counted for the waiter here, so `run` does not count it twice.
  private drain() {
    while (this.active < this.allowed && this.waiters.length) { this.active += 1; this.waiters.shift()!(); }
    while (this.lowWaiters.length && this.lowRoom()) { this.active += 1; this.lowActive += 1; this.lowWaiters.shift()!(); }
  }
}
