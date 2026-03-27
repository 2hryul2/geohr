import { onSchedule } from "firebase-functions/v2/scheduler";
import * as admin from "firebase-admin";

if (!admin.apps.length) admin.initializeApp();
const db = admin.firestore();

/**
 * Scheduled: runs on the 1st of every month at 00:05.
 * Applies leave accrual rules to all employees.
 */
export const leaveAccrualJob = onSchedule("5 0 1 * *", async () => {
  const now = new Date();

  // Get all active leave rules
  const rulesSnap = await db
    .collection("leave_rules")
    .where("isActive", "==", true)
    .get();

  if (rulesSnap.empty) return;

  // Get all users
  const usersSnap = await db.collection("users").get();

  const batch = db.batch();
  let batchCount = 0;

  for (const userDoc of usersSnap.docs) {
    const userData = userDoc.data();
    const joinDate = userData.joinDate?.toDate() as Date | undefined;

    for (const ruleDoc of rulesSnap.docs) {
      const rule = ruleDoc.data();
      const accrualType = rule.accrualType as string;
      const leaveType = rule.leaveType as string;
      const grantDays = (rule.grantDays as number) || 0;
      const conditions = (rule.conditions as Record<string, unknown>) || {};

      // Check min tenure
      if (conditions.minTenureMonths && joinDate) {
        const tenureMonths =
          (now.getFullYear() - joinDate.getFullYear()) * 12 +
          (now.getMonth() - joinDate.getMonth());
        if (tenureMonths < (conditions.minTenureMonths as number)) continue;
      }

      let shouldGrant = false;

      if (accrualType === "monthly" && now.getDate() === 1) {
        shouldGrant = true;
      } else if (accrualType === "annual" && now.getMonth() === 0 && now.getDate() === 1) {
        shouldGrant = true;
      } else if (accrualType === "on_join_anniversary" && joinDate) {
        if (
          now.getMonth() === joinDate.getMonth() &&
          now.getDate() === joinDate.getDate()
        ) {
          shouldGrant = true;
        }
      }

      if (shouldGrant && grantDays > 0) {
        batch.update(userDoc.ref, {
          [`leaveBalances.${leaveType}`]:
            admin.firestore.FieldValue.increment(grantDays),
        });
        batchCount++;

        // Commit every 450 operations (Firestore batch limit is 500)
        if (batchCount >= 450) {
          await batch.commit();
          batchCount = 0;
        }
      }
    }
  }

  if (batchCount > 0) {
    await batch.commit();
  }

  console.log(`Leave accrual job completed. Updated ${batchCount} balances.`);
});
