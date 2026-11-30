export function isSemanticVersion(value) {
  return typeof value === 'string' && /^\d+\.\d+\.\d+$/.test(value);
}

export function isSha256(value) {
  return typeof value === 'string' && /^[a-f0-9]{64}$/i.test(value);
}

export function compareSemanticVersions(left, right) {
  if (!isSemanticVersion(left) || !isSemanticVersion(right)) {
    throw new TypeError('Both versions must use the numeric major.minor.patch format.');
  }
  const a = left.split('.').map(Number);
  const b = right.split('.').map(Number);
  return a[0] - b[0] || a[1] - b[1] || a[2] - b[2];
}
