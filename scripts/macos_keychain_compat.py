"""Version-checked macOS login-Keychain compatibility for free direct builds.

Firebase's default protected Keychain requires a provisioned signing identity.
Use the encrypted, ACL-protected login Keychain on macOS only. Never broaden
access groups or replace credential storage with files/preferences.
"""
import hashlib
import stat
from pathlib import Path

AUTH_PATH = 'firebase-ios-sdk/FirebaseAuth/Sources/Swift/Storage/AuthKeychainServices.swift'
GOOGLE_PATH = 'GoogleUtilities/GoogleUtilities/Environment/SecureStorage/GULKeychainUtils.m'
AUTH_ORIGINAL = '    query[kSecUseDataProtectionKeychain as String] = true'
AUTH_REPLACEMENT = '''    // Zap: encrypted login Keychain for free macOS direct distribution.
    #if os(macOS)
    query[kSecUseDataProtectionKeychain as String] = false
    #else
    query[kSecUseDataProtectionKeychain as String] = true
    #endif'''
GOOGLE_ORIGINAL = '    multiplatformQuery[(__bridge id)kSecUseDataProtectionKeychain] = (__bridge id)kCFBooleanTrue;'
GOOGLE_REPLACEMENT = '''    // Zap: retain the system login Keychain ACL on macOS.
#if TARGET_OS_OSX && !TARGET_OS_MACCATALYST
    multiplatformQuery[(__bridge id)kSecUseDataProtectionKeychain] = (__bridge id)kCFBooleanFalse;
#else
    multiplatformQuery[(__bridge id)kSecUseDataProtectionKeychain] = (__bridge id)kCFBooleanTrue;
#endif'''


def checked_patch(path, expected_hash, original, replacement, count):
    expected_hashes = {expected_hash} if isinstance(expected_hash, str) else set(expected_hash)
    data = Path(path).read_bytes()
    source = data.decode('utf-8')
    # Rebuilding an already patched checkout is safe; undo in memory to verify
    # the entire upstream file, so partial patches or upstream changes fail.
    restored = source.replace(replacement, original)
    if hashlib.sha256(restored.encode('utf-8')).hexdigest() not in expected_hashes:
        raise ValueError(f'Unreviewed SDK source; review the Keychain patch before building: {path}')
    if restored.count(original) != count:
        raise ValueError(f'Unexpected Keychain call sites: {path}')
    patched = restored.replace(original, replacement)
    if source != patched:
        file = Path(path)
        mode = file.stat().st_mode
        # SwiftPM marks checked-out sources read-only. Change only this file
        # while writing the reviewed patch, then restore its original mode.
        file.chmod(mode | stat.S_IWUSR)
        try:
            file.write_bytes(patched.encode('utf-8'))
        finally:
            file.chmod(mode)


def apply(checkouts):
    checkouts = Path(checkouts)
    # Reviewed FirebaseAuth SDK versions: 12.19.0, 13.1.1
    checked_patch(checkouts / AUTH_PATH,
                  {'529f63df964bf3681b165c15e6920441a1ca0b2b716bf119d65be97d47966771',
                   'f57b69f1bf760ed02af67c21175b990fdfef8194163f410a70d1f9bc80288c2b'},
                  AUTH_ORIGINAL, AUTH_REPLACEMENT, 2)
    checked_patch(checkouts / GOOGLE_PATH,
                  '9c583452edb96b11423b3cb0f642295968e896ec164cd233238f190668a653c0',
                  GOOGLE_ORIGINAL, GOOGLE_REPLACEMENT, 1)
