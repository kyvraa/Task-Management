import test from 'node:test';
import assert from 'node:assert/strict';
import { migrateLegacy } from './migrate_legacy.mjs';

test('only verified unique owners migrate and reruns preserve edits', async () => {
  const docs = new Map();
  const collection = path => ({
    doc: id => ({ id, path: path + '/' + id, collection: child => collection(path + '/' + id + '/' + child) }),
    stream: () => ['unknown', 'ambiguous', 'verified', 'changed'].map(id => ({id, ref: collection(path).doc(id)})),
  });
  const db = { collection, runTransaction: fn => fn({
    get: ref => ({exists: docs.has(ref.path), data: () => docs.get(ref.path), updateTime: {isEqual: v => v === 1}}),
    set: (ref,data) => docs.set(ref.path,data),
    create: (ref,data) => { assert.equal(docs.has(ref.path),false); docs.set(ref.path,data); },
    delete: ref => docs.delete(ref.path),
  }) };
  for (const {id} of collection('task').stream()) {
    docs.set('task/' + id, {ownerId: 'untrusted'});
    if (id !== 'unknown') docs.set('ownershipProofs/' + id, {
      owners: id === 'ambiguous' ? ['a','b'] : ['a'], verified: true,
      evidenceId: 'review', sourceVersion: id === 'changed' ? 0 : 1,
    });
  }
  assert.deepEqual(await migrateLegacy(db), {migrated: 1, held: 3, skipped: 0});
  const dest = 'users/a/tasks/legacy_verified';
  assert.deepEqual(docs.get(dest), {ownerId: 'a', workspaceId: null});
  docs.get(dest).complete = true;
  assert.deepEqual(await migrateLegacy(db), {migrated: 0, held: 3, skipped: 1});
  assert.equal(docs.get(dest).complete, true);
  assert.ok(docs.has('legacyReview/unknown'));
});
