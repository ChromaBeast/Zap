# Decision: local Drift database encryption (SQLCipher)

Date: 2026-11-05. Status: **no-go for now**.

## Findings
- `lib/shared/database/` (Drift, schema v5) stores friends cache, LAN discovery
  and notification tables only (`tables/`).
- Transfer history is not in Drift: `history_service_crypto.dart` and
  `encrypted_local_storage_service.dart` encrypt it, and secrets/keys use
  `flutter_secure_storage` (`secure_storage_service.dart`).
- Android sets `allowBackup=false`, so the DB is not exposed through backups.

## Decision
The unencrypted data is low-sensitivity (social graph cache, LAN peers). The
cost of SQLCipher (native lib on every platform, a plaintext->encrypted
migration, key-loss risk that wipes the user's cache, larger Windows/macOS
builds) outweighs the benefit today.

## Revisit when
- Drift starts storing message content, file names/paths, tokens or keys.
- A threat model or store review requires at-rest encryption for all app data.

## If revisited
Use `sqlcipher_flutter_libs` with Drift's `NativeDatabase` and a random key kept
in `SecureStorageService`; bump schema to v6 with a one-time export/import
migration that falls back to rebuilding the cache from Firestore on failure.
