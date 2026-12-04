import { onSchedule } from "firebase-functions/v2/scheduler";
import { sweepExpiredTransferData } from "./transfer_session_cleanup";

/** Hourly cleanup of expired transfer sessions and signaling litter. */
export const SweepExpiredTransferData = onSchedule(
  "every 60 minutes",
  async () => {
    const result = await sweepExpiredTransferData();
    console.log("transfer sweep", result);
  }
);
