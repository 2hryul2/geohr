import { assertSucceeds, assertFails } from "@firebase/rules-unit-testing";
import {
  setup,
  cleanup,
  teardown,
  authedUser,
  unauthUser,
  withAdmin,
  seedEmployee,
} from "./helpers";

beforeAll(async () => {
  await setup();
});

beforeEach(async () => {
  await cleanup();
  await seedEmployee("emp1");
  await seedEmployee("emp2");
  await withAdmin(async (db) => {
    await db.doc("users/emp1/notifications/notif1").set({
      title: "Leave approved",
      isRead: false,
      createdAt: new Date(),
    });
  });
});

afterAll(async () => {
  await teardown();
});

describe("notifications", () => {
  test("unauthenticated user cannot create a notification", async () => {
    const db = unauthUser().firestore();
    await assertFails(
      db.doc("users/emp1/notifications/fake").set({
        title: "Spam",
        isRead: false,
      })
    );
  });

  test("authenticated user cannot create a notification (admin only)", async () => {
    const db = authedUser("emp2").firestore();
    await assertFails(
      db.doc("users/emp1/notifications/fake").set({
        title: "Spam",
        isRead: false,
      })
    );
  });

  test("owner cannot create a notification for themselves", async () => {
    const db = authedUser("emp1").firestore();
    await assertFails(
      db.doc("users/emp1/notifications/self").set({
        title: "Self notification",
        isRead: false,
      })
    );
  });

  test("owner can read their own notifications", async () => {
    const db = authedUser("emp1").firestore();
    await assertSucceeds(db.doc("users/emp1/notifications/notif1").get());
  });

  test("other user cannot read someone else's notifications", async () => {
    const db = authedUser("emp2").firestore();
    await assertFails(db.doc("users/emp1/notifications/notif1").get());
  });

  test("owner can update their notification (mark as read)", async () => {
    const db = authedUser("emp1").firestore();
    await assertSucceeds(
      db.doc("users/emp1/notifications/notif1").update({ isRead: true })
    );
  });
});
