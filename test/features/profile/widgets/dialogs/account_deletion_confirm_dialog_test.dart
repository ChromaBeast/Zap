import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/profile/widgets/dialogs/account_deletion_confirm_dialog.dart';

void main() {
  test('validates exact account deletion confirmation phrase', () {
    expect(isAccountDeletionPhraseValid('DELETE'), isTrue);
    expect(isAccountDeletionPhraseValid(' DELETE '), isTrue);
    expect(isAccountDeletionPhraseValid('delete'), isFalse);
    expect(isAccountDeletionPhraseValid('DELETE ACCOUNT'), isFalse);
  });
}
