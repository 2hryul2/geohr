import { onSchedule } from "firebase-functions/v2/scheduler";
import * as admin from "firebase-admin";
import { notify } from "../utils/notification_sender";

if (!admin.apps.length) admin.initializeApp();
const db = admin.firestore();

/**
 * Scheduled: runs daily at 08:00.
 * Checks for leave balances approaching expiry and sends warnings.
 */
export const leaveExpiryCheck = onSchedule("0 8 * * *", async () => {
  const now = new Date();

  // Get rules with expiry/promotion settings
  const rulesSnap = await db
    .collection("leave_rules")
    .where("isActive", "==", true)
    .get();

  for (const ruleDoc of rulesSnap.docs) {
    const rule = ruleDoc.data();
    const promotionRule = rule.promotionRule as Record<string, unknown> | undefined;
    if (!promotionRule) continue;

    const notifyBeforeDays = (promotionRule.notifyBeforeDays as number) || 30;
    const message = (promotionRule.message as string) || "휴가 소멸 예정";
    const expiryMonths = (rule.expiryMonths as number) || 12;
    const leaveType = rule.leaveType as string;

    // Check all users with positive balance of this type
    const usersSnap = await db
      .collection("users")
      .where(`leaveBalances.${leaveType}`, ">", 0)
      .get();

    for (const userDoc of usersSnap.docs) {
      const userData = userDoc.data();
      const joinDate = userData.joinDate?.toDate() as Date | undefined;
      if (!joinDate) continue;

      // Calculate grant date (last accrual)
      // Simplified: use join anniversary or Jan 1
      let grantDate: Date;
      const accrualType = rule.accrualType as string;
      if (accrualType === "on_join_anniversary") {
        grantDate = new Date(now.getFullYear(), joinDate.getMonth(), joinDate.getDate());
        if (grantDate > now) {
          grantDate.setFullYear(grantDate.getFullYear() - 1);
        }
      } else {
        grantDate = new Date(now.getFullYear(), 0, 1);
      }

      // Calculate expiry date
      const expiryDate = new Date(grantDate);
      expiryDate.setMonth(expiryDate.getMonth() + expiryMonths);

      // Warning window
      const warningDate = new Date(expiryDate);
      warningDate.setDate(warningDate.getDate() - notifyBeforeDays);

      if (now >= warningDate && now < expiryDate) {
        const daysLeft = Math.ceil(
          (expiryDate.getTime() - now.getTime()) / (1000 * 60 * 60 * 24)
        );
        await notify(
          userDoc.id,
          "leave_expiry",
          message,
          `${leaveType.toUpperCase()} 잔여 휴가가 ${daysLeft}일 후 소멸됩니다.`,
          { leaveType, daysLeft }
        );
      }
    }
  }

  console.log("Leave expiry check completed.");
});
