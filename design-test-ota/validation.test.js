import test from 'node:test';
import assert from 'node:assert/strict';
import { compareSemanticVersions, isSemanticVersion, isSha256 } from './validation.js';

test('accepts numeric major.minor.patch versions', () => {
  assert.equal(isSemanticVersion('1.0.46'), true);
  assert.equal(isSemanticVersion('12.3.4'), true);
});

test('rejects malformed and prerelease versions', () => {
  for (const value of ['', '1.0', '1.0.46-beta', 'v1.0.46', '1.0.x', null, 1]) {
    assert.equal(isSemanticVersion(value), false);
  }
});

test('validates SHA-256 checksums', () => {
  assert.equal(isSha256('a'.repeat(64)), true);
  assert.equal(isSha256('z'.repeat(64)), false);
  assert.equal(isSha256('a'.repeat(63)), false);
});

test('compares older, equal and newer releases correctly', () => {
  assert.ok(compareSemanticVersions('1.0.45', '1.0.46') < 0);
  assert.equal(compareSemanticVersions('1.0.46', '1.0.46'), 0);
  assert.ok(compareSemanticVersions('1.1.0', '1.0.46') > 0);
});

test('refuses malformed values during comparison', () => {
  assert.throws(() => compareSemanticVersions('1.0', '1.0.46'), TypeError);
});
