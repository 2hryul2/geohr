import { onDocumentWritten } from "firebase-functions/v2/firestore";
import * as admin from "firebase-admin";
import { calculateWorkHours } from "../utils/work_hour_calc";

if (!admin.apps.length) admin.initializeApp();
const db = admin.firestore();

/**
 * Trigger: when attendance is written (created or updated).
 * Auto-calculates work hours based on the user's work schedule.
 */
export const onAttendanceWrite = onDocumentWritten(
  "users/{uid}/attendance/{dateId}",
  async (event) => {
    const after = event.data?.after.data();
    if (!after) return; // Deleted

    const uid = event.params.uid;
    const dateId = event.params.dateId;
    const records = (after.records as Array<Record<string, unknown>>) || [];

    if (records.length < 2) return; // Need at least IN + OUT

    // Get user's work schedule
    const userDoc = await db.collection("users").doc(uid).get();
    const userData = userDoc.data();
    if (!userData) return;

    const scheduleId = userData.workScheduleId as string | undefined;
    let schedule = {
      startTime: "09:00",
      endTime: "18:00",
      breakMinutes: 60,
      overtimeRules: {} as Record<string, unknown>,
    };

    if (scheduleId) {
      const schedDoc = await db.collection("work_schedules").doc(scheduleId).get();
      const schedData = schedDoc.data();
      if (schedData) {
        schedule = {
          startTime: (schedData.startTime as string) || "09:00",
          endTime: (schedData.endTime as string) || "18:00",
          breakMinutes: (schedData.breakMinutes as number) || 60,
          overtimeRules: (schedData.overtimeRules as Record<string, unknown>) || {},
        };
      }
    }

    // Calculate
    const result = calculateWorkHours(records as never[], schedule);

    // Check if it's a holiday (weekend based on workDays)
    const [year, month, day] = dateId.split("-").map(Number);
    const date = new Date(year, month - 1, day);
    const dayOfWeek = date.getDay() === 0 ? 7 : date.getDay(); // 1=Mon, 7=Sun
    const workDays = (userData.workScheduleId
      ? (await db.collection("work_schedules").doc(scheduleId!).get()).data()?.workDays
      : [1, 2, 3, 4, 5]) as number[] || [1, 2, 3, 4, 5];
    const isHolidayWork = !workDays.includes(dayOfWeek);

    // Update the attendance document
    await event.data?.after.ref.update({
      totalWorkMinutes: result.totalWorkMinutes,
      overtimeMinutes: result.overtimeMinutes,
      isHolidayWork,
    });
  }
);
