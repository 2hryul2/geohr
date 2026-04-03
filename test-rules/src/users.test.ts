import { assertSucceeds, assertFails } from "@firebase/rules-unit-testing";
import {
  setup,
  cleanup,
  teardown,
  authedUser,
  unauthUser,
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
});

afterAll(async () => {
  await teardown();
});

describe("users", () => {
  test("authenticated user can get a single user document", async () => {
    const db = authedUser("emp1").firestore();
    await assertSucceeds(db.doc("users/emp2").get());
  });

  test("regular employee cannot list all users", async () => {
    const db = authedUser("emp1").firestore();
    await assertFails(db.collection("users").get());
  });

  test("manager can list all users", async () => {
    const db = authedUser("manager1").firestore();
    await assertSucceeds(db.collection("users").get());
  });

  test("owner can update their own document", async () => {
    const db = authedUser("emp1").firestore();
    await assertSucceeds(
      db.doc("users/emp1").update({ name: "Updated Name" })
    );
  });

  test("regular employee cannot update another user's document", async () => {
    const db = authedUser("emp1").firestore();
    await assertFails(
      db.doc("users/emp2").update({ name: "Hacked" })
    );
  });

  test("manager can update another user's document", async () => {
    const db = authedUser("manager1").firestore();
    await assertSucceeds(
      db.doc("users/emp1").update({ name: "Manager Updated" })
    );
  });
});
