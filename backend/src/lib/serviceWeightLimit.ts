/**
 * Some courier products are sold for light parcels only, and the name says so ("Delhivery 250gm", "Xpressbees 250gm Surface"): the courier network does not
 * offer them above that weight (checked live on Shiprocket: courier 608 "Delhivery 250gm" is offered at 0.25 kg and not at 0.35 kg on the same lane).
 * Prices in a seller's rate card can still cover heavier parcels, so the limit is read from the name and enforced when quoting and booking.
 * Names with kg ("Surface 5kg") are not limits and return null.
 */
export function serviceMaxWeightG(displayName: string | null | undefined): number | null {
  const m = /(?:^|\s)(\d{2,4})\s*(?:gm|gms|gram|grams)\b/i.exec(displayName ?? '');
  return m ? Number(m[1]) : null;
}

export function overWeightMessage(displayName: string, weightG: number, limitG: number): string {
  return `${displayName} only takes parcels up to ${limitG} g, and this one is ${weightG} g. Choose another courier.`;
}
