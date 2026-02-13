import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/core/utils/compression_utils.dart';
import 'dart:math';
import 'dart:typed_data';

/// Property-based test for compression round-trip integrity
/// Feature: unishare-testing, Property 3: Compression Round-Trip Integrity
/// **Validates: Requirements 2.12**
void main() {
  group('Compression Round-Trip Properties', () {
    test('compression and decompression preserve data integrity', () {
      final random = Random(42); // Seed for reproducibility
      
      // Run 100 iterations with randomly generated data
      for (int i = 0; i < 100; i++) {
        // Generate random byte array
        final originalData = _generateRandomBytes(random, i);
        
        // Compress the data
        final compressed = CompressionUtils.compress(originalData);
        
        // Decompress the data
        final decompressed = CompressionUtils.decompress(compressed);
        
        // Verify the decompressed data matches the original
        expect(decompressed.length, originalData.length,
            reason: 'Decompressed data should have the same length as original');
        expect(_bytesEqual(decompressed, originalData), true,
            reason: 'Decompressed data should be identical to original data');
      }
    });

    test('compression round-trip works for empty data', () {
      final emptyData = Uint8List(0);
      
      final compressed = CompressionUtils.compress(emptyData);
      final decompressed = CompressionUtils.decompress(compressed);
      
      expect(decompressed.length, 0,
          reason: 'Empty data should remain empty after round-trip');
      expect(_bytesEqual(decompressed, emptyData), true);
    });

    test('compression round-trip works for single byte', () {
      final random = Random(123);
      
      for (int i = 0; i < 100; i++) {
        final singleByte = Uint8List.fromList([random.nextInt(256)]);
        
        final compressed = CompressionUtils.compress(singleByte);
        final decompressed = CompressionUtils.decompress(compressed);
        
        expect(_bytesEqual(decompressed, singleByte), true,
            reason: 'Single byte should be preserved after round-trip');
      }
    });

    test('compression round-trip works for highly compressible data', () {
      final random = Random(456);
      
      for (int i = 0; i < 50; i++) {
        // Generate highly compressible data (repeated patterns)
        final compressibleData = _generateCompressibleData(random, i);
        
        final compressed = CompressionUtils.compress(compressibleData);
        final decompressed = CompressionUtils.decompress(compressed);
        
        expect(_bytesEqual(decompressed, compressibleData), true,
            reason: 'Highly compressible data should be preserved after round-trip');
        
        // Verify compression actually reduced size
        expect(compressed.length, lessThan(compressibleData.length),
            reason: 'Highly compressible data should be smaller after compression');
      }
    });

    test('compression round-trip works for incompressible data', () {
      final random = Random(789);
      
      for (int i = 0; i < 50; i++) {
        // Generate random data (incompressible)
        final incompressibleData = _generateRandomBytes(random, i);
        
        final compressed = CompressionUtils.compress(incompressibleData);
        final decompressed = CompressionUtils.decompress(compressed);
        
        expect(_bytesEqual(decompressed, incompressibleData), true,
            reason: 'Incompressible data should be preserved after round-trip');
      }
    });

    test('compression round-trip works for text data', () {
      final textSamples = [
        'Hello, World!',
        'The quick brown fox jumps over the lazy dog',
        'Lorem ipsum dolor sit amet, consectetur adipiscing elit',
        '{"name": "test", "value": 123}',
        '<html><body><h1>Test</h1></body></html>',
        'a' * 1000, // Repeated character
        '0123456789' * 100, // Repeated pattern
        '\n\n\n\n\n', // Whitespace
        'Mixed content: 123 ABC xyz !@# \n\t',
      ];

      for (final text in textSamples) {
        final originalData = Uint8List.fromList(text.codeUnits);
        
        final compressed = CompressionUtils.compress(originalData);
        final decompressed = CompressionUtils.decompress(compressed);
        
        expect(_bytesEqual(decompressed, originalData), true,
            reason: 'Text data should be preserved after round-trip: "$text"');
      }
    });

    test('compression round-trip works for binary data patterns', () {
      final binaryPatterns = [
        Uint8List.fromList([0, 0, 0, 0, 0]), // All zeros
        Uint8List.fromList([255, 255, 255, 255, 255]), // All ones
        Uint8List.fromList([0, 255, 0, 255, 0, 255]), // Alternating
        Uint8List.fromList(List.generate(256, (i) => i)), // Sequential
        Uint8List.fromList(List.generate(256, (i) => 255 - i)), // Reverse sequential
      ];

      for (final pattern in binaryPatterns) {
        final compressed = CompressionUtils.compress(pattern);
        final decompressed = CompressionUtils.decompress(compressed);
        
        expect(_bytesEqual(decompressed, pattern), true,
            reason: 'Binary pattern should be preserved after round-trip');
      }
    });

    test('compression round-trip works for large data', () {
      final random = Random(999);
      
      // Test various large sizes
      final sizes = [1024, 10240, 102400, 1048576]; // 1KB, 10KB, 100KB, 1MB
      
      for (final size in sizes) {
        final largeData = _generateRandomBytesOfSize(random, size);
        
        final compressed = CompressionUtils.compress(largeData);
        final decompressed = CompressionUtils.decompress(compressed);
        
        expect(decompressed.length, largeData.length,
            reason: 'Large data ($size bytes) should preserve length after round-trip');
        expect(_bytesEqual(decompressed, largeData), true,
            reason: 'Large data ($size bytes) should be identical after round-trip');
      }
    });

    test('multiple compression round-trips preserve data', () {
      final random = Random(111);
      
      for (int i = 0; i < 20; i++) {
        var data = _generateRandomBytes(random, i);
        final originalData = Uint8List.fromList(data);
        
        // Perform multiple compression/decompression cycles
        for (int cycle = 0; cycle < 5; cycle++) {
          final compressed = CompressionUtils.compress(data);
          data = CompressionUtils.decompress(compressed);
        }
        
        expect(_bytesEqual(data, originalData), true,
            reason: 'Data should remain identical after multiple round-trips');
      }
    });

    test('compression is deterministic', () {
      final random = Random(222);
      
      for (int i = 0; i < 50; i++) {
        final data = _generateRandomBytes(random, i);
        
        // Compress the same data multiple times
        final compressed1 = CompressionUtils.compress(data);
        final compressed2 = CompressionUtils.compress(data);
        final compressed3 = CompressionUtils.compress(data);
        
        // All compressed results should be identical
        expect(_bytesEqual(compressed1, compressed2), true,
            reason: 'Compression should be deterministic');
        expect(_bytesEqual(compressed2, compressed3), true,
            reason: 'Compression should be deterministic');
      }
    });
  });
}

/// Generates random bytes with varying size based on seed
Uint8List _generateRandomBytes(Random random, int seed) {
  // Generate size between 1 and 10000 bytes
  final size = (seed % 100) + 1 + random.nextInt(9900);
  return _generateRandomBytesOfSize(random, size);
}

/// Generates random bytes of specific size
Uint8List _generateRandomBytesOfSize(Random random, int size) {
  final bytes = Uint8List(size);
  for (int i = 0; i < size; i++) {
    bytes[i] = random.nextInt(256);
  }
  return bytes;
}

/// Generates highly compressible data (repeated patterns)
Uint8List _generateCompressibleData(Random random, int seed) {
  final size = 1000 + (seed * 100);
  final pattern = Uint8List.fromList([
    random.nextInt(256),
    random.nextInt(256),
    random.nextInt(256),
  ]);
  
  final bytes = Uint8List(size);
  for (int i = 0; i < size; i++) {
    bytes[i] = pattern[i % pattern.length];
  }
  return bytes;
}

/// Compares two byte arrays for equality
bool _bytesEqual(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
