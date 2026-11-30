//! Native crypto for Zap transfers, called from Dart over `dart:ffi`.
//!
//! - AES-256-GCM in two shapes: the WebRTC chunk frame
//!   `[uint32 BE plainSize][16-byte tag][ciphertext]` (same bytes as the Dart
//!   `WebRTCChunkCipherPool`) and detached ciphertext + tag (same as the Dart
//!   `OfflineNearbyCipherPool`). The caller supplies the 12-byte nonce and the
//!   AAD, so nonce discipline stays in the Dart transfer code.
//! - Streaming SHA-256 ([`sha`]), identical to `package:crypto`'s `sha256`.
//!
//! The C ABI is small and allocation-free on the hot path: the caller owns
//! every buffer and passes its exact length. Dart stages data in a scratch
//! buffer from [`zap_buffer_alloc`].

use aes_gcm::aead::{AeadInPlace, KeyInit};
use aes_gcm::{Aes256Gcm, Nonce, Tag};
use core::ptr;
use core::slice;
use zeroize::Zeroize;

pub mod sha;

pub const ZAP_OK: i32 = 0;
/// The tag did not verify: wrong key, nonce, AAD, or a tampered frame.
pub const ZAP_ERR_AUTH: i32 = -1;
/// A null pointer, a wrong length, or a frame shorter than its header.
pub const ZAP_ERR_ARGS: i32 = -2;

const KEY_BYTES: usize = 32;
const NONCE_BYTES: usize = 12;
const SIZE_BYTES: usize = 4;
const TAG_BYTES: usize = 16;
const FRAME_HEADER_BYTES: usize = SIZE_BYTES + TAG_BYTES;

/// Opaque per-transfer cipher holding the expanded key schedule.
pub struct ZapAesGcm {
    cipher: Aes256Gcm,
}

/// Builds a shared slice, treating a zero length as empty regardless of the
/// pointer (an empty Dart list may report any address).
/// Whether `[a, a + a_len)` and `[b, b + b_len)` share any byte. Empty ranges
/// never overlap.
fn ranges_overlap(a: usize, a_len: usize, b: usize, b_len: usize) -> bool {
    a_len != 0 && b_len != 0 && a < b.saturating_add(b_len) && b < a.saturating_add(a_len)
}

pub(crate) unsafe fn input<'a>(data: *const u8, len: usize) -> Option<&'a [u8]> {
    if len == 0 {
        return Some(&[]);
    }
    if data.is_null() {
        return None;
    }
    Some(slice::from_raw_parts(data, len))
}

unsafe fn output<'a>(data: *mut u8, len: usize) -> Option<&'a mut [u8]> {
    if len == 0 {
        return Some(&mut []);
    }
    if data.is_null() {
        return None;
    }
    Some(slice::from_raw_parts_mut(data, len))
}

/// Creates a cipher for a 32-byte key. Returns null for any other key length.
/// The key schedule is zeroized when the handle is freed.
///
/// # Safety
/// `key` must point to `key_len` readable bytes.
#[no_mangle]
pub unsafe extern "C" fn zap_aesgcm_new(key: *const u8, key_len: usize) -> *mut ZapAesGcm {
    if key_len != KEY_BYTES {
        return ptr::null_mut();
    }
    let Some(key) = input(key, key_len) else {
        return ptr::null_mut();
    };
    match Aes256Gcm::new_from_slice(key) {
        Ok(cipher) => Box::into_raw(Box::new(ZapAesGcm { cipher })),
        Err(_) => ptr::null_mut(),
    }
}

/// Frees a handle from [`zap_aesgcm_new`]. Null is ignored.
///
/// # Safety
/// `ctx` must be null or a live handle that is not used again.
#[no_mangle]
pub unsafe extern "C" fn zap_aesgcm_free(ctx: *mut ZapAesGcm) {
    if !ctx.is_null() {
        drop(Box::from_raw(ctx));
    }
}

const BUFFER_PREFIX: usize = 16;

/// Allocates a zero-filled scratch buffer of `len` bytes for the caller to
/// stage inputs and outputs in. Free it with [`zap_buffer_free`], which needs
/// only the pointer (the length is stored in front of it).
#[no_mangle]
pub extern "C" fn zap_buffer_alloc(len: usize) -> *mut u8 {
    let Some(total) = len.checked_add(BUFFER_PREFIX) else { return ptr::null_mut() };
    let mut block = vec![0u8; total].into_boxed_slice();
    block[..8].copy_from_slice(&(len as u64).to_le_bytes());
    let base = Box::into_raw(block) as *mut u8;
    unsafe { base.add(BUFFER_PREFIX) }
}

