#!/usr/bin/env bun

/**
 * Zap Alpha Tester Approval & Invite Tool
 * 
 * Automates whitelisting and sending Brevo invitation emails:
 * 1. Fetches pending signups from Firestore (or accepts CLI args)
 *    and asks you about each address, wherever it came from, since nobody has
 *    confirmed them
 * 2. Copies approved emails to macOS clipboard (pbcopy)
 * 3. Opens zap-alpha Google Group members page in your browser
 * 4. You paste (Cmd+V) and click "Add" in Google Groups
 * 5. Hit Enter here -> Brevo sends the branded invitation email with steps!
 * 6. Marks testers as "invited" in Firestore
 * 
 * Usage:
 *   node scripts/invite_testers.mjs
 *   node scripts/invite_testers.mjs user1@gmail.com user2@gmail.com
 */

import { execSync } from "child_process";
import readline from "readline";
import {
  MAX_SIGNUP_BATCH,
  approveSignups,
  escapeHtml,
  isSafeEmail,
  splitSignups,
} from "./invite_tester_rules.mjs";

const GOOGLE_GROUP_URL = "https://groups.google.com/g/zap-alpha/members";
const BREVO_API_URL = "https://api.brevo.com/v3";
const PROJECT_ID = "zap-by-sheersh";

const apiKey = process.env.BREVO_API_KEY;
const senderEmail = process.env.BREVO_SENDER_EMAIL || "hello@sheershjaiswal.in";
const senderName = process.env.BREVO_SENDER_NAME || "Zap Team";

async function fetchPendingFromFirestore() {
  try {
    const adminModule = await import("firebase-admin");
    const admin = adminModule.default || adminModule;
    if (!admin.apps.length) {
      admin.initializeApp({ projectId: PROJECT_ID });
    }
    const db = admin.firestore();
    const snap = await db.collection("alpha_testers").where("status", "==", "pending").get();
    return snap.docs.map((doc) => ({ email: doc.get("email"), doc }));
  } catch (err) {
    return [];
  }
}

