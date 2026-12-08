import 'package:flutter_test/flutter_test.dart';
import 'package:zap/app/providers/app_router.dart';
import 'package:zap/app/routes/app_routes.dart';

/// Routes a signed-out user must not reach.
const _protected = [
  AppRoutes.navigation,
  AppRoutes.history,
  AppRoutes.scanQr,
  AppRoutes.showQr,
  AppRoutes.fileSelection,
  AppRoutes.profile,
  AppRoutes.settings,
  AppRoutes.setupChecklist,
  AppRoutes.addFriend,
  AppRoutes.accountData,
  AppRoutes.handleSetup,
  AppRoutes.notifications,
  AppRoutes.filePreview,
  AppRoutes.fileDetails,
];

const _authScreens = [
  AppRoutes.login,
  AppRoutes.signup,
  AppRoutes.forgotPassword,
];

void main() {
  var handleLookups = 0;

  Future<String?> redirect(
    String location, {
    bool isReady = true,
    bool signedIn = false,
    bool? hasHandle = true,
  }) {
    return redirectForLocation(
      location,
      isReady: isReady,
      hasVerifiedSession: () => signedIn,
      hasHandle: () async {
        handleLookups++;
        return hasHandle;
      },
    );
  }

  setUp(() => handleLookups = 0);

  test('leaves every navigation alone until auth is ready', () async {
    for (final location in [..._protected, ..._authScreens, '/nowhere']) {
      expect(await redirect(location, isReady: false), isNull,
          reason: location);
    }
    expect(handleLookups, 0);
  });

  group('signed out', () {
    for (final location in _protected) {
      test('is sent from $location to login', () async {
        expect(await redirect(location), AppRoutes.login);
      });
    }

    for (final location in [
      ..._authScreens,
      AppRoutes.root,
      AppRoutes.onboarding,
    ]) {
      test('may open $location', () async {
        expect(await redirect(location), isNull);
      });
    }

    test('is sent home from an unknown location', () async {
      expect(await redirect('/nowhere'), AppRoutes.root);
    });

    test('never looks up a handle', () async {
      await redirect(AppRoutes.navigation);
      await redirect(AppRoutes.login);
      expect(handleLookups, 0);
    });
  });

  group('signed in with a handle', () {
    for (final location in [..._authScreens, AppRoutes.root]) {
      test('skips $location to the app', () async {
        expect(await redirect(location, signedIn: true), AppRoutes.navigation);
      });
    }

    for (final location
        in _protected.where((l) => l != AppRoutes.handleSetup)) {
      test('may open $location', () async {
        expect(await redirect(location, signedIn: true), isNull);
      });
    }

    test('leaves handle setup for the app', () async {
      expect(await redirect(AppRoutes.handleSetup, signedIn: true),
          AppRoutes.navigation);
    });

    test('may open onboarding', () async {
      expect(await redirect(AppRoutes.onboarding, signedIn: true), isNull);
    });

    test('is sent to the app from an unknown location', () async {
      expect(await redirect('/nowhere', signedIn: true), AppRoutes.navigation);
    });
  });

  group('signed in without a handle', () {
    for (final location in [
      AppRoutes.navigation,
      AppRoutes.settings,
      AppRoutes.login,
      AppRoutes.root,
    ]) {
      test('is sent from $location to handle setup', () async {
        expect(await redirect(location, signedIn: true, hasHandle: false),
            AppRoutes.handleSetup);
      });
    }

    test('stays on handle setup', () async {
      expect(
          await redirect(AppRoutes.handleSetup,
              signedIn: true, hasHandle: false),
          isNull);
    });
  });

  group('signed in when the handle lookup fails', () {
    // An unknown answer must not send an existing account to pick a handle.
    test('may open the app', () async {
      expect(
          await redirect(AppRoutes.navigation, signedIn: true, hasHandle: null),
          isNull);
    });

    test('is not pushed into or out of handle setup', () async {
      expect(
          await redirect(AppRoutes.handleSetup,
              signedIn: true, hasHandle: null),
          isNull);
    });

    test('still skips the login screen', () async {
      expect(await redirect(AppRoutes.login, signedIn: true, hasHandle: null),
          AppRoutes.navigation);
    });
  });
}
