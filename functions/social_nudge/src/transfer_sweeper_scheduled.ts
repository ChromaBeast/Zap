import { onSchedule } from "firebase-functions/v2/scheduler";
import { sweepExpiredTransferData } from "./transfer_sweeper";

/** Hourly cleanup of expired transfer sessions, requests and litter. */
export const SweepExpiredTransferData = onSchedule(
  {
    schedule: "every 60 minutes",
    // The sweep goes through the trees page by page, one after the other.
    timeoutSeconds: 540,
    memory: "512MiB",
    maxInstances: 1,
  },
  async () => {
    const result = await sweepExpiredTransferData();
    console.log("transfer sweep", result);
  }
);
