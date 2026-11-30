# Builds native/zap_crypto (Rust AES-GCM) and installs zap_crypto.dll next to
# the executable, where WebRTCNativeChunkCipher looks for it.
#
# Without cargo the app still builds and transfers fall back to the Dart cipher
# pool. Release CI sets ZAP_REQUIRE_NATIVE_CRYPTO=1 so a missing toolchain fails
# the build instead of silently shipping the slow path.

set(ZAP_CRYPTO_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../native/zap_crypto")
set(ZAP_CRYPTO_TARGET_DIR "${CMAKE_BINARY_DIR}/zap_crypto")
set(ZAP_CRYPTO_DLL "${ZAP_CRYPTO_TARGET_DIR}/release/zap_crypto.dll")

find_program(ZAP_CARGO cargo HINTS "$ENV{USERPROFILE}/.cargo/bin" "$ENV{CARGO_HOME}/bin")

if(ZAP_CARGO)
  file(GLOB_RECURSE ZAP_CRYPTO_SOURCES CONFIGURE_DEPENDS
    "${ZAP_CRYPTO_DIR}/src/*.rs")
  add_custom_command(
    OUTPUT "${ZAP_CRYPTO_DLL}"
    COMMAND "${ZAP_CARGO}" build --release --locked
      --manifest-path "${ZAP_CRYPTO_DIR}/Cargo.toml"
      --target-dir "${ZAP_CRYPTO_TARGET_DIR}"
    DEPENDS ${ZAP_CRYPTO_SOURCES} "${ZAP_CRYPTO_DIR}/Cargo.toml"
      "${ZAP_CRYPTO_DIR}/Cargo.lock"
    COMMENT "Building zap_crypto (Rust)"
    VERBATIM)
  add_custom_target(zap_crypto ALL DEPENDS "${ZAP_CRYPTO_DLL}")
  add_dependencies(${BINARY_NAME} zap_crypto)
  install(FILES "${ZAP_CRYPTO_DLL}" DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
    COMPONENT Runtime)
elseif("$ENV{ZAP_REQUIRE_NATIVE_CRYPTO}" STREQUAL "1")
  message(FATAL_ERROR
    "ZAP_REQUIRE_NATIVE_CRYPTO=1 but cargo was not found; install Rust.")
else()
  message(WARNING
    "cargo not found: building without zap_crypto; transfers will use the "
    "slower Dart AES-GCM pool.")
endif()