async function markDocsInvited(docs) {
  if (!docs || docs.length === 0) return;
  try {
    const adminModule = await import("firebase-admin");
    const admin = adminModule.default || adminModule;
    const db = admin.firestore();
    const batch = db.batch();
    for (const d of docs) {
      batch.update(d.ref, {
        status: "invited",
        invitedAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  } catch {}
}

/**
 * Drops unsafe addresses, then has the operator approve the rest one by one.
 * Entries from Firestore carry their `doc`; typed ones do not.
 */
async function chooseSignups(entries) {
  const { safe, rejected } = splitSignups(entries);
  if (rejected.length > 0) {
    // The address itself may hold terminal control codes, so print only the ID.
    console.log(`\n⚠️ Skipped ${rejected.length} invalid or unsafe address(es).`);
    for (const { doc } of rejected) if (doc) console.log(`   alpha_testers/${doc.id}`);
  }
  if (safe.length === 0) return [];

  console.log(`\n${safe.length} address(es) to review. They are NOT confirmed by their owners.`);
  console.log(`Approve only the ones you expect (at most ${MAX_SIGNUP_BATCH} per run; q stops).\n`);
  const rl = readline.createInterface({ input: process.stdin, output: process.stdout });
  const approved = await approveSignups(safe, (question) => new Promise((resolve) => rl.question(question, resolve)));
  rl.close();
  if (approved.length === MAX_SIGNUP_BATCH && safe.length > MAX_SIGNUP_BATCH) {
    console.log(`\nReached the limit of ${MAX_SIGNUP_BATCH}. Run this again for any addresses not asked about.`);
  }
  return approved;
}

async function sendBrevoInvite(email) {
  if (!apiKey) {
    console.log(`[DRY RUN] Would send Brevo invite to: ${email}`);
    return true;
  }

  const optInUrl = "https://play.google.com/apps/testing/com.sheersh.zap";
  const playStoreUrl = "https://play.google.com/store/apps/details?id=com.sheersh.zap";

  const safeEmail = escapeHtml(email);
  const htmlContent = `
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <style>
    body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; background: #0b0c10; color: #f5f6f8; margin: 0; padding: 32px 16px; }
    .card { max-width: 540px; margin: 0 auto; background: #13151b; border: 1px solid #222634; border-radius: 12px; padding: 32px; }
    .tag { display: inline-block; font-size: 11px; font-weight: 700; text-transform: uppercase; color: #38bdf8; letter-spacing: 0.05em; margin-bottom: 8px; }
    h1 { font-size: 22px; margin: 0 0 16px 0; color: #ffffff; }
    p { font-size: 14px; line-height: 1.6; color: #94a3b8; margin: 0 0 16px 0; }
    .steps { background: #1a1e28; border-radius: 8px; padding: 20px; margin: 24px 0; border: 1px solid #282f40; }
    .step-item { margin-bottom: 16px; }
    .step-item:last-child { margin-bottom: 0; }
    .step-title { font-size: 13px; font-weight: 600; color: #ffffff; margin-bottom: 4px; }
    .step-desc { font-size: 12px; color: #94a3b8; }
    .btn { display: inline-block; background: #38bdf8; color: #0b0c10; font-weight: 600; font-size: 13px; text-decoration: none; padding: 10px 20px; border-radius: 6px; margin-top: 6px; }
    .footer { font-size: 11px; color: #64748b; margin-top: 24px; border-top: 1px solid #222634; padding-top: 16px; text-align: center; }
  </style>
</head>
<body>
  <div class="card">
    <div class="tag">Early Access Approved</div>
    <h1>You're invited to test Zap on Android</h1>
    <p>Your Google account (<strong>${safeEmail}</strong>) is now whitelisted for the Zap Closed Testing track on Google Play.</p>
    
    <div class="steps">
      <div class="step-item">
        <div class="step-title">Step 1: Accept the Play Store Invite</div>
        <div class="step-desc">Click below to enroll your Google account as an official tester:</div>
        <a href="${optInUrl}" class="btn" target="_blank">Accept Tester Invitation &rarr;</a>
      </div>
      <div class="step-item" style="margin-top: 20px;">
        <div class="step-title">Step 2: Install from Google Play</div>
        <div class="step-desc">Once accepted, download and install Zap on your Android device:</div>
        <a href="${playStoreUrl}" class="btn" style="background: #222634; color: #f5f6f8; border: 1px solid #363d52;" target="_blank">Open on Google Play</a>
      </div>
    </div>

    <p style="font-size: 12px; color: #64748b;">
      <strong>Note:</strong> Make sure you are signed into Google Play in your browser with <code>${safeEmail}</code>. If you run into any issues, reply directly to this email.
    </p>
    <div class="footer">Zap &middot; High-Speed P2P & Remote File Sharing</div>
  </div>
</body>
</html>
`;

  const res = await fetch(`${BREVO_API_URL}/smtp/email`, {
    method: "POST",
    headers: {
      "api-key": apiKey,
      "Content-Type": "application/json",
      Accept: "application/json",
    },
    body: JSON.stringify({
      sender: { name: senderName, email: senderEmail },
      to: [{ email }],
      subject: `[Invitation] Your access to Zap Closed Testing is ready!`,
      htmlContent,
    }),
  });

  return res.ok;
}

async function main() {
  console.log("\n⚡ Zap Alpha Tester Whitelist & Invite Tool\n");

  let entries = process.argv.slice(2).map((email) => ({ email }));

  if (entries.length === 0) {
    console.log("Checking Firestore for pending signups...");
    entries = await fetchPendingFromFirestore();
  }

  if (entries.length === 0) {
    const rl = readline.createInterface({ input: process.stdin, output: process.stdout });
    const answer = await new Promise((resolve) => {
      rl.question("No pending testers found automatically. Enter email(s) separated by commas (or press Enter to exit): ", resolve);
    });
    rl.close();
    entries = answer.split(",").map((s) => ({ email: s.trim() })).filter(({ email }) => email);
  }

  if (entries.length === 0) {
    console.log("No emails to process. Exiting.");
    process.exit(0);
  }

  const docsByEmail = new Map();
  for (const { email, doc } of await chooseSignups(entries)) docsByEmail.set(email, doc);
  const emails = [...docsByEmail.keys()];
  if (emails.length === 0) {
    console.log("No addresses approved. Exiting.");
    process.exit(0);
  }

  const commaSeparated = emails.join(", ");
  console.log(`\n📋 Found ${emails.length} tester email(s):`);
  console.log(`   ${commaSeparated}\n`);

  // Copy to clipboard on macOS
  try {
    execSync("pbcopy", { input: commaSeparated });
    console.log("✅ Copied to your Mac clipboard! (Ready to Cmd+V)");
  } catch {
    console.log("ℹ️ (Could not auto-copy to clipboard, please copy manually above)");
  }

  // Auto-open Google Groups
  try {
    execSync(`open "${GOOGLE_GROUP_URL}"`);
    console.log("🌐 Opened Google Groups members page in your browser.");
  } catch {
    console.log(`🌐 Google Groups URL: ${GOOGLE_GROUP_URL}`);
  }

  console.log("\n-----------------------------------------------------------");
  console.log("👉 Action: In Google Groups, click 'Add members', paste (Cmd+V), and click 'Add'.");
  console.log("-----------------------------------------------------------\n");

  const rl = readline.createInterface({ input: process.stdin, output: process.stdout });
  await new Promise((resolve) => {
    rl.question("Press [Enter] when added to send the invitation emails via Brevo (or Ctrl+C to cancel): ", resolve);
  });
  rl.close();

  console.log("\nSending Brevo invitations...");
  let sentCount = 0;
  const invitedDocs = [];
  for (const email of emails) {
    process.stdout.write(`  Sending to ${email}... `);
    const ok = await sendBrevoInvite(email);
    if (ok) {
      console.log("Done ✓");
      sentCount++;
      // A dry run sends nothing, so its signups stay pending.
      if (apiKey && docsByEmail.get(email)) invitedDocs.push(docsByEmail.get(email));
    } else {
      console.log("Failed ✗");
    }
  }

  await markDocsInvited(invitedDocs);

  console.log(`\n🎉 Successfully dispatched ${sentCount}/${emails.length} invite emails!\n`);
}

main().catch(console.error);
