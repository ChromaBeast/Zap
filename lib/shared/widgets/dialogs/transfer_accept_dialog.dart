import 'package:zap/l10n/app_copy.dart';
import 'dart:io' show Platform;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/shared/state/zap.dart';

import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/shared/widgets/dialogs/app_confirm_dialog.dart';
import 'package:zap/shared/widgets/dialogs/transfer_accept_dialog_file_grouping.dart';
import 'package:zap/shared/widgets/dialogs/transfer_accept_dialog_models.dart';
import 'package:zap/shared/widgets/dialogs/transfer_accept_dialog_sections.dart';

export 'transfer_accept_dialog_models.dart';
export 'transfer_accept_offer_watch.dart';
export 'transfer_accept_dialog_verification_code.dart';

class TransferAcceptDialog extends StatefulWidget {
  const TransferAcceptDialog({
    super.key,
    required this.titleText,
    required this.senderLabel,
    required this.summaryName,
    required this.sizeLabel,
    required this.fileOptions,
    required this.initialDirectory,
    required this.initialDuplicatePolicy,
    this.availableBytes,
    this.rememberSenderLabel,
    this.initialRememberSender = false,
    this.dismissWhen,
    this.dismissedMessage,
    this.onDeclined,
    this.notice,
  });

  final String titleText;
  final String senderLabel;
  final String summaryName;
  final String sizeLabel;
  final List<TransferAcceptFileOption> fileOptions;
  final String initialDirectory;
  final DuplicateNamePolicy initialDuplicatePolicy;
  final int? availableBytes;
  final String? rememberSenderLabel;
  final bool initialRememberSender;

  /// Completes when the offer goes away (sender cancelled, request expired).
  /// The dialog then closes itself with a null decision and a toast.
  final Future<void>? dismissWhen;

  /// Toast shown on [dismissWhen]; defaults to "Sender cancelled".
  final String? dismissedMessage;

  /// Called only when the receiver taps Decline, so callers can tell an
  /// explicit decline from a dismissal (both resolve to a null decision).
  final VoidCallback? onDeclined;

  /// Shown above the offer, e.g. the code to compare with the sender.
  final Widget? notice;

  /// Shows the [dismissWhen] toast; replaceable so tests can observe it.
  @visibleForTesting
  static void Function(String message) showDismissedToast = AppToast.info;

  static Future<TransferAcceptDecision?> show({
    required String titleText,
    required String senderLabel,
    required String summaryName,
    required String sizeLabel,
    required List<TransferAcceptFileOption> fileOptions,
    required String initialDirectory,
    required DuplicateNamePolicy initialDuplicatePolicy,
    int? availableBytes,
    String? rememberSenderLabel,
    bool initialRememberSender = false,
    Future<void>? dismissWhen,
    String? dismissedMessage,
    VoidCallback? onDeclined,
    Widget? notice,
  }) {
    return Zap.dialog<TransferAcceptDecision>(
      TransferAcceptDialog(
        titleText: titleText,
        senderLabel: senderLabel,
        summaryName: summaryName,
        sizeLabel: sizeLabel,
        fileOptions: fileOptions,
        initialDirectory: initialDirectory,
        initialDuplicatePolicy: initialDuplicatePolicy,
        availableBytes: availableBytes,
        rememberSenderLabel: rememberSenderLabel,
        initialRememberSender: initialRememberSender,
        dismissWhen: dismissWhen,
        dismissedMessage: dismissedMessage,
        onDeclined: onDeclined,
        notice: notice,
      ),
      barrierDismissible: false,
    );
  }

  @override
  State<TransferAcceptDialog> createState() => _TransferAcceptDialogState();
}

class _TransferAcceptDialogState extends State<TransferAcceptDialog> {
  late final Set<String> _selectedFileIds;
  late String _destinationDirectory;
  late DuplicateNamePolicy _duplicatePolicy;
  late bool _rememberSender;
  bool _isPickingDirectory = false;

  @override
  void initState() {
    super.initState();
    _destinationDirectory = widget.initialDirectory;
    _duplicatePolicy = widget.initialDuplicatePolicy;
    _rememberSender = widget.initialRememberSender;
    _selectedFileIds = widget.fileOptions
        .where((file) => file.initiallySelected)
        .map((file) => file.id)
        .toSet();
    widget.dismissWhen?.then(
      (_) => _dismissBySender(),
      // A failed watch means "unknown", not "cancelled": leave it open.
      onError: (Object error) =>
          Zap.log('TransferAcceptDialog: dismiss watch failed: $error'),
    );
  }

