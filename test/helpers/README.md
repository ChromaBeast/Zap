# Test Helpers

This directory contains test infrastructure utilities for the UniShare testing suite.

## Files

### test_fixtures.dart
Provides factory methods for creating common test data objects:
- `createMockUser()` - Creates mock Firebase User objects
- `createMockDevice()` - Creates mock DeviceModel objects
- `createMockFile()` - Creates mock PlatformFile objects
- `createMockFilePickerResult()` - Creates mock FilePickerResult objects
- `createMockNotificationPayload()` - Creates mock notification payloads
- `createMockTransferMetadata()` - Creates mock transfer metadata
- `createMockFriendRequest()` - Creates mock friend request data
- `createMockWebRTCOffer()` - Creates mock WebRTC offer/answer data
- `createMockICECandidate()` - Creates mock ICE candidate data

### test_utils.dart
Provides helper functions for common test operations:
- `pumpUntilFound()` - Waits for a widget to appear in the tree
- `waitForCondition()` - Waits for a condition to become true
- `createMockFileStream()` - Creates mock file streams for testing transfers
- `generateRandomBytes()` - Generates random bytes for testing
- `bytesEqual()` - Compares byte arrays for equality
- `sanitizeFilename()` - Sanitizes filenames for testing
- `pumpAndSettleWithTimeout()` - Pumps widget tree with timeout handling
- `tapAndSettle()` - Taps a widget and waits for frame to settle
- `enterTextAndSettle()` - Enters text and waits for frame to settle
- `scrollUntilVisible()` - Scrolls until a widget is visible

## Usage

Import these utilities in your test files:

```dart
import 'package:unishare_app/test/helpers/test_fixtures.dart';
import 'package:unishare_app/test/helpers/test_utils.dart';

// In your test
final mockUser = TestFixtures.createMockUser(
  uid: 'test-123',
  email: 'test@example.com',
);

await TestUtils.pumpUntilFound(tester, find.text('Login'));
```
