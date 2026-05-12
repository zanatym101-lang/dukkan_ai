import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/supabase/supabase_service.dart';
import '../../stores/providers/store_context_providers.dart';
import '../data/assistant_repository.dart';
import '../domain/entities/assistant_message.dart';
import '../domain/services/intent_classifier.dart';

final intentClassifierProvider = Provider<IntentClassifier>((ref) {
  return const IntentClassifier();
});

final assistantRepositoryProvider = Provider<AssistantRepository>((ref) {
  return AssistantRepository(ref.watch(supabaseServiceProvider));
});

final assistantMessagesProvider =
    NotifierProvider<AssistantMessagesController, List<AssistantMessage>>(
      AssistantMessagesController.new,
    );

final class AssistantMessagesController
    extends Notifier<List<AssistantMessage>> {
  @override
  List<AssistantMessage> build() => const [];

  Future<void> ask(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return;
    }
    final store = ref
        .read(currentStoreProvider)
        .when(
          data: (store) => store,
          error: (error, stackTrace) => null,
          loading: () => null,
        );
    if (store == null) {
      return;
    }
    final intent = ref.read(intentClassifierProvider).classify(trimmed);
    state = [
      ...state,
      AssistantMessage(
        role: 'user',
        content: trimmed,
        intent: intent,
        createdAt: DateTime.now(),
      ),
    ];
    final result = await ref
        .read(assistantRepositoryProvider)
        .answer(storeId: store.id, query: trimmed, intent: intent);
    result.when(
      success: (answer) {
        state = [
          ...state,
          AssistantMessage(
            role: 'assistant',
            content: answer,
            intent: intent,
            createdAt: DateTime.now(),
          ),
        ];
      },
      failure: (failure) {
        state = [
          ...state,
          AssistantMessage(
            role: 'assistant',
            content: failure.message,
            intent: intent,
            createdAt: DateTime.now(),
          ),
        ];
      },
    );
  }
}
