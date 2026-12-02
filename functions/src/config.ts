/**
 * Project-wide settings for every function — one place to change them.
 */

/**
 * Where every function runs: the same region as the Realtime Database and
 * SQL Connect, so a function and its data are close.
 */
export const REGION = "europe-west1";

/**
 * Cost guard: at most this many instances of any one function run at the
 * same time. A function that needs more sets its own `maxInstances`.
 */
export const MAX_INSTANCES = 10;

/**
 * The SQL Connect (Data Connect) service the functions talk to — must match
 * `dataconnect/dataconnect.yaml` and `dataconnect/connector/connector.yaml`.
 */
export const SQL_CONNECT = {
  serviceId: "zakio-2e280-service",
  location: REGION,
  connector: "default",
} as const;
