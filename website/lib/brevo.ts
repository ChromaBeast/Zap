interface SendInviteParams {
  email: string;
  appName?: string;
  optInUrl?: string;
  playStoreUrl?: string;
}

const BREVO_API_URL = "https://api.brevo.com/v3";

export async function sendZapAlphaInviteEmail({
  email,
  appName = "Zap",
  optInUrl = "https://play.google.com/apps/testing/com.sheersh.zap",
  playStoreUrl = "https://play.google.com/store/apps/details?id=com.sheersh.zap",
}: SendInviteParams): Promise<{ success: boolean; error?: string }> {
  const apiKey = process.env.BREVO_API_KEY;
  if (!apiKey) {
    return { success: false, error: "BREVO_API_KEY is not configured" };
  }

  const senderEmail = process.env.BREVO_SENDER_EMAIL || "hello@sheershjaiswal.in";
  const senderName = process.env.BREVO_SENDER_NAME || "Zap Team";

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
    <h1>You're invited to test ${appName} on Android</h1>
    <p>Great news! Your Google account (<strong>${email}</strong>) has been whitelisted for the Zap Closed Testing track on Google Play.</p>
    
    <div class="steps">
      <div class="step-item">
        <div class="step-title">Step 1: Accept the Play Store Invite</div>
        <div class="step-desc">Click below to enroll your Google account as an official tester:</div>
        <a href="${optInUrl}" class="btn" target="_blank">Accept Tester Invitation &rarr;</a>
      </div>
      <div class="step-item" style="margin-top: 20px;">
        <div class="step-title">Step 2: Install from Google Play</div>
        <div class="step-desc">Once accepted, download and install Zap on your Android phone:</div>
        <a href="${playStoreUrl}" class="btn" style="background: #222634; color: #f5f6f8; border: 1px solid #363d52;" target="_blank">Open on Google Play</a>
      </div>
    </div>

    <p style="font-size: 12px; color: #64748b;">
      <strong>Note:</strong> Be sure you are signed into Google Play in your browser with <code>${email}</code>. If you run into any issues, reply directly to this email.
    </p>
    <div class="footer">Zap &middot; High-Speed P2P & Remote File Sharing</div>
  </div>
</body>
</html>
`;

  try {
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

    if (!res.ok) {
      const errData = await res.json().catch(() => ({}));
      return { success: false, error: JSON.stringify(errData) };
    }

    return { success: true };
  } catch (err: any) {
    return { success: false, error: err?.message || "Failed to send email" };
  }
}
