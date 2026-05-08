import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';

class RemoteShareBinding extends AppModule {
  @override
  void dependencies() {
    if (!AppResources.isRegistered<RemoteShareWorkflow>()) {
      AppResources.lazyPut<RemoteShareWorkflow>(() => RemoteShareWorkflow());
    }
  }
}
