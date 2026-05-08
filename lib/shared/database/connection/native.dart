import 'package:drift/drift.dart';
import 'package:drift/native.dart';

DatabaseConnection openConnection() {
  return DatabaseConnection(NativeDatabase.memory());
}