/// Zeroes the first `len` bytes of a live buffer at memset speed, so staged
/// keys or plaintext do not linger between calls. The buffer stays allocated
/// and is read again by the caller, so this write cannot be elided.
///
/// # Safety
/// `data` must be valid for `len` writable bytes (or `len` must be 0).
#[no_mangle]
pub unsafe extern "C" fn zap_buffer_wipe(data: *mut u8, len: usize) {
    if !data.is_null() && len != 0 {
        ptr::write_bytes(data, 0, len);
    }
}

/// Zeroes and frees a buffer from [`zap_buffer_alloc`]. Null is ignored.
///
/// # Safety
/// `data` must be null or a live pointer from [`zap_buffer_alloc`].
#[no_mangle]
pub unsafe extern "C" fn zap_buffer_free(data: *mut u8) {
    if data.is_null() {
        return;
    }
    let base = data.sub(BUFFER_PREFIX);
    let mut len_bytes = [0u8; 8];
    len_bytes.copy_from_slice(slice::from_raw_parts(base, 8));
    let total = u64::from_le_bytes(len_bytes) as usize + BUFFER_PREFIX;
    let mut block = Box::from_raw(ptr::slice_from_raw_parts_mut(base, total));
    // zeroize, not fill(0): a plain write right before the free is a dead store
    // the optimizer may remove, leaving staged keys or plaintext behind.
    block.zeroize();
    drop(block);
}

/// Seals `plain` into `out`, which must be exactly `plain_len + 20` bytes.
///
/// # Safety
/// Every pointer must be valid for its stated length; `out` must not overlap
/// any input; `nonce` must point to 12 bytes.
#[no_mangle]
pub unsafe extern "C" fn zap_aesgcm_seal_frame(
    ctx: *const ZapAesGcm,
    plain: *const u8,
    plain_len: usize,
    nonce: *const u8,
    aad: *const u8,
    aad_len: usize,
    out: *mut u8,
    out_len: usize,
) -> i32 {
    let Some(ctx) = ctx.as_ref() else { return ZAP_ERR_ARGS };
    let Ok(plain_size) = u32::try_from(plain_len) else { return ZAP_ERR_ARGS };
    if out_len != plain_len + FRAME_HEADER_BYTES || nonce.is_null() {
        return ZAP_ERR_ARGS;
    }
    let (Some(plain), Some(aad), Some(out)) =
        (input(plain, plain_len), input(aad, aad_len), output(out, out_len))
    else {
        return ZAP_ERR_ARGS;
    };
    let nonce = Nonce::from_slice(slice::from_raw_parts(nonce, NONCE_BYTES));

    let (header, body) = out.split_at_mut(FRAME_HEADER_BYTES);
    body.copy_from_slice(plain);
    match ctx.cipher.encrypt_in_place_detached(nonce, aad, body) {
        Ok(tag) => {
            header[..SIZE_BYTES].copy_from_slice(&plain_size.to_be_bytes());
            header[SIZE_BYTES..].copy_from_slice(&tag);
            ZAP_OK
        }
        Err(_) => {
            out.zeroize();
            ZAP_ERR_ARGS
        }
    }
}

/// Verifies `frame` and writes its plaintext to `out`, which must be exactly
/// `frame_len - 20` bytes. On failure `out` is zeroed so no unverified
/// plaintext is ever left behind.
///
/// # Safety
/// Every pointer must be valid for its stated length; `out` must not overlap
/// any input; `nonce` must point to 12 bytes.
#[no_mangle]
pub unsafe extern "C" fn zap_aesgcm_open_frame(
    ctx: *const ZapAesGcm,
    frame: *const u8,
    frame_len: usize,
    nonce: *const u8,
    aad: *const u8,
    aad_len: usize,
    out: *mut u8,
    out_len: usize,
) -> i32 {
    let Some(ctx) = ctx.as_ref() else { return ZAP_ERR_ARGS };
    if frame_len < FRAME_HEADER_BYTES
        || out_len != frame_len - FRAME_HEADER_BYTES
        || nonce.is_null()
    {
        return ZAP_ERR_ARGS;
    }
    let (Some(frame), Some(aad), Some(out)) =
        (input(frame, frame_len), input(aad, aad_len), output(out, out_len))
    else {
        return ZAP_ERR_ARGS;
    };
    let nonce = Nonce::from_slice(slice::from_raw_parts(nonce, NONCE_BYTES));
    let tag = Tag::from_slice(&frame[SIZE_BYTES..FRAME_HEADER_BYTES]);

    out.copy_from_slice(&frame[FRAME_HEADER_BYTES..]);
    match ctx.cipher.decrypt_in_place_detached(nonce, aad, out, tag) {
        Ok(()) => ZAP_OK,
        Err(_) => {
            out.zeroize();
            ZAP_ERR_AUTH
        }
    }
}

