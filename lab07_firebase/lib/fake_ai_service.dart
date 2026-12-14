import 'ai_service.dart';

class FakeAiService implements AiService {
  FakeAiService({
    this.response = 'This is a sample AI response.',
    this.shouldFail = false,
    this.delay = Duration.zero,
  });

  final String response;
  final bool shouldFail;
  final Duration delay;

  @override
  Future<String> ask(String prompt) async {
    if (delay > Duration.zero) {
      await Future.delayed(delay);
    }

    if (shouldFail) {
      throw AiException('Simulated AI service error.');
    }

    return response;
  }
}
