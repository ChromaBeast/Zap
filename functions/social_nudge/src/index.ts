import * as admin from "firebase-admin";
import { SocialNudge } from "./social_nudge_callable";
import {
  CreateTransferSession,
  KeepTransferSessionAlive,
} from "./transfer_session_callable";
import { GetTurnCredentials } from "./turn_credentials_callable";
import { CreateTransferRequest } from "./transfer_request_create";
import { RespondTransferRequest } from "./transfer_request_respond";
import { RemoveFriend } from "./friend_remove_callable";
import { AcceptFriendRequest } from "./friend_request_accept_callable";
import { SendFriendRequest } from "./friend_request_send_callable";
import { FindPeopleByEmail } from "./people_lookup_callable";
import { BlockUser } from "./block_user_callable";

admin.initializeApp();

export {
  SocialNudge,
  CreateTransferSession,
  KeepTransferSessionAlive,
  GetTurnCredentials,
  CreateTransferRequest,
  RespondTransferRequest,
  RemoveFriend,
  AcceptFriendRequest,
  SendFriendRequest,
  FindPeopleByEmail,
  BlockUser,
};
