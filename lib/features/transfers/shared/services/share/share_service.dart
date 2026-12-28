import 'package:zap/l10n/app_copy.dart';
import 'dart:async';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/app/routes/app_shell_navigation.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:share_handler/share_handler.dart';
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'shared_files_channel.dart';
import 'package:zap/features/transfers/shared/services/share/shared_path_guard.dart';

import 'dart:io';
import 'package:flutter/widgets.dart';

class ShareService extends AppResource {
  StreamSubscription? _intentSub;
  final _sharedFiles = SharedFilesChannel();

  /// Shares are handled one at a time, in the order they arrived.
  Future<void> _shareQueue = Future<void>.value();
  bool _closed = false;

  @override
  void onInit() {
    super.onInit();

    // Feature only supported on Android/iOS for now. AppPlatform is
    // kIsWeb-aware: raw dart:io Platform throws under dart2js.
    if (!AppPlatform.isAndroid && !AppPlatform.isIOS) return;

    // Android takes the files out of the intent before the plugin sees it.
    if (AppPlatform.isAndroid) {
      unawaited(_sharedFiles.listen((paths, {required outOfSpace}) {
        if (outOfSpace) AppToast.error(AppCopy.text('ui708f6d67'));
        if (paths.isNotEmpty) _enqueue(paths);
      }));
    }

    // Listen for shared files while app is running
    final handler = ShareHandler.instance;
    _intentSub = handler.sharedMediaStream.listen(
      (SharedMedia value) {
        Zap.log("ShareService: Received shared media from stream");
        _enqueue(_attachmentPaths(value));
      },
      onError: (err) {
        Zap.log("ShareService: sharedMediaStream error: $err");
      },
    );

    // Listen for shared files when app is closed (initial intent)
    handler.getInitialSharedMedia().then((
      SharedMedia? value,
    ) {
      if (value != null) {
        Zap.log("ShareService: Received initial shared media");
        _enqueue(_attachmentPaths(value));
      } else {
        Zap.log("ShareService: No initial shared media found");
      }
    });
  }

  List<String> _attachmentPaths(SharedMedia media) =>
      [for (final att in media.attachments ?? []) if (att != null) att.path];

  AuthService? get _auth => Zap.maybeFind<AuthService>();

  void _enqueue(List<String> paths) {
    final uid = _auth?.currentUserId;
    _shareQueue = _shareQueue
        .then((_) => _handleSharedPaths(paths, uid))
        .catchError((Object error) {
      Zap.log('ShareService: could not handle a share: ${error.runtimeType}');
    });
  }

  /// Whether files shared while [uid] was signed in may still be used: not
  /// after a sign-out, and not by the next account. A share that arrived
  /// before the session was restored has no uid and goes to that session.
  bool _isCurrent(String? uid) =>
      !_closed && (uid == null || _auth?.currentUserId == uid);

  Future<void> _handleSharedPaths(List<String> paths, String? uid) async {
    if (!_isCurrent(uid)) return;
    Zap.log("ShareService: Received shared media");
    final auth = _auth;
    if (auth != null && auth.hasVerifiedSession) {
      if (Zap.currentRoute != AppRoutes.navigation) {
        unawaited(Zap.offAllNamed(AppRoutes.navigation));
      }
    } else {
      unawaited(ensureMainShellVisible());
    }

    // Convert attachments to File objects, with intake validation.
    // RemoteShareWorkflow expects objects with a .path property.
    final SharedPathGuard? guard;
    try {
      guard = await SharedPathGuard.forPlatform();
    } catch (e) {
      // Without the app's own directories nothing can be ruled out.
      Zap.log('ShareService: cannot check shared files: $e');
      AppToast.info(AppCopy.text('uicc29904e'));
      return;
    }
    if (!_isCurrent(uid)) return;
    final files = <File>[];
    for (final path in paths) {
      if (path.isEmpty) {
        Zap.log('ShareService: Skipping attachment with empty path');
        continue;
      }
      final file = File(path);
      if (!file.existsSync()) {
        Zap.log('ShareService: Skipping non-existent file at path: $path');
        continue;
      }
      if (guard != null && !guard.allows(path)) {
        Zap.log("ShareService: Skipping a file from Zap's private storage");
        continue;
      }
      files.add(file);
    }

    if (files.isEmpty) {
      Zap.log("ShareService: No files found in shared media");
      return;
    }

    Zap.log(
        "ShareService: Passing ${files.length} files to RemoteShareWorkflow");

    await _dispatchFiles(files, uid);
  }

  Future<void> _dispatchFiles(List<File> files, String? uid) async {
    // Check every 100ms for up to 1 second
    const delay = Duration(milliseconds: 100);
    for (var attempt = 0; attempt < 10; attempt++) {
      if (Zap.isRegistered<RemoteShareWorkflow>()) break;
      Zap.log(
          'ShareService: controller not ready, retrying in ${delay.inMilliseconds}ms (attempt $attempt)');
      await Future<void>.delayed(delay);
      if (!_isCurrent(uid)) return;
    }
    if (!Zap.isRegistered<RemoteShareWorkflow>()) {
      Zap.log('ShareService: gave up waiting for RemoteShareWorkflow');
      AppToast.info(AppCopy.text('uicc29904e'));
      return;
    }
    final controller = Zap.find<RemoteShareWorkflow>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_isCurrent(uid)) controller.onFilesShared(files);
    });
    // The files can arrive while nothing on screen changes.
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  void onClose() {
    _closed = true;
    _intentSub?.cancel();
    if (AppPlatform.isAndroid) _sharedFiles.close();
    super.onClose();
  }
}
