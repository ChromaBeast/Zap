// Prints pending alpha tester emails (comma separated) for bulk-adding to
// zap-alpha@googlegroups.com, then marks them "exported".
// Usage: node scripts/export_alpha_testers.js   (needs gcloud ADC for zap-by-sheersh)
const admin = require("firebase-admin");

// Anyone can submit an address, and it ends up in this terminal and in a
// pasted list, so only plain ones are printed. The rest are left pending and
// named by document id.
const PLAIN_EMAIL = /^[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}$/;

admin.initializeApp({ projectId: "zap-by-sheersh" });
(async () => {
  const db = admin.firestore();
  const snap = await db.collection("alpha_testers").where("status", "==", "pending").get();
  if (snap.empty) return console.log("No pending testers.");
  const isPlain = (d) => {
    const email = d.get("email");
    return typeof email === "string" && PLAIN_EMAIL.test(email);
  };
  const plain = snap.docs.filter(isPlain);
  const skipped = snap.docs.filter((d) => !isPlain(d));
  if (skipped.length > 0) {
    console.error(`Skipped ${skipped.length} unusual addresses, check these documents:`);
    skipped.forEach((d) => console.error(`  alpha_testers/${encodeURIComponent(d.id)}`));
  }
  if (plain.length === 0) return console.log("No pending testers with a plain address.");
  console.log(plain.map((d) => d.get("email")).join(", "));
  // A batch takes at most 500 writes.
  for (let i = 0; i < plain.length; i += 500) {
    const batch = db.batch();
    plain.slice(i, i + 500).forEach((d) => batch.update(d.ref, { status: "exported" }));
    await batch.commit();
  }
  console.error(`Marked ${plain.length} as exported.`);
})();