/// Seals `plain` into `out_ct` (exactly `plain_len` bytes) and writes the
/// 16-byte tag to `out_tag`: the detached shape the nearby transport sends.
///
/// # Safety
/// Every pointer must be valid for its stated length; outputs must not overlap
/// inputs or each other (`out_ct` and `out_tag` are disjoint); `nonce` must
/// point to 12 bytes and `out_tag` to 16 writable bytes. Overlapping outputs
/// are also rejected at runtime with `ZAP_ERR_ARGS`.
#[no_mangle]
pub unsafe extern "C" fn zap_aesgcm_seal_detached(
    ctx: *const ZapAesGcm,
    plain: *const u8,
    plain_len: usize,
    nonce: *const u8,
    aad: *const u8,
    aad_len: usize,
    out_ct: *mut u8,
    out_tag: *mut u8,
) -> i32 {
    let Some(ctx) = ctx.as_ref() else { return ZAP_ERR_ARGS };
    if nonce.is_null() || out_tag.is_null() {
        return ZAP_ERR_ARGS;
    }
    if ranges_overlap(out_ct as usize, plain_len, out_tag as usize, TAG_BYTES) {
        return ZAP_ERR_ARGS;
    }
    let (Some(plain), Some(aad), Some(out)) =
        (input(plain, plain_len), input(aad, aad_len), output(out_ct, plain_len))
    else {
        return ZAP_ERR_ARGS;
    };
    let nonce = Nonce::from_slice(slice::from_raw_parts(nonce, NONCE_BYTES));
    out.copy_from_slice(plain);
    match ctx.cipher.encrypt_in_place_detached(nonce, aad, out) {
        Ok(tag) => {
            ptr::copy_nonoverlapping(tag.as_ptr(), out_tag, TAG_BYTES);
            ZAP_OK
        }
        Err(_) => {
            out.zeroize();
            ZAP_ERR_ARGS
        }
    }
}

