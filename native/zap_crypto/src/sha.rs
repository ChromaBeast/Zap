//! Streaming SHA-256 for transfer checksums.
//!
//! The digest is byte-for-byte the same as `package:crypto`'s `sha256`, so a
//! checksum computed here verifies against one computed in Dart on the peer.

use crate::{input, ZAP_ERR_ARGS, ZAP_OK};
use core::ptr;
use sha2::{Digest, Sha256};

pub const SHA256_BYTES: usize = 32;

/// Opaque running SHA-256.
pub struct ZapSha256 {
    hasher: Sha256,
}

/// Starts a new digest. Free it with [`zap_sha256_free`].
#[no_mangle]
pub extern "C" fn zap_sha256_new() -> *mut ZapSha256 {
    Box::into_raw(Box::new(ZapSha256 { hasher: Sha256::new() }))
}

/// Frees a handle from [`zap_sha256_new`]. Null is ignored.
///
/// # Safety
/// `ctx` must be null or a live handle that is not used again.
#[no_mangle]
pub unsafe extern "C" fn zap_sha256_free(ctx: *mut ZapSha256) {
    if !ctx.is_null() {
        drop(Box::from_raw(ctx));
    }
}

/// Appends `len` bytes.
///
/// # Safety
/// `ctx` must be a live handle and `data` valid for `len` bytes.
#[no_mangle]
pub unsafe extern "C" fn zap_sha256_update(ctx: *mut ZapSha256, data: *const u8, len: usize) -> i32 {
    let Some(ctx) = ctx.as_mut() else { return ZAP_ERR_ARGS };
    let Some(data) = input(data, len) else { return ZAP_ERR_ARGS };
    ctx.hasher.update(data);
    ZAP_OK
}

/// Writes the 32-byte digest to `out` and resets the handle for reuse.
///
/// # Safety
/// `ctx` must be a live handle and `out` valid for 32 writable bytes.
#[no_mangle]
pub unsafe extern "C" fn zap_sha256_finish(ctx: *mut ZapSha256, out: *mut u8) -> i32 {
    let Some(ctx) = ctx.as_mut() else { return ZAP_ERR_ARGS };
    if out.is_null() {
        return ZAP_ERR_ARGS;
    }
    let digest = ctx.hasher.finalize_reset();
    ptr::copy_nonoverlapping(digest.as_ptr(), out, SHA256_BYTES);
    ZAP_OK
}

#[cfg(test)]
mod tests {
    use super::*;

    fn hex(bytes: &[u8]) -> String {
        bytes.iter().map(|b| format!("{b:02x}")).collect()
    }

    #[test]
    fn matches_known_vectors_across_updates() {
        let ctx = zap_sha256_new();
        let mut out = [0u8; 32];
        unsafe {
            assert_eq!(zap_sha256_finish(ctx, out.as_mut_ptr()), ZAP_OK);
            assert_eq!(
                hex(&out),
                "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"
            );
            zap_sha256_update(ctx, b"ab".as_ptr(), 2);
            zap_sha256_update(ctx, b"c".as_ptr(), 1);
            zap_sha256_finish(ctx, out.as_mut_ptr());
            assert_eq!(
                hex(&out),
                "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
            );
            assert_eq!(zap_sha256_update(ptr::null_mut(), b"x".as_ptr(), 1), ZAP_ERR_ARGS);
            zap_sha256_free(ctx);
        }
    }
}
