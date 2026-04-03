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
  await seedEmployee("emp2");
  await withAdmin(async (db) => {
    await db.doc("comp_leave_requests/comp1").set({
      uid: "emp1",
      reason: "Worked on holiday",
      status: "pending",
      createdAt: new Date(),
    });
  });
});

afterAll(async () => {
  await teardown();
});

describe("comp_leave_requests", () => {
  test("owner can create a comp leave request", async () => {
    const db = authedUser("emp1").firestore();
    await assertSucceeds(
      db.collection("comp_leave_requests").add({
        uid: "emp1",
        reason: "Weekend work",
        status: "pending",
        createdAt: new Date(),
      })
    );
  });

  test("manager can update status", async () => {
    const db = authedUser("manager1").firestore();
    await assertSucceeds(
      db.doc("comp_leave_requests/comp1").update({ status: "approved" })
    );
  });

  test("regular employee cannot approve their own request", async () => {
    const db = authedUser("emp1").firestore();
    await assertFails(
      db.doc("comp_leave_requests/comp1").update({ status: "approved" })
    );
  });

  test("owner can withdraw their request", async () => {
    const db = authedUser("emp1").firestore();
    await assertSucceeds(
      db.doc("comp_leave_requests/comp1").update({ status: "withdrawn" })
    );
  });
});