/// Verifies `ct` against the 16-byte `tag` and writes the plaintext to
/// `out_plain` (exactly `ct_len` bytes). On failure the output is zeroed.
///
/// # Safety
/// Every pointer must be valid for its stated length; `out_plain` must not
/// overlap inputs; `nonce` must point to 12 bytes and `tag` to 16.
#[no_mangle]
pub unsafe extern "C" fn zap_aesgcm_open_detached(
    ctx: *const ZapAesGcm,
    ct: *const u8,
    ct_len: usize,
    nonce: *const u8,
    aad: *const u8,
    aad_len: usize,
    tag: *const u8,
    out_plain: *mut u8,
) -> i32 {
    let Some(ctx) = ctx.as_ref() else { return ZAP_ERR_ARGS };
    if nonce.is_null() || tag.is_null() {
        return ZAP_ERR_ARGS;
    }
    let (Some(ct), Some(aad), Some(out)) =
        (input(ct, ct_len), input(aad, aad_len), output(out_plain, ct_len))
    else {
        return ZAP_ERR_ARGS;
    };
    let nonce = Nonce::from_slice(slice::from_raw_parts(nonce, NONCE_BYTES));
    let tag = Tag::from_slice(slice::from_raw_parts(tag, TAG_BYTES));
    out.copy_from_slice(ct);
    match ctx.cipher.decrypt_in_place_detached(nonce, aad, out, tag) {
        Ok(()) => ZAP_OK,
        Err(_) => {
            out.zeroize();
            ZAP_ERR_AUTH
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn detached_round_trips_and_matches_frame_tag() {
        let key = [3u8; 32];
        let ctx = unsafe { zap_aesgcm_new(key.as_ptr(), key.len()) };
        let nonce = [9u8; 12];
        let plain = b"nearby chunk bytes".to_vec();
        let mut ct = vec![0u8; plain.len()];
        let mut tag = [0u8; 16];
        let rc = unsafe {
            zap_aesgcm_seal_detached(
                ctx, plain.as_ptr(), plain.len(), nonce.as_ptr(),
                b"aad".as_ptr(), 3, ct.as_mut_ptr(), tag.as_mut_ptr(),
            )
        };
        assert_eq!(rc, ZAP_OK);
        // Same key/nonce/aad as the frame API gives the same ciphertext and tag.
        let frame = seal(ctx, &plain, &nonce, b"aad");
        assert_eq!(&frame[4..20], &tag);
        assert_eq!(&frame[20..], &ct[..]);

        let mut back = vec![0u8; ct.len()];
        let open = |tag: &[u8; 16], back: &mut Vec<u8>| unsafe {
            zap_aesgcm_open_detached(
                ctx, ct.as_ptr(), ct.len(), nonce.as_ptr(),
                b"aad".as_ptr(), 3, tag.as_ptr(), back.as_mut_ptr(),
            )
        };
        assert_eq!(open(&tag, &mut back), ZAP_OK);
        assert_eq!(back, plain);
        let mut bad = tag;
        bad[0] ^= 1;
        assert_eq!(open(&bad, &mut back), ZAP_ERR_AUTH);
        assert!(back.iter().all(|b| *b == 0));

        // The tag may not land inside the ciphertext output.
        let mut shared = vec![0u8; plain.len() + 16];
        let rc = unsafe {
            zap_aesgcm_seal_detached(
                ctx, plain.as_ptr(), plain.len(), nonce.as_ptr(),
                b"aad".as_ptr(), 3, shared.as_mut_ptr(), shared.as_mut_ptr().add(4),
            )
        };
        assert_eq!(rc, ZAP_ERR_ARGS);
        assert!(!ranges_overlap(0, 0, 0, 16));
        assert!(!ranges_overlap(0, 16, 16, 16));
        assert!(ranges_overlap(0, 17, 16, 16));
        unsafe { zap_aesgcm_free(ctx) };
    }

    fn seal(ctx: *const ZapAesGcm, plain: &[u8], nonce: &[u8; 12], aad: &[u8]) -> Vec<u8> {
        let mut out = vec![0u8; plain.len() + FRAME_HEADER_BYTES];
        let rc = unsafe {
            zap_aesgcm_seal_frame(
                ctx, plain.as_ptr(), plain.len(), nonce.as_ptr(),
                aad.as_ptr(), aad.len(), out.as_mut_ptr(), out.len(),
            )
        };
        assert_eq!(rc, ZAP_OK);
        out
    }

    fn open(ctx: *const ZapAesGcm, frame: &[u8], nonce: &[u8; 12], aad: &[u8]) -> (i32, Vec<u8>) {
        let mut out = vec![0xAAu8; frame.len() - FRAME_HEADER_BYTES];
        let rc = unsafe {
            zap_aesgcm_open_frame(
                ctx, frame.as_ptr(), frame.len(), nonce.as_ptr(),
                aad.as_ptr(), aad.len(), out.as_mut_ptr(), out.len(),
            )
        };
        (rc, out)
    }

    #[test]
    fn round_trips_and_rejects_tampering() {
        let key = [7u8; 32];
        let ctx = unsafe { zap_aesgcm_new(key.as_ptr(), key.len()) };
        assert!(!ctx.is_null());
        let nonce = [0u8; 12];
        let plain: Vec<u8> = (0..1000u32).map(|i| i as u8).collect();

        let frame = seal(ctx, &plain, &nonce, b"aad");
        assert_eq!(&frame[..4], &(plain.len() as u32).to_be_bytes());
        assert_eq!(open(ctx, &frame, &nonce, b"aad"), (ZAP_OK, plain.clone()));

        let mut tampered = frame.clone();
        tampered[FRAME_HEADER_BYTES] ^= 1;
        let (rc, out) = open(ctx, &tampered, &nonce, b"aad");
        assert_eq!(rc, ZAP_ERR_AUTH);
        assert!(out.iter().all(|b| *b == 0));
        assert_eq!(open(ctx, &frame, &nonce, b"other").0, ZAP_ERR_AUTH);

        let empty = seal(ctx, &[], &nonce, b"aad");
        assert_eq!(open(ctx, &empty, &nonce, b"aad"), (ZAP_OK, vec![]));
        unsafe { zap_aesgcm_free(ctx) };
    }

    #[test]
    fn scratch_buffers_allocate_and_free() {
        for len in [0usize, 1, 300_000] {
            let data = zap_buffer_alloc(len);
            assert!(!data.is_null());
            unsafe {
                slice::from_raw_parts_mut(data, len).fill(9);
                zap_buffer_free(data);
            }
        }
        unsafe { zap_buffer_free(ptr::null_mut()) };
    }

    #[test]
    fn rejects_bad_arguments() {
        let short = [1u8; 16];
        assert!(unsafe { zap_aesgcm_new(short.as_ptr(), short.len()) }.is_null());
        let key = [0u8; 32];
        let ctx = unsafe { zap_aesgcm_new(key.as_ptr(), key.len()) };
        let nonce = [0u8; 12];
        let mut out = [0u8; 4];
        let rc = unsafe {
            zap_aesgcm_open_frame(
                ctx, short.as_ptr(), short.len(), nonce.as_ptr(),
                ptr::null(), 0, out.as_mut_ptr(), out.len(),
            )
        };
        assert_eq!(rc, ZAP_ERR_ARGS);
        unsafe { zap_aesgcm_free(ctx) };
    }
}
