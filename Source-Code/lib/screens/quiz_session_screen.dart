import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../models/quiz_question.dart';
import '../providers/orniva_provider.dart';
import '../widgets/orniva_info_card.dart';
import '../widgets/orniva_page_container.dart';

/// Interactive quiz session with immediate feedback, correct answers,
/// explanations, final score summary, and local result persistence.
class QuizSessionScreen extends StatefulWidget {
  const QuizSessionScreen({
    super.key,
    required this.mode,
    required this.questions,
  });

  final QuizMode mode;
  final List<QuizQuestion> questions;

  @override
  State<QuizSessionScreen> createState() => _QuizSessionScreenState();
}

class _QuizSessionScreenState extends State<QuizSessionScreen> {
  int _currentIndex = 0;
  int? _selectedOption;
  int _score = 0;
  bool _finished = false;

  void _selectOption(int index) {
    if (_selectedOption != null) return;
    final question = widget.questions[_currentIndex];
    setState(() {
      _selectedOption = index;
      if (index == question.correctIndex) {
        _score++;
      }
    });
  }

  Future<void> _next() async {
    if (_currentIndex < widget.questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedOption = null;
      });
    } else {
      setState(() => _finished = true);
      await OrnivaScope.of(context).recordQuizScore(
        widget.mode.id,
        _score,
        total: widget.questions.length,
      );
    }
  }

  void _restart() {
    setState(() {
      _currentIndex = 0;
      _selectedOption = null;
      _score = 0;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (widget.questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.mode.title)),
        body: const Center(child: Text('No questions available for this activity.')),
      );
    }

    if (_finished) {
      final total = widget.questions.length;
      final percent = ((_score / total) * 100).round();
      final badge = percent >= 80
          ? 'Master Artisan'
          : percent >= 50
              ? 'Heritage Scholar'
              : 'Rising Apprentice';

      return Scaffold(
        appBar: AppBar(title: Text('${widget.mode.title} Results')),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: OrnivaPageContainer(
              maxWidth: 460,
              child: OrnivaInfoCard(
                padding: const EdgeInsets.all(AppSpacing.xxl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 82,
                      height: 82,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors.secondaryContainer,
                        border: Border.all(color: colors.secondary, width: 2),
                      ),
                      child: Icon(
                        Icons.workspace_premium_rounded,
                        size: 40,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(badge, style: textTheme.labelLarge?.copyWith(color: colors.secondary)),
                    const SizedBox(height: 4),
                    Text('Final Score: $_score / $total', style: textTheme.headlineMedium),
                    const SizedBox(height: 4),
                    Text('$percent% Accuracy • Saved locally', style: textTheme.bodyMedium),
                    const SizedBox(height: AppSpacing.xxl),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _restart,
                        icon: const Icon(Icons.replay_rounded, size: 18),
                        label: const Text('Try Again'),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Back to Activities'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final question = widget.questions[_currentIndex];
    final answered = _selectedOption != null;
    final isCorrect = _selectedOption == question.correctIndex;
    final progress = (_currentIndex + 1) / widget.questions.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.mode.title),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 4),
                decoration: BoxDecoration(
                  color: colors.secondaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Score: $_score',
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.onSecondaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(0, AppSpacing.lg, 0, AppSpacing.xxxl),
        child: OrnivaPageContainer(
          maxWidth: 620,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Question ${_currentIndex + 1} of ${widget.questions.length}',
                    style: textTheme.labelLarge?.copyWith(color: colors.secondary),
                  ),
                  const Spacer(),
                  Text('${(progress * 100).round()}%', style: textTheme.labelSmall),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 7,
                  color: colors.secondary,
                  backgroundColor: colors.outlineVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              if (question.imagePath != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                  child: AspectRatio(
                    aspectRatio: 16 / 10,
                    child: Image.asset(
                      question.imagePath!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: colors.primaryContainer,
                        child: Icon(Icons.diamond_outlined, size: 42, color: colors.primary),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],

              Text(question.question, style: textTheme.titleLarge),
              const SizedBox(height: AppSpacing.lg),

              for (var i = 0; i < question.options.length; i++) ...[
                _AnswerTile(
                  label: question.options[i],
                  index: i,
                  answered: answered,
                  isSelected: _selectedOption == i,
                  isCorrectOption: i == question.correctIndex,
                  onTap: () => _selectOption(i),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],

              if (answered) ...[
                const SizedBox(height: AppSpacing.md),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: isCorrect
                        ? const Color(0xFF1E7B4F).withValues(alpha: 0.12)
                        : colors.errorContainer,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    border: Border.all(
                      color: isCorrect ? const Color(0xFF1E7B4F) : colors.error,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
                            color: isCorrect ? const Color(0xFF1E7B4F) : colors.error,
                            size: 20,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              isCorrect
                                  ? 'Correct!'
                                  : 'Correct answer: ${question.options[question.correctIndex]}',
                              style: textTheme.titleSmall?.copyWith(
                                color: isCorrect ? const Color(0xFF1E7B4F) : colors.error,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(question.explanation, style: textTheme.bodyMedium),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _next,
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    label: Text(
                      _currentIndex < widget.questions.length - 1
                          ? 'Next Question'
                          : 'View Final Score',
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _AnswerTile extends StatelessWidget {
  const _AnswerTile({
    required this.label,
    required this.index,
    required this.answered,
    required this.isSelected,
    required this.isCorrectOption,
    required this.onTap,
  });

  final String label;
  final int index;
  final bool answered;
  final bool isSelected;
  final bool isCorrectOption;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final letter = String.fromCharCode(65 + index);

    Color borderColor = colors.outline;
    Color? fillColor = colors.surfaceContainerLow;
    IconData? trailingIcon;
    Color? trailingColor;

    if (answered) {
      if (isCorrectOption) {
        borderColor = const Color(0xFF1E7B4F);
        fillColor = const Color(0xFF1E7B4F).withValues(alpha: 0.12);
        trailingIcon = Icons.check_circle_rounded;
        trailingColor = const Color(0xFF1E7B4F);
      } else if (isSelected) {
        borderColor = colors.error;
        fillColor = colors.errorContainer.withValues(alpha: 0.6);
        trailingIcon = Icons.cancel_rounded;
        trailingColor = colors.error;
      }
    }

    return Card(
      color: fillColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        side: BorderSide(color: borderColor, width: answered && (isCorrectOption || isSelected) ? 1.8 : 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: answered ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: 14,
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: colors.secondaryContainer,
                child: Text(
                  letter,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.goldDeep,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
              ),
              if (trailingIcon != null)
                Icon(trailingIcon, color: trailingColor, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}
