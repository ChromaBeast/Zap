import 'models.dart';
import 'sections/firebase_features.dart';
import 'sections/platform_capability_features.dart';
import 'sections/system_features.dart';
import 'sections/transfer_features.dart';

List<FeatureCompatibility> buildFeatureMatrix() => [
      ...firebaseFeatures,
      ...transferFeatures,
      ...platformCapabilityFeatures,
      ...systemFeatures,
    ];
