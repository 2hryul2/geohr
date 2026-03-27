interface AttendanceRecord {
  type: "in" | "out";
  time: FirebaseFirestore.Timestamp;
}

interface WorkSchedule {
  startTime: string;
  endTime: string;
  breakMinutes: number;
  overtimeRules?: {
    maxDailyMinutes?: number;
    nightStartTime?: string;
    nightEndTime?: string;
  };
}

interface WorkHourResult {
  totalWorkMinutes: number;
  overtimeMinutes: number;
  nightMinutes: number;
}

/** Calculate work hours from attendance records. */
export function calculateWorkHours(
  records: AttendanceRecord[],
  schedule: WorkSchedule
): WorkHourResult {
  // Sort by time
  const sorted = [...records].sort(
    (a, b) => a.time.seconds - b.time.seconds
  );

  // Pair IN/OUT records
  let totalMinutes = 0;
  let i = 0;
  while (i < sorted.length - 1) {
    if (sorted[i].type === "in" && sorted[i + 1].type === "out") {
      const inTime = sorted[i].time.toDate();
      const outTime = sorted[i + 1].time.toDate();
      const diffMs = outTime.getTime() - inTime.getTime();
      totalMinutes += Math.floor(diffMs / 60000);
      i += 2;
    } else {
      i++;
    }
  }

  // Subtract break time
  totalMinutes = Math.max(0, totalMinutes - schedule.breakMinutes);

  // Calculate standard work minutes
  const [startH, startM] = schedule.startTime.split(":").map(Number);
  const [endH, endM] = schedule.endTime.split(":").map(Number);
  const standardMinutes =
    endH * 60 + endM - (startH * 60 + startM) - schedule.breakMinutes;

  const overtimeMinutes = Math.max(0, totalMinutes - standardMinutes);

  // Night hours calculation (simplified)
  const nightStart = schedule.overtimeRules?.nightStartTime ?? "22:00";
  const nightEnd = schedule.overtimeRules?.nightEndTime ?? "06:00";
  let nightMinutes = 0;
  // Simplified: count minutes between 22:00 and 06:00
  const [nsH] = nightStart.split(":").map(Number);
  const [neH] = nightEnd.split(":").map(Number);

  for (let j = 0; j < sorted.length - 1; j += 2) {
    if (sorted[j].type !== "in" || !sorted[j + 1] || sorted[j + 1].type !== "out") continue;
    const inDate = sorted[j].time.toDate();
    const outDate = sorted[j + 1].time.toDate();
    const inHour = inDate.getHours();
    const outHour = outDate.getHours();

    if (outHour <= neH || inHour >= nsH) {
      const nightIn = Math.max(inDate.getTime(), new Date(inDate).setHours(nsH, 0, 0, 0));
      const nightOut = Math.min(outDate.getTime(), new Date(outDate).setHours(neH + 24, 0, 0, 0));
      if (nightOut > nightIn) {
        nightMinutes += Math.floor((nightOut - nightIn) / 60000);
      }
    }
  }

  return {
    totalWorkMinutes: totalMinutes,
    overtimeMinutes,
    nightMinutes,
  };
}
