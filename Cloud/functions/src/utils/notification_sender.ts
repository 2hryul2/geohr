import * as admin from "firebase-admin";

if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();
const messaging = admin.messaging();

/** Add an in-app notification to a user's sub-collection. */
export async function addNotification(
  uid: string,
  type: string,
  title: string,
  body: string,
  data: Record<string, unknown> = {}
): Promise<void> {
  await db
    .collection("users")
    .doc(uid)
    .collection("notifications")
    .add({
      type,
      title,
      body,
      data,
      isRead: false,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });
}

/** Send FCM push notification to a user (if token exists). */
export async function sendPush(
  uid: string,
  title: string,
  body: string,
  data: Record<string, string> = {}
): Promise<void> {
  const userDoc = await db.collection("users").doc(uid).get();
  const fcmToken = userDoc.data()?.fcmToken as string | undefined;
  if (!fcmToken) return;

  try {
    await messaging.send({
      token: fcmToken,
      notification: { title, body },
      data,
    });
  } catch (e: unknown) {
    // Token might be invalid — silently ignore
    console.warn(`FCM send failed for ${uid}:`, e);
  }
}

/** Send both in-app notification + FCM push. */
export async function notify(
  uid: string,
  type: string,
  title: string,
  body: string,
  data: Record<string, unknown> = {}
): Promise<void> {
  await Promise.all([
    addNotification(uid, type, title, body, data),
    sendPush(uid, title, body),
  ]);
}
