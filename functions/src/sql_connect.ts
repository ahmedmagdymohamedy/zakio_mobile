import { DataConnect, getDataConnect } from "firebase-admin/data-connect";
import { SQL_CONNECT } from "./config";

let instance: DataConnect | null = null;

/**
 * The shared SQL Connect (Data Connect) Admin SDK client, created on first
 * use so a function that never touches the database never pays for it.
 *
 * It only works once the SQL Connect service is deployed (which creates its
 * billed Cloud SQL database) — until then, run against the emulator.
 * @return {DataConnect} The client for the `default` connector.
 */
export function sqlConnect(): DataConnect {
  instance ??= getDataConnect({ ...SQL_CONNECT });
  return instance;
}
