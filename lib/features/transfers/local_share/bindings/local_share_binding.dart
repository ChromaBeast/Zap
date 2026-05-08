import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/transfers/local_share/controllers/local_share_workflow.dart';

class LocalShareBinding extends AppModule {
  @override
  void dependencies() {
    if (!AppResources.isRegistered<LocalShareWorkflow>()) {
      AppResources.put(LocalShareWorkflow(), permanent: true);
    }
  }
}
