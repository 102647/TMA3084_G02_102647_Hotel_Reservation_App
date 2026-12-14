import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab07_firebase/ai_service.dart';
import 'package:lab07_firebase/fake_ai_service.dart';

void main() {
  group('FakeAiService Tests', () {
    test('returns a successful AI response', () async {
      final service = FakeAiService(
        response: 'Firestore stores data in collections.',
      );

      final result = await service.ask('What is Firestore?');

      expect(result, 'Firestore stores data in collections.');
    });

    test('throws AiException when service fails', () async {
      final service = FakeAiService(shouldFail: true);

      expect(
        () => service.ask('Test prompt'),
        throwsA(isA<AiException>()),
      );
    });

    test('simulates a delayed response', () async {
      final service = FakeAiService(
        response: 'Delayed response',
        delay: const Duration(milliseconds: 100),
      );

      final result = await service.ask('Test prompt');

      expect(result, 'Delayed response');
    });

    test('timeout is handled by the caller', () async {
      final service = FakeAiService(
        delay: const Duration(milliseconds: 200),
      );

      expect(
        () => service.ask('Test prompt').timeout(
          const Duration(milliseconds: 50),
        ),
        throwsA(isA<TimeoutException>()),
      );
    });
  });
}
