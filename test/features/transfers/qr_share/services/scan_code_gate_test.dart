import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/qr_share/services/scan_code_gate.dart';

void main() {
  group('classifyScannedCode', () {
    test('matches the zap scheme regardless of case', () {
      expect(
          classifyScannedCode('Zap://connect?id=a'), ScannedCodeKind.connect);
      expect(
          classifyScannedCode('zap://CONNECT?id=a'), ScannedCodeKind.connect);
      expect(classifyScannedCode('Zap://person?uid=x'), ScannedCodeKind.person);
      expect(classifyScannedCode('ZAP://person/x'), ScannedCodeKind.person);
    });

    test('treats anything else as foreign', () {
      expect(
          classifyScannedCode('https://example.com'), ScannedCodeKind.foreign);
      expect(classifyScannedCode(''), ScannedCodeKind.foreign);
    });
  });

  group('ScanCodeGate', () {
    late DateTime now;
    late ScanCodeGate gate;

    setUp(() {
      now = DateTime(2026);
      gate = ScanCodeGate(clock: () => now);
    });

    test('allows everything until a code is rejected', () {
      expect(gate.allows('a'), isTrue);
      expect(gate.allows('a'), isTrue);
    });

    test('blocks all codes during the cooldown', () {
      gate.reject('a');
      now = now.add(const Duration(milliseconds: 1500));
      expect(gate.allows('a'), isFalse);
      expect(gate.allows('b'), isFalse);
    });

    test('after the cooldown only the rejected value stays ignored', () {
      gate.reject('a');
      now = now.add(const Duration(seconds: 3));
      expect(gate.allows('a'), isFalse);
      expect(gate.allows('b'), isTrue);
      now = now.add(const Duration(seconds: 6));
      expect(gate.allows('a'), isTrue);
    });
  });
}
