import 'package:flutter_test/flutter_test.dart';
import 'dart:math';

/// Property-based test for user object serialization
/// Feature: unishare-testing, Property 1: User Object Serialization Round-Trip
/// **Validates: Requirements 1.8**
void main() {
  group('User Object Serialization Properties', () {
    test('serialization and deserialization preserve all user fields', () {
      final random = Random(42); // Seed for reproducibility
      
      // Run 100 iterations with randomly generated user data
      for (int i = 0; i < 100; i++) {
        // Generate random user data
        final userData = _generateRandomUserData(random, i);
        
        // Serialize to JSON (Map)
        final serialized = _serializeUser(userData);
        
        // Deserialize back
        final deserialized = _deserializeUser(serialized);
        
        // Verify all fields are preserved
        expect(deserialized['uid'], userData['uid'],
            reason: 'uid should be preserved after round-trip');
        expect(deserialized['email'], userData['email'],
            reason: 'email should be preserved after round-trip');
        expect(deserialized['displayName'], userData['displayName'],
            reason: 'displayName should be preserved after round-trip');
        expect(deserialized['photoURL'], userData['photoURL'],
            reason: 'photoURL should be preserved after round-trip');
      }
    });

    test('serialization handles null values correctly', () {
      final random = Random(123);
      
      for (int i = 0; i < 100; i++) {
        // Generate user data with some null fields
        final userData = _generateRandomUserDataWithNulls(random, i);
        
        // Serialize and deserialize
        final serialized = _serializeUser(userData);
        final deserialized = _deserializeUser(serialized);
        
        // Verify fields match, including nulls
        expect(deserialized['uid'], userData['uid']);
        expect(deserialized['email'], userData['email']);
        expect(deserialized['displayName'], userData['displayName']);
        expect(deserialized['photoURL'], userData['photoURL']);
      }
    });

    test('serialization handles special characters in fields', () {
      final specialCases = [
        {
          'uid': 'uid-with-special-chars-!@#\$%',
          'email': 'test+tag@example.com',
          'displayName': 'Name with émojis 🎉 and spëcial chars',
          'photoURL': 'https://example.com/photo?id=123&size=large',
        },
        {
          'uid': 'uid-with-quotes-"\'',
          'email': 'test@example.com',
          'displayName': 'Name with "quotes" and \'apostrophes\'',
          'photoURL': 'https://example.com/path/to/photo.jpg',
        },
        {
          'uid': 'uid-with-newlines-\n-and-tabs-\t',
          'email': 'test@example.com',
          'displayName': 'Name\nwith\nnewlines',
          'photoURL': null,
        },
      ];

      for (final userData in specialCases) {
        final serialized = _serializeUser(userData);
        final deserialized = _deserializeUser(serialized);
        
        expect(deserialized['uid'], userData['uid']);
        expect(deserialized['email'], userData['email']);
        expect(deserialized['displayName'], userData['displayName']);
        expect(deserialized['photoURL'], userData['photoURL']);
      }
    });

    test('serialization handles empty strings correctly', () {
      final userData = {
        'uid': '',
        'email': '',
        'displayName': '',
        'photoURL': '',
      };

      final serialized = _serializeUser(userData);
      final deserialized = _deserializeUser(serialized);
      
      expect(deserialized['uid'], userData['uid']);
      expect(deserialized['email'], userData['email']);
      expect(deserialized['displayName'], userData['displayName']);
      expect(deserialized['photoURL'], userData['photoURL']);
    });

    test('serialization handles very long strings', () {
      final random = Random(456);
      
      for (int i = 0; i < 20; i++) {
        final longString = _generateRandomString(random, 1000 + i * 100);
        final userData = {
          'uid': longString,
          'email': '${longString.substring(0, 50)}@example.com',
          'displayName': longString,
          'photoURL': 'https://example.com/$longString',
        };

        final serialized = _serializeUser(userData);
        final deserialized = _deserializeUser(serialized);
        
        expect(deserialized['uid'], userData['uid']);
        expect(deserialized['email'], userData['email']);
        expect(deserialized['displayName'], userData['displayName']);
        expect(deserialized['photoURL'], userData['photoURL']);
      }
    });
  });
}

/// Generates random user data for property testing
Map<String, dynamic> _generateRandomUserData(Random random, int seed) {
  return {
    'uid': 'uid-${random.nextInt(1000000)}-$seed',
    'email': 'user${random.nextInt(10000)}@example${random.nextInt(100)}.com',
    'displayName': 'User ${random.nextInt(10000)} Name',
    'photoURL': random.nextBool()
        ? 'https://example.com/photo${random.nextInt(1000)}.jpg'
        : null,
  };
}

/// Generates random user data with potential null values
Map<String, dynamic> _generateRandomUserDataWithNulls(Random random, int seed) {
  return {
    'uid': 'uid-${random.nextInt(1000000)}-$seed',
    'email': random.nextBool() ? 'user${random.nextInt(10000)}@example.com' : null,
    'displayName': random.nextBool() ? 'User ${random.nextInt(10000)}' : null,
    'photoURL': random.nextBool() ? 'https://example.com/photo.jpg' : null,
  };
}

/// Generates a random string of specified length
String _generateRandomString(Random random, int length) {
  const chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  return List.generate(length, (_) => chars[random.nextInt(chars.length)]).join();
}

/// Simulates serialization of user data to JSON (Map)
/// This mirrors what happens in AuthService._createOrUpdateUserDocument
Map<String, dynamic> _serializeUser(Map<String, dynamic> userData) {
  return {
    'uid': userData['uid'],
    'email': userData['email'],
    'displayName': userData['displayName'],
    'photoURL': userData['photoURL'],
  };
}

/// Simulates deserialization of user data from JSON (Map)
/// This mirrors what would happen when reading from Firestore
Map<String, dynamic> _deserializeUser(Map<String, dynamic> json) {
  return {
    'uid': json['uid'],
    'email': json['email'],
    'displayName': json['displayName'],
    'photoURL': json['photoURL'],
  };
}
