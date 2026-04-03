import { assertSucceeds, assertFails } from "@firebase/rules-unit-testing";
import * as firebase from "@firebase/rules-unit-testing";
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
    await db.doc("announcements/ann1").set({
      title: "Company event",
      body: "Please join us",
      isUrgent: false,
      readBy: ["emp2"],
      createdAt: new Date(),
    });
  });
});

afterAll(async () => {
  await teardown();
});

describe("announcements", () => {
  test("manager can create an announcement", async () => {
    const db = authedUser("manager1").firestore();
    await assertSucceeds(
      db.collection("announcements").add({
        title: "New policy",
        body: "Details here",
        isUrgent: false,
        readBy: [],
        createdAt: new Date(),
      })
    );
  });

  test("regular employee cannot create an announcement", async () => {
    const db = authedUser("emp1").firestore();
    await assertFails(
      db.collection("announcements").add({
        title: "Fake announcement",
        body: "Nope",
        readBy: [],
      })
    );
  });

  test("employee can add their uid to readBy (mark as read)", async () => {
    const db = authedUser("emp1").firestore();
    await assertSucceeds(
      db.doc("announcements/ann1").update({
        readBy: ["emp2", "emp1"],
      })
    );
  });

  test("employee cannot change title", async () => {
    const db = authedUser("emp1").firestore();
    await assertFails(
      db.doc("announcements/ann1").update({
        title: "Hacked title",
      })
    );
  });

  test("employee cannot change body", async () => {
    const db = authedUser("emp1").firestore();
    await assertFails(
      db.doc("announcements/ann1").update({
        body: "Hacked body",
      })
    );
  });

  test("employee cannot remove existing uids from readBy", async () => {
    const db = authedUser("emp1").firestore();
    // Try to overwrite readBy without the existing "emp2"
    await assertFails(
      db.doc("announcements/ann1").update({
        readBy: ["emp1"],
      })
    );
  });

  test("manager can update title and body", async () => {
    const db = authedUser("manager1").firestore();
    await assertSucceeds(
      db.doc("announcements/ann1").update({
        title: "Updated title",
        body: "Updated body",
      })
    );
  });

  test("manager can delete an announcement", async () => {
    const db = authedUser("manager1").firestore();
    await assertSucceeds(db.doc("announcements/ann1").delete());
  });
});
