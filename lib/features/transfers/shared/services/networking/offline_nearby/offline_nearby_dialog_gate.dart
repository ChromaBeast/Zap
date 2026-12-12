/// Waits (bounded) for another dialog to close so a verification code is not
/// silently skipped. Returns when the slot is free or [timeout] has passed;
/// the caller then shows its dialog regardless (it stacks on top), so the
/// receiver always sees the code before the sender's confirm times out.
Future<void> waitForDialogSlot({
  required bool Function() isDialogOpen,
  Duration timeout = const Duration(seconds: 4),
  Duration poll = const Duration(milliseconds: 150),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (isDialogOpen() && DateTime.now().isBefore(deadline)) {
    await Future<void>.delayed(poll);
  }
}
