import { db } from '../db/client.js';
import { config } from '../config.js';
import { syncChannel } from './shopify.js';

type Log = { error: (o: unknown, m?: string) => void; info: (m: string) => void };

/**
 * Safety net next to Shopify's order webhooks: every SHOPIFY_SYNC_MINUTES the worker pulls each connected store's orders created or changed
 * since its last sync (`sync_cursor`). Orders whose webhook never arrived (wrong domain, outage, Shopify gave up) are imported here; imports are
 * idempotent, so orders the webhook already brought in are skipped. Each sync also re-points the store's webhooks at the current domain.
 */
export async function syncAllShopify(log: Log): Promise<{ stores: number; created: number; failed: number }> {
  const rows = await db.query<{ id: string }>(
    "SELECT id FROM channel_connections WHERE provider = 'shopify' AND state = 'connected' AND encrypted_credentials IS NOT NULL ORDER BY last_synced_at NULLS FIRST");
  let created = 0; let failed = 0;
  for (const { id } of rows.rows) {
    try { created += (await syncChannel(id)).created; }
    catch (error) { failed++; log.error(error, `Shopify auto-sync failed for channel ${id}`); }
  }
  return { stores: rows.rows.length, created, failed };
}

export function startShopifyAutoSync(log: Log) {
  if (!config.SHOPIFY_SYNC_MINUTES) { log.info('Shopify auto-sync is off (SHOPIFY_SYNC_MINUTES=0)'); return () => {}; }
  let running = false;
  const tick = async () => {
    if (running) return; running = true;
    try { const r = await syncAllShopify(log); if (r.created) log.info(`Shopify auto-sync imported ${r.created} order(s) from ${r.stores} store(s)`); }
    catch (error) { log.error(error, 'Shopify auto-sync failed'); }
    finally { running = false; }
  };
  const timer = setInterval(() => { void tick(); }, config.SHOPIFY_SYNC_MINUTES * 60_000);
  const first = setTimeout(() => { void tick(); }, 45_000); // shortly after start: a deploy (e.g. a domain change) catches up at once
  log.info(`Shopify auto-sync every ${config.SHOPIFY_SYNC_MINUTES} min`);
  return () => { clearInterval(timer); clearTimeout(first); };
}
