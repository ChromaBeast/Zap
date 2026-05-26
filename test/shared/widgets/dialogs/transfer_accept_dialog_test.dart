import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/shared/widgets/dialogs/transfer_accept_dialog_models.dart';

void main() {
  group('TransferAcceptFileOption', () {
    test('creates with required parameters', () {
      const option = TransferAcceptFileOption(
        id: 'file-1',
        name: 'test.pdf',
        size: 1024,
      );

      expect(option.id, 'file-1');
      expect(option.name, 'test.pdf');
      expect(option.size, 1024);
      expect(option.relativePath, isNull);
      expect(option.sha256, isNull);
      expect(option.initiallySelected, isTrue);
    });

    test('creates with all parameters', () {
      const option = TransferAcceptFileOption(
        id: 'file-2',
        name: 'document.pdf',
        size: 2048,
        relativePath: 'folder/document.pdf',
        sha256: 'abc123',
        initiallySelected: false,
      );

      expect(option.id, 'file-2');
      expect(option.relativePath, 'folder/document.pdf');
      expect(option.sha256, 'abc123');
      expect(option.initiallySelected, isFalse);
    });
  });

  group('TransferAcceptDecision', () {
    test('creates with required parameters', () {
      const decision = TransferAcceptDecision(
        acceptedFileIds: ['file-1', 'file-2'],
        destinationDirectory: '/downloads',
        duplicatePolicy: DuplicateNamePolicy.rename,
      );

      expect(decision.acceptedFileIds, ['file-1', 'file-2']);
      expect(decision.destinationDirectory, '/downloads');
      expect(decision.duplicatePolicy, DuplicateNamePolicy.rename);
      expect(decision.rememberSenderTrust, isFalse);
    });

    test('creates with remember sender trust', () {
      const decision = TransferAcceptDecision(
        acceptedFileIds: ['file-1'],
        destinationDirectory: '/downloads',
        duplicatePolicy: DuplicateNamePolicy.replace,
        rememberSenderTrust: true,
      );

      expect(decision.rememberSenderTrust, isTrue);
    });

    test('supports skip duplicate policy', () {
      const decision = TransferAcceptDecision(
        acceptedFileIds: ['file-3'],
        destinationDirectory: '/downloads',
        duplicatePolicy: DuplicateNamePolicy.skip,
      );

      expect(decision.duplicatePolicy, DuplicateNamePolicy.skip);
    });

    test('supports all duplicate policy values', () {
      final values = DuplicateNamePolicy.values.toSet();

      expect(
        values,
        {
          DuplicateNamePolicy.rename,
          DuplicateNamePolicy.replace,
          DuplicateNamePolicy.skip,
        },
      );
    });
  });
}
