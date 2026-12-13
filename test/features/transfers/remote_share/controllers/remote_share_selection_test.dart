import 'dart:async';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/file_selection/models/selection_models.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_coordinator.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/orchestration/transfer_orchestration_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/progress/transfer_progress_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_telemetry_service.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/connection_preferences.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/zap.dart';
import '../../shared/services/transfer/requests/transfer_request_lifecycle_fakes.dart';
import '../../../../support/smart_transfer_test_support.dart';
import '../../../../shared/get_storage_test_support.dart';
part 'remote_share_selection_test_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Picker picker;
  late _Auth auth;
  late _Friends friends;
  late _ExternalWorkflow workflow;
  late _Remote gateway;
  late FilePickerPlatform previousPicker;
  final file = ShareableFile(name: 'a.txt', size: 3, path: '/tmp/a.txt');
  setUp(() async {
    await Zap.reset();
    Zap.testMode = true;
    previousPicker = FilePickerPlatform.instance;
    picker = _Picker();
    FilePickerPlatform.instance = picker;
    auth = _Auth();
    friends = _Friends();
    workflow = _ExternalWorkflow(auth, friends);
    gateway = _Remote();
    final storage = await initTestStorage('selection');
    Zap.put(SmartTransferCoordinator(
        authService: FakeAuthGateway()..currentUserId = 'me',
        deviceService: FakeDeviceGateway(),
        localNearbyService: FakeLocalGateway(),
        remoteSendWorkflow: gateway,
        storage: storage));
  });
  tearDown(() async {
    FilePickerPlatform.instance = previousPicker;
    await auth.changes.close();
    await Zap.reset();
  });

  test(
      'selection removes duplicate paths, reorder is manual and replacement resets summary',
      () {
    workflow.replaceSelectedFiles([file, file.copyWith()]);
    expect(workflow.selectedFiles, hasLength(1));
    expect(workflow.selectionDedupeSummary.value.skippedCount, 1);
    final other = ShareableFile(name: 'b', size: 2, path: '/tmp/b');
    workflow.replaceSelectedFiles([file, other]);
    expect(workflow.selectionDedupeSummary.value.skippedCount, 0);
    workflow.reorderSelectedFiles([other, file]);
    expect(workflow.selectionSortMode.value, SelectionSortMode.manual);
    expect(workflow.selectedFiles.first, same(other));
    workflow.removeSelectedFile(other);
    expect(workflow.selectedFiles.single, same(file));
    workflow.clearSelectedFiles();
    expect(workflow.selectedFiles, isEmpty);
  });
  test('dropped files are added to the selection without duplicates', () {
    workflow.replaceSelectedFiles([file]);
    final dropped = ShareableFile(name: 'c', size: 3, path: '/tmp/c');
    workflow.addSelectedFiles([file.copyWith(), dropped]);
    expect(workflow.selectedFiles, [same(file), same(dropped)]);
    expect(workflow.selectionDedupeSummary.value.skippedCount, 1);
  });
  test('discarding the selection can be undone', () {
    final other = ShareableFile(name: 'b', size: 2, path: '/tmp/b');
    workflow.replaceSelectedFiles([file, other]);
    final undo = workflow.discardSelectionWithUndo();
    expect(workflow.selectedFiles, isEmpty);
    undo();
    expect(workflow.selectedFiles, [same(file), same(other)]);
    // Undo never overwrites files picked since the discard.
    workflow.discardSelectionWithUndo();
    workflow.replaceSelectedFiles([other]);
    undo();
    expect(workflow.selectedFiles, [same(other)]);
  });
  test(
      'picker merges, applies custom filters and preserves selection on cancel/error',
      () async {
    workflow.replaceSelectedFiles([file]);
    picker.files = [_File('b.txt', 2)];
    await workflow.pickFiles(type: FileType.custom, allowedExtensions: ['txt']);
    expect(picker.extensions, ['txt']);
    expect(workflow.selectedFiles, hasLength(2));
    await workflow
        .pickFiles(allowedExtensions: ['txt'], replaceSelection: true);
    expect(picker.extensions, isNull);
    expect(workflow.selectedFiles.single.name, 'b.txt');
    picker.files = [];
    expect(await workflow.pickFilesForSend(), isTrue);
    picker.error = StateError('denied');
    await workflow.pickFiles();
    expect(workflow.selectedFiles.single.name, 'b.txt');
    workflow.clearSelectedFiles();
    picker.error = null;
    expect(await workflow.pickFilesForSend(), isFalse);
  });
  test(
      'folder selection recurses and keeps selection when folder is empty or cancelled',
      () async {
    final dir = await Directory.systemTemp.createTemp('zap_selection');
    addTearDown(() => dir.delete(recursive: true));
    picker.directory = dir.path;
    workflow.replaceSelectedFiles([file]);
    await workflow.pickFolder(replaceSelection: true);
    expect(workflow.selectedFiles.single, same(file));
    await Directory('${dir.path}/nested').create();
    await File('${dir.path}/nested/a').writeAsString('hello');
    await workflow.pickFolder(replaceSelection: true);
    expect(workflow.selectedFiles.single.size, 5);
    expect(workflow.selectedFiles.single.normalizedRelativePath, 'nested/a');
    picker.directory = null;
    await workflow.pickFolder();
    expect(workflow.selectedFiles, hasLength(1));
    picker.error = StateError('permission');
    await workflow.pickFolder();
    expect(workflow.selectedFiles, hasLength(1));
  });
  test('folder selection skips unreadable subfolders instead of failing',
      () async {
    final dir = await Directory.systemTemp.createTemp('zap_unreadable_pick');
    final locked = Directory('${dir.path}/locked');
    await locked.create();
    await File('${locked.path}/hidden').writeAsString('x');
    await File('${dir.path}/visible').writeAsString('abc');
    await Process.run('chmod', ['000', locked.path]);
    addTearDown(() async {
      await Process.run('chmod', ['755', locked.path]);
      await dir.delete(recursive: true);
    });
    picker.directory = dir.path;
    await workflow.pickFolder(replaceSelection: true);
    expect(workflow.selectedFiles.single.name, 'visible');
    expect(workflow.folderScanState.value.isScanning, isFalse);
  }, skip: Platform.isWindows ? 'POSIX permissions only' : false);
  test('cancelling a folder scan keeps the previous selection', () async {
    final dir = await Directory.systemTemp.createTemp('zap_cancel_pick');
    addTearDown(() => dir.delete(recursive: true));
    for (var i = 0; i < 200; i++) {
      await File('${dir.path}/f$i').writeAsString('$i');
    }
    picker.directory = dir.path;
    workflow.replaceSelectedFiles([file]);
    final pending = workflow.pickFolder(replaceSelection: true);
    void cancelOnStart() {
      if (workflow.folderScanState.value.isScanning) {
        workflow.cancelFolderScan();
      }
    }

    workflow.folderScanState.addListener(cancelOnStart);
    await pending;
    workflow.folderScanState.removeListener(cancelOnStart);
    expect(workflow.selectedFiles.single, same(file));
    expect(workflow.folderScanState.value.isScanning, isFalse);
  });
  test('dedupe summary names duplicates that share a kept file name', () {
    final dup = ShareableFile(name: 'a.txt', size: 3, path: '/tmp/./a.txt');
    workflow.replaceSelectedFiles([file, dup]);
    final summary = workflow.selectionDedupeSummary.value;
    expect(summary.skippedCount, 1);
    expect(summary.skippedNames, ['a.txt']);
  });
  test('a second tap while the same batch is sending does not resend it',
      () async {
    workflow.sendMode.value = TransferSendMode.remote;
    gateway.hold = Completer<void>();
    final second = ShareableFile(name: 'b.txt', size: 4, path: '/tmp/b.txt');
    workflow.replaceSelectedFiles([file, second]);
    final first = workflow.sendSelectedFilesToDevice(sampleDevice());
    await pumpEventQueue();
    // Reordered selection: still the same batch. Not awaited, so a
    // regression fails on the count instead of hanging on the hold.
    workflow.reorderSelectedFiles([second, file]);
    final again = workflow.sendSelectedFilesToDevice(sampleDevice());
    gateway.hold!.complete();
    await Future.wait([first, again]);
    expect(gateway.deviceBatchCalls, 1);
    workflow.replaceSelectedFiles([file]);
    await workflow.sendSelectedFilesToDevice(sampleDevice());
    expect(gateway.deviceBatchCalls, 2);
  });
  test(
      'device send clears successful selection and preserves files when send fails',
      () async {
    workflow.sendMode.value = TransferSendMode.remote;
    workflow.replaceSelectedFiles([file]);
    await workflow.sendSelectedFilesToDevice(sampleDevice());
    expect(gateway.deviceBatchCalls, 1);
    expect(workflow.selectedFiles, isEmpty);
    workflow.replaceSelectedFiles([file]);
    gateway.fail = true;
    await workflow.sendSelectedFilesToDevice(sampleDevice());
    expect(workflow.selectedFiles.single, same(file));
  });
  test(
      'friend send routes known friends; unknown local recipient keeps selected files',
      () async {
    final friend = sampleFriend();
    friends.friends.add(friend);
    workflow.sendMode.value = TransferSendMode.remote;
    workflow.replaceSelectedFiles([file]);
    await workflow.sendSelectedFilesToFriend(friend.friendUserId, 'Friend');
    expect(gateway.friendBatchCalls, 1);
    expect(workflow.selectedFiles, isEmpty);
    workflow.sendMode.value = TransferSendMode.local;
    workflow.replaceSelectedFiles([file]);
    await workflow.sendSelectedFilesToFriend('unknown', 'Unknown');
    expect(workflow.selectedFiles.single, same(file));
  });
  test('signout and unverified accounts preserve selection and do not send',
      () async {
    workflow.replaceSelectedFiles([file]);
    auth.user = null;
    await workflow.sendSelectedFilesToDevice(sampleDevice());
    await workflow.sendSelectedFilesToFriend('friend', 'Friend');
    auth.user = RequestUser('me');
    auth.verified = false;
    await workflow.sendSelectedFilesToDevice(sampleDevice());
    expect(gateway.deviceBatchCalls, 0);
    expect(workflow.selectedFiles.single, same(file));
  });
  test(
      'external shares discard invalid/duplicate paths and show one recipient picker',
      () async {
    final dir = await Directory.systemTemp.createTemp('zap_external');
    addTearDown(() => dir.delete(recursive: true));
    final path = (await File('${dir.path}/a.txt').writeAsString('abc')).path;
    workflow.onFilesShared([]);
    workflow.onFilesShared([_Shared(null), _Shared(' ')]);
    expect(workflow.pickers, 0);
    workflow.onFilesShared([_Shared(path), _Shared(' $path ')]);
    expect(workflow.selectedFiles.single.path, path);
    expect(workflow.selectedFiles.single.size, 3);
    expect(workflow.pickers, 1);
  });

  test('the Auto / Nearby / Internet choice is remembered; Force LAN is Nearby',
      () async {
    await GetStorage.init();
    final box = GetStorage();
    await box.erase();
    box.write(ConnectionPreferences.legacyRoutingModeKey, 'local_lan');
    workflow.restoreSendMode();
    expect(workflow.sendMode.value, TransferSendMode.local);
    workflow.sendMode.value = TransferSendMode.remote;
    expect(box.read<String>(ConnectionPreferences.sendModeKey), 'remote');
    final next = _ExternalWorkflow(auth, friends)..restoreSendMode();
    expect(next.sendMode.value, TransferSendMode.remote);
    await box.erase();
  });
}
