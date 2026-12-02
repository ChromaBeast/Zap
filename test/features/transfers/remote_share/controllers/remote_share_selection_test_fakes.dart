part of 'remote_share_selection_test.dart';

class _Devices extends Fake implements DeviceService {}

class _Friends extends Fake implements FriendsService {
  @override
  final friends = <Friend>[].signal;
}

class _Requests extends Fake implements TransferRequestService {}

class _Progress extends Fake implements TransferProgressService {}

class _WebRTC extends Fake implements WebRTCManager {}

class _Telemetry extends Fake implements TransferTelemetryService {}

class _Direct extends Fake implements DirectTransferService {}

class _Orchestration extends Fake implements TransferOrchestrationService {}

class _Auth extends RequestAuth {
  bool verified = true;
  @override
  bool get hasVerifiedSession => verified;
}

class _Remote extends FakeRemoteGateway {
  bool fail = false;
  Completer<void>? hold;
  @override
  Future<void> sendFilesToDeviceBatch(
      List<ShareableFile> files, DeviceModel device) async {
    if (fail) throw StateError('unreachable');
    await hold?.future;
    await super.sendFilesToDeviceBatch(files, device);
  }
}

class _Picker extends FilePickerPlatform {
  List<PlatformFile> files = [];
  String? directory;
  Object? error;
  List<String>? extensions;
  @override
  Future<List<PlatformFile>> pickFiles(
      {String? dialogTitle,
      String? initialDirectory,
      FileType type = FileType.any,
      List<String>? allowedExtensions,
      Function(FilePickerStatus)? onFileLoading,
      int compressionQuality = 0,
      AndroidOptions androidOptions = const AndroidOptions(),
      DarwinOptions darwinOptions = const DarwinOptions(),
      WindowsOptions windowsOptions = const WindowsOptions(),
      LinuxOptions linuxOptions = const LinuxOptions(),
      WebOptions webOptions = const WebOptions()}) async {
    if (error != null) throw error!;
    extensions = allowedExtensions;
    return files;
  }

  @override
  Future<String?> getDirectoryPath(
      {String? dialogTitle,
      String? initialDirectory,
      AndroidOptions androidOptions = const AndroidOptions(),
      WindowsOptions windowsOptions = const WindowsOptions(),
      LinuxOptions linuxOptions = const LinuxOptions(),
      WebOptions webOptions = const WebOptions()}) async {
    if (error != null) throw error!;
    return directory;
  }
}

class _Shared {
  _Shared(this.path);
  final String? path;
}

class _ExternalWorkflow extends RemoteShareWorkflow {
  _ExternalWorkflow(_Auth auth, _Friends friends)
      : super(
            authService: auth,
            friendsService: friends,
            deviceService: _Devices(),
            requestService: _Requests(),
            progressService: _Progress(),
            webRTCManager: _WebRTC(),
            telemetry: _Telemetry(),
            directTransferService: _Direct(),
            orchestration: _Orchestration());
  int pickers = 0;
  @override
  Future<void> showSendTargetPicker(
      {bool pickIfEmpty = false, bool allowChangeFiles = true}) async {
    pickers++;
  }
}

final class _File extends PlatformFile {
  _File(this.name, this.size);
  @override
  final String name;
  final int size;
  @override
  Uri get uri => Uri.parse('memory:$name');
  @override
  Future<int?> length() async => size;
  @override
  int? lengthSync() => size;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
