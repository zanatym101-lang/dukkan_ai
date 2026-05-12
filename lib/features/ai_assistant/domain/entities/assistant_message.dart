import 'assistant_intent.dart';

final class AssistantMessage {
  const AssistantMessage({
    required this.role,
    required this.content,
    required this.createdAt,
    this.intent,
  });

  final String role;
  final String content;
  final DateTime createdAt;
  final AssistantIntent? intent;
}
