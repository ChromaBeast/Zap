import * as admin from "firebase-admin";
// Must stay first among local imports: it sets defaults the functions read.
import "./global_options";
import { SocialNudge } from "./social_nudge_callable";
import {
  CancelTransferSession,
  CreateTransferSession,
  KeepTransferSessionAlive,
} from "./transfer_session_callable";
import { GetTurnCredentials } from "./turn_credentials_callable";
import { ReportConnectionTiming } from "./connection_timing_callable";
import { GetNetworkHint } from "./network_hint_callable";
import { CreateTransferRequest } from "./transfer_request_create";
import { RespondTransferRequest } from "./transfer_request_respond";
import { RemoveFriend } from "./friend_remove_callable";
import { AcceptFriendRequest } from "./friend_request_accept_callable";
import { SendFriendRequest } from "./friend_request_send_callable";
import { FindPeopleByEmail, SearchPeople } from "./people_lookup_callable";
import { CheckHandleAvailability, ClaimHandle } from "./handle_callables";
import { BlockUser } from "./block_user_callable";
import { account_delete_v1 } from "./account_delete_callable";
import { user_data_export_v1 } from "./user_data_export_callable";
import { notification_prefs_upsert_v1 } from "./notification_prefs_upsert_callable";
import { alphaSignup } from "./alpha_signup_callable";
import { SweepExpiredTransferData } from "./transfer_sweeper_scheduled";

admin.initializeApp();

export {
  SocialNudge,
  alphaSignup,
  CreateTransferSession,
  KeepTransferSessionAlive,
  CancelTransferSession,
  GetTurnCredentials,
  ReportConnectionTiming,
  GetNetworkHint,
  CreateTransferRequest,
  RespondTransferRequest,
  RemoveFriend,
  AcceptFriendRequest,
  SendFriendRequest,
  FindPeopleByEmail,
  SearchPeople,
  CheckHandleAvailability,
  ClaimHandle,
  BlockUser,
  account_delete_v1,
  user_data_export_v1,
  notification_prefs_upsert_v1,
  SweepExpiredTransferData,
};
