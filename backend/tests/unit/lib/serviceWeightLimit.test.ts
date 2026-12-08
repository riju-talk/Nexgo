import { describe, expect, it } from 'vitest';
import { overWeightMessage, serviceMaxWeightG } from '../../../src/lib/serviceWeightLimit.js';

describe('serviceMaxWeightG', () => {
  it('reads the gram limit from light-parcel products', () => {
    expect(serviceMaxWeightG('Delhivery 250gm')).toBe(250);
    expect(serviceMaxWeightG('Xpressbees 250gm Surface')).toBe(250);
    expect(serviceMaxWeightG('Delhivery 500 gms')).toBe(500);
  });
  it('does not treat kg products or plain names as limits', () => {
    expect(serviceMaxWeightG('Delhivery Surface 5kg')).toBeNull();
    expect(serviceMaxWeightG('Delhivery Surface 2 Kgs')).toBeNull();
    expect(serviceMaxWeightG('Xpressbees Surface')).toBeNull();
    expect(serviceMaxWeightG(null)).toBeNull();
  });
  it('says why in plain words', () => {
    expect(overWeightMessage('Delhivery 250gm', 350, 250)).toBe('Delhivery 250gm only takes parcels up to 250 g, and this one is 350 g. Choose another courier.');
  });
});