  bool _closed = false;

  void _close([TransferAcceptDecision? decision]) {
    if (_closed || !mounted) return;
    _closed = true;
    Navigator.of(context).pop(decision);
  }

  void _dismissBySender() {
    if (_closed || !mounted) return;
    _close();
    TransferAcceptDialog.showDismissedToast(
        widget.dismissedMessage ?? AppCopy.text('uiSenderCancelled'));
  }

  int get _selectedBytes {
    return widget.fileOptions
        .where((file) => _selectedFileIds.contains(file.id))
        .fold<int>(0, (sum, file) => sum + file.size);
  }

  Future<void> _pickDirectory() async {
    if (kIsWeb || _isPickingDirectory) return;
    setState(() => _isPickingDirectory = true);
    try {
      // dart:io needs a path; pickDirectory() returns a content:// Uri on Android.
      // ignore: deprecated_member_use
      final path = await FilePicker.getDirectoryPath(
        dialogTitle: AppCopy.text('uiChooseReceiveFolder'),
        initialDirectory:
            _supportsInitialDirectory() ? _destinationDirectory : null,
      );
      if (!mounted || path == null || path.isEmpty) return;
      setState(() => _destinationDirectory = path);
    } finally {
      if (mounted) setState(() => _isPickingDirectory = false);
    }
  }

  bool _supportsInitialDirectory() {
    if (kIsWeb) return false;
    return Platform.isWindows || Platform.isLinux || Platform.isMacOS;
  }

  void _toggleFile(TransferAcceptFileOption file) {
    setState(() {
      if (_selectedFileIds.contains(file.id)) {
        _selectedFileIds.remove(file.id);
      } else {
        _selectedFileIds.add(file.id);
      }
    });
  }

  void _toggleGroup(AcceptDialogFileGroup group) {
    setState(() {
      final allSelected = group.files.every(
        (f) => _selectedFileIds.contains(f.id),
      );
      if (allSelected) {
        for (final file in group.files) {
          _selectedFileIds.remove(file.id);
        }
      } else {
        for (final file in group.files) {
          _selectedFileIds.add(file.id);
        }
      }
    });
  }

  void _submit() {
    if (_selectedFileIds.isEmpty) return;
    _close(
      TransferAcceptDecision(
        acceptedFileIds: _selectedFileIds.toList(growable: false),
        destinationDirectory: _destinationDirectory,
        duplicatePolicy: _duplicatePolicy,
        rememberSenderTrust: _rememberSender,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppConfirmDialog(
      titleText: widget.titleText,
      content: TransferAcceptContent(
        notice: widget.notice,
        titleText: widget.titleText,
        senderLabel: widget.senderLabel,
        summaryName: widget.summaryName,
        sizeLabel: widget.sizeLabel,
        destinationDirectory: _destinationDirectory,
        availableBytes: widget.availableBytes,
        canChooseDirectory: !kIsWeb,
        isPickingDirectory: _isPickingDirectory,
        duplicatePolicy: _duplicatePolicy,
        fileOptions: widget.fileOptions,
        selectedFileIds: _selectedFileIds,
        selectedBytes: _selectedBytes,
        rememberSenderLabel: widget.rememberSenderLabel,
        rememberSender: _rememberSender,
        onPickDirectory: _pickDirectory,
        onSelectPolicy: (policy) => setState(() => _duplicatePolicy = policy),
        onToggleFile: _toggleFile,
        onToggleGroup: _toggleGroup,
        onToggleRememberSender: (value) =>
            setState(() => _rememberSender = value),
      ),
      secondaryLabel: AppCopy.text('uicb4844e6'),
      onSecondary: () {
        if (!_closed) widget.onDeclined?.call();
        _close();
      },
      // Disabled, not relabelled, while nothing is selected.
      primaryAction: AppButton(
        key: const ValueKey('transfer_accept_primary'),
        onTap: _selectedFileIds.isEmpty ? null : _submit,
        label: AppCopy.text('ui744f18ca'),
        variant: AppButtonVariant.primary,
      ),
    );
  }
}
