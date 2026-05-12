import '../repositories/ai_assistant_repository.dart';

final class StartAiSession {
  const StartAiSession(this._repository);

  final AiAssistantRepository _repository;

  AiAssistantRepository get repository => _repository;

  // TODO: Add guarded AI session creation with tenant-scoped context retrieval.
}
