/** Build a label from a packing item and its quantity. */
export function packingLabel(item: string, count: number): string {
  return `${count} × ${item}`;
}
