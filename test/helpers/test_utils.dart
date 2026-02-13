import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Test utilities providing helper functions for common test operations
class TestUtils {
  /// Pumps the widget tree until the specified finder is found or timeout occurs
  /// 
  /// Useful for waiting for async operations to complete in widget tests
  static Future<void> pumpUntilFound(
    WidgetTester tester,
    Finder finder, {
    Duration timeout = const Duration(seconds: 5),
    Duration interval = const Duration(milliseconds: 100),
  }) async {
    final endTime = DateTime.now().add(timeout);
    
    while (DateTime.now().isBefore(endTime)) {
      await tester.pump(interval);
      
      if (finder.evaluate().isNotEmpty) {
        return;
      }
    }
    
    throw TimeoutException(
      'Finder ${finder.toString()} not found after ${timeout.inSeconds} seconds',
    );
  }

  /// Waits for a condition to become true or timeout occurs
  /// 
  /// Useful for waiting for state changes in tests
  static Future<void> waitForCondition(
    bool Function() condition, {
    Duration timeout = const Duration(seconds: 5),
    Duration interval = const Duration(milliseconds: 100),
  }) async {
    final endTime = DateTime.now().add(timeout);
    
    while (DateTime.now().isBefore(endTime)) {
      if (condition()) {
        return;
      }
      await Future.delayed(interval);
    }
    
    throw TimeoutException(
      'Condition not met after ${timeout.inSeconds} seconds',
    );
  }

  /// Creates a mock file stream for testing file transfers
  /// 
  /// Generates a stream of byte chunks simulating file data
  static Stream<List<int>> createMockFileStream(
    int totalSize, {
    int chunkSize = 1024,
  }) async* {
    int remaining = totalSize;
    
    while (remaining > 0) {
      final currentChunkSize = remaining > chunkSize ? chunkSize : remaining;
      yield List<int>.filled(currentChunkSize, 0);
      remaining -= currentChunkSize;
    }
  }

  /// Creates a mock file stream with specific content
  /// 
  /// Useful for testing data integrity during transfers
  static Stream<List<int>> createMockFileStreamWithContent(
    List<int> content, {
    int chunkSize = 1024,
  }) async* {
    int offset = 0;
    
    while (offset < content.length) {
      final end = (offset + chunkSize < content.length)
          ? offset + chunkSize
          : content.length;
      yield content.sublist(offset, end);
      offset = end;
    }
  }

  /// Generates random bytes for testing
  /// 
  /// Useful for property-based testing with random data
  static List<int> generateRandomBytes(int size, {int seed = 42}) {
    final random = _SeededRandom(seed);
    return List<int>.generate(size, (_) => random.nextInt(256));
  }

  /// Verifies that two byte arrays are identical
  /// 
  /// Useful for testing compression/decompression and data integrity
  static bool bytesEqual(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    
    return true;
  }

  /// Creates a test-safe filename by removing invalid characters
  /// 
  /// Useful for testing filename sanitization
  static String sanitizeFilename(String filename) {
    // Remove path separators
    String sanitized = filename.replaceAll(RegExp(r'[/\\]'), '_');
    
    // Remove parent directory references
    sanitized = sanitized.replaceAll('..', '_');
    
    // Keep only safe characters (alphanumeric, dot, underscore, dash, space)
    sanitized = sanitized.replaceAll(RegExp(r'[^a-zA-Z0-9._\- ]'), '_');
    
    // Ensure non-empty
    if (sanitized.isEmpty) {
      sanitized = 'unnamed';
    }
    
    return sanitized;
  }

  /// Pumps the widget tree and settles all animations
  /// 
  /// Wrapper around pumpAndSettle with timeout handling
  static Future<void> pumpAndSettleWithTimeout(
    WidgetTester tester, {
    Duration timeout = const Duration(seconds: 10),
  }) async {
    try {
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
    } catch (e) {
      // If animations don't settle, just pump a few times
      for (int i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }
  }

  /// Finds a widget by its key
  /// 
  /// Convenience method for finding widgets by key
  static Finder findByKey(String key) {
    return find.byKey(Key(key));
  }

  /// Taps a widget and waits for the frame to settle
  /// 
  /// Convenience method for tap interactions
  static Future<void> tapAndSettle(
    WidgetTester tester,
    Finder finder,
  ) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Enters text into a text field and waits for the frame to settle
  /// 
  /// Convenience method for text input
  static Future<void> enterTextAndSettle(
    WidgetTester tester,
    Finder finder,
    String text,
  ) async {
    await tester.enterText(finder, text);
    await tester.pumpAndSettle();
  }

  /// Scrolls until a widget is visible
  /// 
  /// Useful for testing scrollable lists
  static Future<void> scrollUntilVisible(
    WidgetTester tester,
    Finder finder,
    Finder scrollable, {
    double delta = 100.0,
    int maxScrolls = 50,
  }) async {
    for (int i = 0; i < maxScrolls; i++) {
      if (finder.evaluate().isNotEmpty) {
        return;
      }
      
      await tester.drag(scrollable, Offset(0, -delta));
      await tester.pumpAndSettle();
    }
    
    throw Exception('Widget not found after $maxScrolls scrolls');
  }
}

/// Simple seeded random number generator for reproducible tests
class _SeededRandom {
  int _seed;

  _SeededRandom(this._seed);

  int nextInt(int max) {
    _seed = ((_seed * 1103515245) + 12345) & 0x7fffffff;
    return _seed % max;
  }
}
