import type { CourierAdapter } from '../types.js';
import type { Mapped } from '../../lib/trackingIngest.js';

/**
 * An aggregator plugin is everything NEXGO needs to talk to one courier aggregator (Lorrigo, and the ones added after it).
 * To add one: create couriers/aggregators/<id>/index.ts exporting an AggregatorPlugin and add it to couriers/aggregators/index.ts.
 * Nothing else in the codebase names an aggregator: the registry, admin screens, webhook route, health check and credential storage all read this.
 */
export type CredentialField = { key: string; label: string; secret: boolean; required: boolean; hint?: string };

/** What this aggregator can do. A capability that is false is simply hidden or skipped (for example no NDR actions, no tracking poll). */
export type AggregatorCapabilities = { listServices: boolean; serviceability: boolean; track: boolean; ndrAction: boolean; cancel: boolean; /** reports the platform's prepaid balance (adapter.balance) */ balance?: boolean };

/** One tracking event in NEXGO's own vocabulary, whatever the aggregator called it. */
export type NormalizedEvent = { mapped: Mapped; at: string; location: string | null; description: string; eventId: string };

/** One shipment's update, as the webhook (or a poll) delivered it. */
export type NormalizedUpdate = {
  awb: string;
  /** The history, oldest first. Each event is applied once (idempotent on eventId). */
  events: NormalizedEvent[];
  /** The current status, for payloads whose history is missing or shorter than the status. */
  current?: NormalizedEvent;
  /** The aggregator's own current status for the parcel, as it shows it (label like PICKUP_EXCEPTION or NDR, and its reason). Stored so screens can show what the aggregator shows. */
  courierStatus?: { label: string; note: string | null };
  /** A status NEXGO does not know and that is not on the ignore list: recorded on the delivery so support can look at it. */
  unmappedStatus?: string;
  /** The aggregator's own payload for this shipment, kept with the delivery for support and debugging. */
  raw?: unknown;
};

export type AggregatorWebhook = {
  /** The URL path the aggregator posts to (default /v1/webhooks/aggregators/<id>). Some aggregators refuse certain words in a URL, so a plugin can name its own. */
  path?: string;
  /** True when the credentials needed to check requests are set. Without them the endpoint answers 503, never 200. */
  configured(credentials: Record<string, string>): boolean;
  /** True when the request is genuinely from the aggregator (token / signature check). Never logs or returns the secret. */
  verify(headers: Record<string, unknown>, credentials: Record<string, string>, rawBody: string): boolean;
  /** Turns the payload into updates; an empty list is answered with 200 (it is also how "Test webhook" buttons are acknowledged). */
  parse(body: unknown): NormalizedUpdate[];
};

export type AggregatorPlugin = {
  id: string;
  label: string;
  credentialFields: CredentialField[];
  capabilities: AggregatorCapabilities;
  /** Credentials taken from the server environment: the fallback while none are saved in the database. */
  envCredentials(): Record<string, string>;
  /** Builds the adapter. Throws a readable 503 when the required credentials are missing, so nothing is ever faked. */
  create(credentials: Record<string, string>): CourierAdapter;
  webhook?: AggregatorWebhook;
  /** Pull the newest tracking from the aggregator (used when pushes are missing or late). Only for plugins with capabilities.track.
   *  `wanted` = the AWBs we still need news about: the aggregator may read as far back as it takes to find them (newest first). */
  poll?(credentials: Record<string, string>, wanted?: Set<string>): Promise<NormalizedUpdate[]>;
  /** Weight discrepancies the couriers raised on the platform's account (read-only). Plugins without it are skipped by the dispute sync. */
  disputes?(credentials: Record<string, string>): Promise<CourierWeightDispute[]>;
};

/** One courier weight discrepancy, in the aggregator's own terms (weights in grams, money in paise, NEXGO's cost at the aggregator). */
export type CourierWeightDispute = {
  externalId: string;            // the aggregator's dispute reference, e.g. LS2627W0001452674
  awb: string;
  /** pending = the courier's charge stands until someone disputes it; none = no discrepancy (weights match); won / lost = settled. */
  state: 'pending' | 'none' | 'won' | 'lost';
  courierStatus: string;         // the aggregator's own word, kept for the admin
  declaredWeightG: number;
  chargedWeightG: number;
  courierExtraForwardPaise: number;
  courierExtraRtoPaise: number;
  raisedAt: string | null;
  deadlineAt: string | null;
  courierNote: string | null;
};
