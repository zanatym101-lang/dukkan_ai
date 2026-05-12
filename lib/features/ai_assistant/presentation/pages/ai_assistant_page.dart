import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../design_system/foundations/app_spacing.dart';
import '../../../../design_system/widgets/app_button.dart';
import '../../../../design_system/widgets/app_card.dart';
import '../../providers/ai_assistant_providers.dart';

class AiAssistantPage extends ConsumerStatefulWidget {
  const AiAssistantPage({super.key});

  @override
  ConsumerState<AiAssistantPage> createState() => _AiAssistantPageState();
}

class _AiAssistantPageState extends ConsumerState<AiAssistantPage> {
  final _queryController = TextEditingController();

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(assistantMessagesProvider);
    return Column(
      children: [
        Expanded(
          child: AppCard(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                if (messages.isEmpty)
                  const Text(
                    'اسأل عن المبيعات، الربح، المخزون، الخزينة أو الديون.',
                  ),
                for (final message in messages)
                  Align(
                    alignment: message.role == 'user'
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.xs,
                      ),
                      child: Text(message.content),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _queryController,
                decoration: const InputDecoration(labelText: 'اسأل المساعد'),
                onSubmitted: (_) => _ask(),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            AppButton(label: 'إرسال', onPressed: _ask),
          ],
        ),
      ],
    );
  }

  Future<void> _ask() async {
    final query = _queryController.text;
    _queryController.clear();
    await ref.read(assistantMessagesProvider.notifier).ask(query);
  }
}
