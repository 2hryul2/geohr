import { assertSucceeds, assertFails } from "@firebase/rules-unit-testing";
import {
  setup,
  cleanup,
  teardown,
  authedUser,
  withAdmin,
  seedManager,
  seedEmployee,
} from "./helpers";

beforeAll(async () => {
  await setup();
});

beforeEach(async () => {
  await cleanup();
  await seedManager("manager1");
  await seedEmployee("emp1");
  await seedEmployee("approver1");
  await seedEmployee("outsider");
  await withAdmin(async (db) => {
    await db.doc("approval_requests/req1").set({
      type: "attendance_edit",
      requesterId: "emp1",
      reason: "Forgot to clock out",
      status: "pending",
      approvalChain: [
        { approverUid: "approver1", status: "pending" },
      ],
      approverUids: ["approver1"],
      createdAt: new Date(),
    });
  });
});

afterAll(async () => {
  await teardown();
});

describe("approval_requests", () => {
  test("requester can create a request (requesterId matches auth)", async () => {
    const db = authedUser("emp1").firestore();
    await assertSucceeds(
      db.collection("approval_requests").add({
        type: "attendance_edit",
        requesterId: "emp1",
        reason: "Test",
        status: "pending",
        approvalChain: [{ approverUid: "approver1", status: "pending" }],
        approverUids: ["approver1"],
        createdAt: new Date(),
      })
    );
  });

  test("cannot create a request as another user", async () => {
    const db = authedUser("outsider").firestore();
    await assertFails(
      db.collection("approval_requests").add({
        type: "attendance_edit",
        requesterId: "emp1",
        reason: "Impersonation",
        status: "pending",
        approvalChain: [],
        approverUids: [],
        createdAt: new Date(),
      })
    );
  });

  test("approver can update chain and status", async () => {
    const db = authedUser("approver1").firestore();
    await assertSucceeds(
      db.doc("approval_requests/req1").update({
        approvalChain: [
          { approverUid: "approver1", status: "approved", at: new Date() },
        ],
        status: "approved",
      })
    );
  });

  test("non-approver cannot update the request", async () => {
    const db = authedUser("outsider").firestore();
    await assertFails(
      db.doc("approval_requests/req1").update({
        status: "approved",
      })
    );
  });

  test("requester can withdraw their own request", async () => {
    const db = authedUser("emp1").firestore();
    await assertSucceeds(
      db.doc("approval_requests/req1").update({
        status: "withdrawn",
      })
    );
  });

  test("requester cannot self-approve", async () => {
    const db = authedUser("emp1").firestore();
    await assertFails(
      db.doc("approval_requests/req1").update({
        status: "approved",
      })
    );
  });
});
