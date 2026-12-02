/**
 * Zakio's Cloud Functions — the one entry point the Firebase CLI deploys.
 *
 * Adding a function:
 *  1. write it in its own file, inside a folder for its feature:
 *     `src/<feature>/<function_name>.ts` (e.g. `src/children/create_child.ts`);
 *  2. export it below, one line each (the export name is the deployed name):
 *     `export { createChild } from "./children/create_child";`
 * Shared helpers go next to `config.ts` / `sql_connect.ts`, never copied.
 */
import { initializeApp } from "firebase-admin/app";
import { setGlobalOptions } from "firebase-functions";
import { MAX_INSTANCES, REGION } from "./config";

initializeApp();

setGlobalOptions({ region: REGION, maxInstances: MAX_INSTANCES });
