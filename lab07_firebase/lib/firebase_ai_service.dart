import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';

import 'ai_service.dart';

class FirebaseAiService implements AiService {
  final GenerativeModel _model = FirebaseAI.googleAI().generativeModel(
    model: 'gemini-3.8-flash',
  );

  @override
  Future<String> ask(String prompt) async {
    try {
      final response = await _model
          .generateContent([Content.text(prompt)])
          .timeout(const Duration(seconds: 20));

      final responseText = response.text?.trim() ?? '';

      if (responseText.isEmpty) {
        throw AiException('No answer received from AI.');
      }

      return responseText;
    } on TimeoutException {
      throw AiException('The request timed out. Please try again.');
    } on QuotaExceeded {
      throw RateLimitException();
    } on FirebaseAIException catch (e) {
      throw AiException(e.message);
    } catch (e) {
  throw AiException('Debug error: $e');
}
  }
}
