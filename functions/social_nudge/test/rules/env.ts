import { readFileSync } from "fs";
import { resolve } from "path";
import {
  initializeTestEnvironment,
  RulesTestEnvironment,
} from "@firebase/rules-unit-testing";

const root = resolve(__dirname, "../../../..");
const host = (value: string | undefined, fallback: number) => {
  const [h, p] = (value ?? `127.0.0.1:${fallback}`).split(":");
  return { host: h, port: Number(p) };
};

export async function createEnv(): Promise<RulesTestEnvironment> {
  return initializeTestEnvironment({
    projectId: "demo-zap-rules",
    firestore: {
      rules: readFileSync(resolve(root, "firestore.rules"), "utf8"),
      ...host(process.env.FIRESTORE_EMULATOR_HOST, 8080),
    },
    database: {
      rules: readFileSync(resolve(root, "database.rules.json"), "utf8"),
      ...host(process.env.FIREBASE_DATABASE_EMULATOR_HOST, 9000),
    },
  });
}
