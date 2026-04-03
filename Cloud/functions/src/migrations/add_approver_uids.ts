/**
 * One-time migration: backfill `approverUids` field on leaves and approval_requests.
 *
 * Usage:
 *   npx ts-node src/migrations/add_approver_uids.ts
 *
 * Or deploy as an HTTP function and call once, then remove.
 */
import * as admin from "firebase-admin";

admin.initializeApp();
const db = admin.firestore();

async function backfillCollection(collectionName: string): Promise<number> {
  const snapshot = await db.collection(collectionName).get();
  let updated = 0;

  const batch = db.batch();
  for (const doc of snapshot.docs) {
    const data = doc.data();
    if (data.approverUids) continue; // already migrated

    const chain: Array<{ approverUid?: string }> = data.approvalChain || [];
    const approverUids = chain
      .map((step) => step.approverUid)
      .filter((uid): uid is string => !!uid);

    batch.update(doc.ref, { approverUids });
    updated++;

    // Firestore batch limit is 500
    if (updated % 500 === 0) {
      await batch.commit();
    }
  }

  if (updated % 500 !== 0) {
    await batch.commit();
  }

  return updated;
}

async function main() {
  console.log("Starting approverUids backfill...");

  const leavesCount = await backfillCollection("leaves");
  console.log(`leaves: ${leavesCount} documents updated`);

  const approvalsCount = await backfillCollection("approval_requests");
  console.log(`approval_requests: ${approvalsCount} documents updated`);

  console.log("Migration complete.");
  process.exit(0);
}

main().catch((err) => {
  console.error("Migration failed:", err);
  process.exit(1);
});
