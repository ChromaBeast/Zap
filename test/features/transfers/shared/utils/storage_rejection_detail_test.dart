import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/utils/storage_rejection_detail.dart';

void main() {
  test('names the folder when space is short', () {
    expect(
        storageRejectionDetail('/storage/emulated/0/Download/Zap/',
            writable: true),
        'Not enough space in Zap: choose another folder.');
  });

  test('handles windows paths and unwritable folders', () {
    expect(storageRejectionDetail(r'C:\Users\me\Downloads', writable: false),
        'Cannot save to Downloads: choose another folder.');
  });

  test('a bare name or root falls back to the whole value', () {
    expect(storageRejectionDetail('Downloads', writable: true),
        'Not enough space in Downloads: choose another folder.');
    expect(storageRejectionDetail('/', writable: true),
        'Not enough space in /: choose another folder.');
  });
}
