import { assertSucceeds, assertFails } from "@firebase/rules-unit-testing";
import {
  setup,
  cleanup,
  teardown,
  authedUser,
  unauthUser,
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
  await withAdmin(async (db) => {
    await db.doc("employee_id_mapping/EMP001").set({
      email: "emp1@company.com",
    });
    await db.doc("employee_id_mapping/EMP002").set({
      email: "emp2@company.com",
    });
  });
});

afterAll(async () => {
  await teardown();
});

describe("employee_id_mapping", () => {
  test("unauthenticated user can get a single doc (login lookup)", async () => {
    const db = unauthUser().firestore();
    await assertSucceeds(db.doc("employee_id_mapping/EMP001").get());
  });

  test("unauthenticated user cannot list the collection", async () => {
    const db = unauthUser().firestore();
    await assertFails(db.collection("employee_id_mapping").get());
  });

  test("authenticated regular user cannot list the collection", async () => {
    const db = authedUser("emp1").firestore();
    await assertFails(db.collection("employee_id_mapping").get());
  });

  test("manager can write to the collection", async () => {
    const db = authedUser("manager1").firestore();
    await assertSucceeds(
      db.doc("employee_id_mapping/EMP003").set({ email: "emp3@company.com" })
    );
  });

  test("regular employee cannot write to the collection", async () => {
    const db = authedUser("emp1").firestore();
    await assertFails(
      db.doc("employee_id_mapping/EMP003").set({ email: "emp3@company.com" })
    );
  });
});
