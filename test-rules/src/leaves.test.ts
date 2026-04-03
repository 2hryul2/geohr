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
    await db.doc("leaves/leave1").set({
      uid: "emp1",
      type: "annual",
      status: "pending",
      isWithdrawn: false,
      days: 2,
      appliedDate: new Date(),
      fromDate: new Date(),
      toDate: new Date(),
      message: "",
      approvalChain: [
        { approverUid: "approver1", status: "pending" },
        { approverUid: "manager1", status: "pending" },
      ],
      approverUids: ["approver1", "manager1"],
    });
  });
});

afterAll(async () => {
  await teardown();
});

describe("leaves", () => {
  test("owner can create a leave (uid matches auth)", async () => {
    const db = authedUser("emp1").firestore();
    await assertSucceeds(
      db.collection("leaves").add({
        uid: "emp1",
        type: "annual",
        status: "pending",
        isWithdrawn: false,
        days: 1,
        appliedDate: new Date(),
        fromDate: new Date(),
        toDate: new Date(),
        message: "",
        approvalChain: [{ approverUid: "approver1", status: "pending" }],
        approverUids: ["approver1"],
      })
    );
  });

  test("cannot create a leave for another user", async () => {
    const db = authedUser("outsider").firestore();
    await assertFails(
      db.collection("leaves").add({
        uid: "emp1",
        type: "annual",
        status: "pending",
        isWithdrawn: false,
        days: 1,
        approvalChain: [],
        approverUids: [],
      })
    );
  });

  test("owner can withdraw their leave", async () => {
    const db = authedUser("emp1").firestore();
    await assertSucceeds(
      db.doc("leaves/leave1").update({ isWithdrawn: true })
    );
  });

  test("owner cannot change status to approved", async () => {
    const db = authedUser("emp1").firestore();
    await assertFails(
      db.doc("leaves/leave1").update({ status: "approved" })
    );
  });

  test("approver can update approvalChain and status", async () => {
    const db = authedUser("approver1").firestore();
    await assertSucceeds(
      db.doc("leaves/leave1").update({
        approvalChain: [
          { approverUid: "approver1", status: "approved", at: new Date() },
          { approverUid: "manager1", status: "pending" },
        ],
        status: "pending",
      })
    );
  });

  test("non-approver cannot update the leave", async () => {
    const db = authedUser("outsider").firestore();
    await assertFails(
      db.doc("leaves/leave1").update({
        approvalChain: [
          { approverUid: "approver1", status: "approved" },
          { approverUid: "manager1", status: "approved" },
        ],
        status: "approved",
      })
    );
  });

  test("approver cannot change protected fields (uid, days)", async () => {
    const db = authedUser("approver1").firestore();
    await assertFails(
      db.doc("leaves/leave1").update({
        uid: "hacker",
        days: 30,
      })
    );
  });

  test("any authenticated user can read leaves", async () => {
    const db = authedUser("outsider").firestore();
    await assertSucceeds(db.doc("leaves/leave1").get());
  });
});
