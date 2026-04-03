import {
  initializeTestEnvironment,
  RulesTestEnvironment,
  RulesTestContext,
} from "@firebase/rules-unit-testing";
import * as fs from "fs";
import * as path from "path";

let testEnv: RulesTestEnvironment;

export const PROJECT_ID = "geohrm-test";

export async function setup(): Promise<RulesTestEnvironment> {
  testEnv = await initializeTestEnvironment({
    projectId: PROJECT_ID,
    firestore: {
      rules: fs.readFileSync(
        path.resolve(__dirname, "../../firestore.rules"),
        "utf8"
      ),
      host: "127.0.0.1",
      port: 8080,
    },
  });
  return testEnv;
}

export function getEnv(): RulesTestEnvironment {
  return testEnv;
}

export function authedUser(uid: string): RulesTestContext {
  return testEnv.authenticatedContext(uid);
}

export function unauthUser(): RulesTestContext {
  return testEnv.unauthenticatedContext();
}

/** Seed data bypassing security rules. */
export async function withAdmin(
  fn: (firestore: ReturnType<RulesTestContext["firestore"]>) => Promise<void>
): Promise<void> {
  await testEnv.withSecurityRulesDisabled(async (context) => {
    await fn(context.firestore());
  });
}

export async function cleanup(): Promise<void> {
  await testEnv.clearFirestore();
}

export async function teardown(): Promise<void> {
  await testEnv.cleanup();
}

/** Helper to seed a manager user document. */
export async function seedManager(uid: string): Promise<void> {
  await withAdmin(async (db) => {
    await db.doc(`users/${uid}`).set({
      name: "Manager",
      isManager: true,
      role: "manager",
    });
  });
}

/** Helper to seed a regular employee user document. */
export async function seedEmployee(uid: string): Promise<void> {
  await withAdmin(async (db) => {
    await db.doc(`users/${uid}`).set({
      name: "Employee",
      isManager: false,
      role: "employee",
    });
  });
}
