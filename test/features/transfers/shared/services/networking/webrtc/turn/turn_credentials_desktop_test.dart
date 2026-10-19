import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/turn/turn_credentials_service.dart';

void main() {
  test('default production calls preserve desktop REST routing', () async {
    final service = TurnCredentialsService(
      hasAuthenticatedUser: () => true,
      authGuard: ({bool requireVerifiedEmail = false}) async {},
      enablePersistentCache: false,
      invokeFunction: (functions, name, args) async {
        expect(functions, isNull);
        expect(name, 'GetTurnCredentials');
        return {
          'username': 'alice',
          'credential': 'turn-secret',
          'expiresAt': DateTime.now()
              .add(const Duration(hours: 1))
              .millisecondsSinceEpoch,
        };
      },
    );
    expect((await service.getCredentials())?.username, 'alice');
  });
}
