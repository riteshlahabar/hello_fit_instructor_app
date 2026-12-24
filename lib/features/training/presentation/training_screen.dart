import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_result.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/hf_list_pieces.dart';
import '../../../core/widgets/hf_primary_button.dart';
import '../../shell/presentation/widgets/trainer_page.dart';
import '../data/training_providers.dart';
import '../domain/training_models.dart';
import 'widgets/training_question_card.dart';

/// The training questions (client, 24-12-2026): every one answered Yes or No,
/// marked by the server, tried again as often as needed.
class TrainingScreen extends ConsumerStatefulWidget {
  const TrainingScreen({super.key});

  @override
  ConsumerState<TrainingScreen> createState() => _TrainingScreenState();
}

class _TrainingScreenState extends ConsumerState<TrainingScreen> {
  final Map<String, bool> _answers = {};
  final Map<String, String> _errors = {};
  final Map<String, GlobalKey> _keys = {};
  bool _busy = false;
  String _status = '';

  void _answer(String id, bool value) => setState(() {
    _answers[id] = value;
    _errors.remove(id);
    _status = '';
  });

  Future<void> _submit(List<TrainingQuestion> questions) async {
    final missing = [
      for (final q in questions)
        if (!_answers.containsKey(q.id)) q.id,
    ];
    if (missing.isNotEmpty) {
      return _mark(missing, 'Choose Yes or No', 'Answer every question.');
    }

    setState(() {
      _busy = true;
      _status = '';
    });
    final result = await ref.read(trainingControllerProvider.notifier).submit({
      for (final q in questions) q.id: _answers[q.id]!,
    });
    if (!mounted) return;
    setState(() => _busy = false);

    switch (result) {
      case ApiSuccess(:final data, :final message) when !data.passed:
        _mark(
          [
            for (final q in questions)
              if (data.wrongIds.contains(q.id)) q.id,
          ],
          'Wrong answer. Please try again.',
          message ?? '',
        );
      case ApiFailure(:final message):
        setState(() => _status = message);
      default:
        // Passed: the controller's state is completed and the build shows it.
        break;
    }
  }

  /// Puts [error] under each of [ids] and brings the first into view.
  void _mark(List<String> ids, String error, String status) {
    setState(() {
      _errors
        ..clear()
        ..addAll({for (final id in ids) id: error});
      _status = status;
    });
    final first = _keys[ids.firstOrNull]?.currentContext;
    if (first != null) {
      Scrollable.ensureVisible(
        first,
        alignment: .1,
        duration: const Duration(milliseconds: 250),
      );
    }
  }

  void _done() => context.canPop() ? context.pop() : context.go('/');

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(trainingControllerProvider);

    return TrainerPage(
      heading: 'Training',
      onRefresh: ref.read(trainingControllerProvider.notifier).refresh,
      children: switch (state.value) {
        final training? when training.required => _form(training.questions),
        final training? => _closed(training.completedAt),
        null => [
          HFEmptyPanel(
            message: state.hasError
                ? '${state.error}'.replaceFirst('Exception: ', '')
                : 'Loading your training…',
          ),
        ],
      },
    );
  }

  List<Widget> _closed(String? completedAt) => [
    HFEmptyPanel(
      message: completedAt == null
          ? 'There are no training questions to answer.'
          : 'Training completed on $completedAt. '
                'You can now add your availability.',
    ),
    const SizedBox(height: 14),
    HFPrimaryButton(label: 'ADD AVAILABILITY', onPressed: _done),
  ];

  /// One `Column`, not list rows: a card scrolled out of a lazy list has no
  /// context to scroll back to.
  List<Widget> _form(List<TrainingQuestion> questions) => [
    Column(
      children: [
        for (final (index, q) in questions.indexed)
          TrainingQuestionCard(
            key: _keys.putIfAbsent(q.id, GlobalKey.new),
            number: index + 1,
            question: q.question,
            answer: _answers[q.id],
            error: _errors[q.id],
            onAnswer: _busy ? null : (value) => _answer(q.id, value),
          ),
        const SizedBox(height: 5),
        HFPrimaryButton(
          label: 'SUBMIT ANSWERS',
          busy: _busy,
          trailingArrow: false,
          onPressed: () => _submit(questions),
        ),
        if (_status.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              _status,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, color: HFColors.primary),
            ),
          ),
      ],
    ),
  ];
}
