import { setGlobalOptions } from "firebase-functions/v2";

/**
 * Default ceiling for every function, so a traffic spike or a loop cannot
 * scale instances (and the bill) without bound. A function that sets its own
 * `maxInstances` keeps it, e.g. alphaSignup (5).
 *
 * Import this module before any module that defines a function: the options
 * are read when each function is declared.
 */
export const DEFAULT_MAX_INSTANCES = 50;

setGlobalOptions({ maxInstances: DEFAULT_MAX_INSTANCES });
