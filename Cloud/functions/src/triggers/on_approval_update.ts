import { onDocumentUpdated } from "firebase-functions/v2/firestore";
import * as admin from "firebase-admin";
import { notify } from "../utils/notification_sender";

if (!admin.apps.length) admin.initializeApp();

/**
 * Trigger: when an approval_request document is updated.
 * - Notifies requester on status change.
 * - Notifies next approver in chain.
 */
export const onApprovalUpdate = onDocumentUpdated(
  "approval_requests/{requestId}",
  async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    if (!before || !after) return;

    const requestId = event.params.requestId;
    const requesterId = after.requesterId as string;
    const requestType = after.type as string;

    // Status changed?
    if (before.status !== after.status) {
      const newStatus = after.status as string;

      if (newStatus === "approved") {
        await notify(requesterId, "approval_result",
          "결재 승인", `${requestType} 결재가 승인되었습니다.`,
          { requestId });
      } else if (newStatus === "rejected") {
        await notify(requesterId, "approval_result",
          "결재 반려", `${requestType} 결재가 반려되었습니다.`,
          { requestId });
      }
    }

    // Notify next approver
    const chain = (after.approvalChain as Array<Record<string, unknown>>) || [];
    const beforeChain = (before.approvalChain as Array<Record<string, unknown>>) || [];

    for (let i = 0; i < chain.length; i++) {
      if (
        chain[i].status === "pending" &&
        i > 0 &&
        chain[i - 1].status === "approved" &&
        beforeChain[i - 1]?.status === "pending"
      ) {
        const nextApproverUid = chain[i].approverUid as string;
        await notify(nextApproverUid, "approval_request",
          "결재 요청", `${requestType} 결재 요청이 있습니다.`,
          { requestId });
      }
    }
  }
);
