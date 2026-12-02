import { config } from '../config.js';
import { AdaptiveLimiter } from './aggregatorLimiter.js';

// One brake for every call to the aggregator made by this process (API and worker each have their own). It starts at half the ceiling and grows
// within seconds while the aggregator keeps answering; 429 / 5xx make it back off (couriers/aggregatorLimiter.ts).
export const aggregatorLimiter = new AdaptiveLimiter(config.AGGREGATOR_MAX_CONCURRENCY, 4, Math.max(16, Math.floor(config.AGGREGATOR_MAX_CONCURRENCY / 2)));
