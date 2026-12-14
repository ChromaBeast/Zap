/**
 * True only inside the Firebase Local Emulator Suite (the CLI sets
 * FUNCTIONS_EMULATOR=true). Used to skip calls to real Google services that
 * the emulators do not provide, such as FCM. Production never sets it.
 */
export function isFunctionsEmulator(): boolean {
  return process.env.FUNCTIONS_EMULATOR === "true";
}
