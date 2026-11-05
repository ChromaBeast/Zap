// Prints pending alpha tester emails (comma separated) for bulk-adding to
// zap-alpha@googlegroups.com, then marks them "exported".
// Usage: node scripts/export_alpha_testers.js   (needs gcloud ADC for zap-by-sheersh)
const admin = require("firebase-admin");
admin.initializeApp({ projectId: "zap-by-sheersh" });
(async () => {
  const db = admin.firestore();
  const snap = await db.collection("alpha_testers").where("status", "==", "pending").get();
  if (snap.empty) return console.log("No pending testers.");
  console.log(snap.docs.map((d) => d.get("email")).join(", "));
  const batch = db.batch();
  snap.docs.forEach((d) => batch.update(d.ref, { status: "exported" }));
  await batch.commit();
  console.error(`Marked ${snap.size} as exported.`);
})();
