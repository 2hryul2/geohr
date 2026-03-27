import { onDocumentUpdated } from "firebase-functions/v2/firestore";
import * as admin from "firebase-admin";
import { notify } from "../utils/notification_sender";

if (!admin.apps.length) admin.initializeApp();
const db = admin.firestore();

/**
 * Trigger: when a leave document is updated.
 * - Notifies applicant when status changes (approved/rejected).
 * - Deducts leave balance on final approval.
 * - Notifies next approver in chain.
 */
export const onLeaveUpdate = onDocumentUpdated("leaves/{leaveId}", async (event) => {
  const before = event.data?.before.data();
  const after = event.data?.after.data();
  if (!before || !after) return;

  const leaveId = event.params.leaveId;
  const uid = after.uid as string;
  const leaveType = after.type as string;
  const days = (after.days as number) || 1;

  // Status changed?
  if (before.status !== after.status) {
    const newStatus = after.status as string;

    if (newStatus === "approved" || newStatus === "auto_approved") {
      // Notify applicant
      await notify(uid, "approval_result", "휴가 승인",
        `${leaveType.toUpperCase()} ${days}일 휴가가 승인되었습니다.`,
        { leaveId });

      // Deduct leave balance
      await db.collection("users").doc(uid).update({
        [`leaveBalances.${leaveType}`]: admin.firestore.FieldValue.increment(-days),
      });
    } else if (newStatus === "rejected") {
      await notify(uid, "approval_result", "휴가 반려",
        `${leaveType.toUpperCase()} ${days}일 휴가가 반려되었습니다.`,
        { leaveId });
    }
  }

  // Check if next approver needs notification
  const chain = (after.approvalChain as Array<Record<string, unknown>>) || [];
  const beforeChain = (before.approvalChain as Array<Record<string, unknown>>) || [];

  for (let i = 0; i < chain.length; i++) {
    const step = chain[i];
    const prevStep = beforeChain[i];

    // This step just became the active pending step
    if (step.status === "pending" && prevStep?.status === "pending") {
      // Check if previous step was just approved (making this the new active step)
      if (i > 0 && chain[i - 1].status === "approved" && beforeChain[i - 1]?.status === "pending") {
        const nextApproverUid = step.approverUid as string;
        await notify(nextApproverUid, "approval_request", "결재 요청",
          `${leaveType.toUpperCase()} ${days}일 휴가 결재 요청이 있습니다.`,
          { leaveId });
      }
    }
  }
});
