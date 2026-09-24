bool accountNeedsHandleClaim({
  required bool hasVerifiedSession,
  required String? handle,
}) {
  return hasVerifiedSession && (handle == null || handle.trim().isEmpty);
}
