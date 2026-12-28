import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/history/screens/file_preview_image_widget.dart';
import 'package:zap/features/transfers/history/widgets/bounded_file_image.dart';
import 'package:zap/features/transfers/history/widgets/file_exists_builder.dart';

ImageProvider _provider(WidgetTester tester) =>
    tester.widget<Image>(find.byType(Image)).image;

/// Polls (real time) until the builder has reported a non-null result.
Future<void> _settle(WidgetTester tester, List<bool?> seen) async {
  for (var i = 0; i < 100 && seen.last == null; i++) {
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump();
  }
}

/// A valid all-black 1-bit PNG: a few kilobytes on disk whatever its size.
Uint8List _blankPng(int width, int height) {
  int crc32(List<int> bytes) {
    var crc = 0xFFFFFFFF;
    for (final byte in bytes) {
      crc ^= byte;
      for (var i = 0; i < 8; i++) {
        crc = crc & 1 == 1 ? 0xEDB88320 ^ (crc >> 1) : crc >> 1;
      }
    }
    return crc ^ 0xFFFFFFFF;
  }

  List<int> uint32(int value) =>
      [for (var shift = 24; shift >= 0; shift -= 8) (value >> shift) & 0xFF];
  List<int> chunk(String type, List<int> data) {
    final body = [...type.codeUnits, ...data];
    return [...uint32(data.length), ...body, ...uint32(crc32(body))];
  }

  final rows = Uint8List((1 + (width + 7) ~/ 8) * height);
  return Uint8List.fromList([
    ...[137, 80, 78, 71, 13, 10, 26, 10],
    ...chunk('IHDR', [...uint32(width), ...uint32(height), 1, 0, 0, 0, 0]),
    ...chunk('IDAT', zlib.encode(rows)),
    ...chunk('IEND', const []),
  ]);
}

/// Decodes [provider]: null when it worked, otherwise the error.
Future<Object?> _decodeError(ImageProvider provider) {
  final result = Completer<Object?>();
  provider.resolve(ImageConfiguration.empty).addListener(ImageStreamListener(
        (image, _) {
          image.dispose();
          if (!result.isCompleted) result.complete(null);
        },
        onError: (error, _) {
          if (!result.isCompleted) result.complete(error);
        },
      ));
  return result.future.timeout(const Duration(seconds: 20));
}

void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('preview_test'));
  tearDown(() => dir.deleteSync(recursive: true));

  testWidgets('decodes at screen width, then full-res once zoomed',
      (tester) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(800, 1600); // 400 logical wide
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(
      home: FilePreviewImageWidget(filePath: '${dir.path}/photo.jpg'),
    ));

    final initial = _provider(tester);
    expect(initial, isA<ResizeImage>());
    expect((initial as ResizeImage).width, 800);
    expect(initial.height, 1600);
    expect(initial.policy, ResizeImagePolicy.fit);
    expect(initial.imageProvider, isA<FileImage>());
    expect(tester.widget<Image>(find.byType(Image)).gaplessPlayback, isTrue);

    // Double-tap zooms to 2.5x, past the 1.5x threshold.
    final center = tester.getCenter(find.byType(Image));
    await tester.tapAt(center);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(center);
    await tester.pump();

    final zoomed = _provider(tester) as ResizeImage;
    expect(zoomed.width, 4096);
    expect(zoomed.height, 4096);

    // Double-tap again resets zoom and returns to the bounded decode.
    await tester.tapAt(center);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(center);
    await tester.pump();
    expect((_provider(tester) as ResizeImage).width, 800);
    await tester.pump(const Duration(seconds: 1));
  });

  test('pictures with an extreme pixel count are not decoded', () {
    expect(BoundedFileImage.allows(8000, 6000), isTrue);
    // Only JPEG is scaled down while it is decoded.
    expect(BoundedFileImage.allows(12000, 9000), isFalse);
    expect(BoundedFileImage.allows(12000, 9000, isJpeg: true), isTrue);
    expect(BoundedFileImage.allows(50000, 50000, isJpeg: true), isFalse);
  });

  testWidgets('an oversized or broken picture fails before it is decoded',
      (tester) async {
    BoundedFileImage image(String name, List<int> bytes) =>
        BoundedFileImage(File('${dir.path}/$name')..writeAsBytesSync(bytes));
    final results = await tester.runAsync(() async => [
          await _decodeError(image('small.png', _blankPng(20, 10))),
          await _decodeError(image('huge.png', _blankPng(10000, 6000))),
          await _decodeError(image('broken.png', [1, 2, 3])),
        ]);
    expect(results![0], isNull);
    expect(results[1], isA<StateError>());
    expect(results[1].toString(), contains('too large to preview'));
    expect(results[2], isNotNull);
  });

  group('FileExistsBuilder', () {
    Widget host(String? path, List<bool?> seen) => MaterialApp(
          home: FileExistsBuilder(
            path: path,
            builder: (_, exists) {
              seen.add(exists);
              return const SizedBox();
            },
          ),
        );

    testWidgets('reports missing file asynchronously', (tester) async {
      final seen = <bool?>[];
      await tester.pumpWidget(host('${dir.path}/gone.jpg', seen));
      await _settle(tester, seen);
      expect(seen.first, isNull);
      expect(seen.last, isFalse);
    });

    testWidgets('reports existing file and empty path', (tester) async {
      final file = File('${dir.path}/a.jpg')..writeAsBytesSync([1, 2, 3]);
      final seen = <bool?>[];
      await tester.pumpWidget(host(file.path, seen));
      await _settle(tester, seen);
      expect(seen.last, isTrue);

      final empty = <bool?>[];
      await tester.pumpWidget(host(null, empty));
      expect(empty.last, isFalse);
    });
  });
}
