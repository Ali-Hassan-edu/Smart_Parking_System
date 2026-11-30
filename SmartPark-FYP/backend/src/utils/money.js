export function assertMinorUnits(value) {
  if (!Number.isInteger(value)) {
    throw new Error('Money must be an integer number of minor currency units.');
  }
  return value;
}
