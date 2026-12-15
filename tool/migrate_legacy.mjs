/** Run only from a trusted Admin SDK environment with independently reviewed
 * creation evidence in ownershipProofs. Client rules deny all migration paths.
 */
export async function migrateLegacy(db) {
  const counts = { migrated: 0, held: 0, skipped: 0 };
  for await (const row of db.collection('task').stream()) {
    const result = await db.runTransaction(async tx => {
      const receipt = db.collection('legacyReceipts').doc(row.id);
      if ((await tx.get(receipt)).exists) return 'skipped';
      const proof = (await tx.get(db.collection('ownershipProofs').doc(row.id))).data();
      const source = await tx.get(row.ref);
      const review = db.collection('legacyReview').doc(row.id);
      const hold = reason => {
        tx.set(review, { reason });
        return 'held';
      };
      if (!source.exists || proof?.verified !== true || !proof.evidenceId ||
          !Array.isArray(proof.owners) || proof.owners.length !== 1 ||
          !source.updateTime.isEqual(proof.sourceVersion)) return hold('Verify creation evidence');
      const [uid] = proof.owners;
      if (typeof uid !== 'string' || !uid.trim() || uid.includes('/')) return hold('Invalid owner');
      const target = db.collection('users').doc(uid).collection('tasks').doc('legacy_' + row.id);
      if ((await tx.get(target)).exists) return hold('Destination collision');
      tx.create(target, { ...source.data(), ownerId: uid, workspaceId: null });
      tx.create(receipt, { target: target.path, evidenceId: proof.evidenceId });
      tx.delete(review);
      return 'migrated';
    });
    counts[result]++;
  }
  return counts;
}
