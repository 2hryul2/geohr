import { onSchedule } from "firebase-functions/v2/scheduler";
import * as admin from "firebase-admin";
import { notify } from "../utils/notification_sender";

if (!admin.apps.length) admin.initializeApp();
const db = admin.firestore();

/**
 * Scheduled: runs on the 25th of every month at 09:00.
 * Sends closing reminder to all employees.
 */
export const closingReminder = onSchedule("0 9 25 * *", async () => {
  const now = new Date();
  const yearMonth = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, "0")}`;

  // Check if this month is already closed
  const closingDoc = await db.collection("closing_periods").doc(yearMonth).get();
  if (closingDoc.exists && closingDoc.data()?.status === "closed") {
    console.log(`${yearMonth} already closed, skipping reminder.`);
    return;
  }

  // Send notification to all users
  const usersSnap = await db.collection("users").get();
  const promises: Promise<void>[] = [];

  for (const userDoc of usersSnap.docs) {
    promises.push(
      notify(
        userDoc.id,
        "closing_reminder",
        "근태 마감 안내",
        `${yearMonth} 근태 마감이 임박했습니다. 출퇴근 기록을 확인해 주세요.`,
        { yearMonth }
      )
    );
  }

  await Promise.all(promises);
  console.log(`Closing reminder sent to ${usersSnap.size} users for ${yearMonth}.`);
});
