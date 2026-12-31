/// Computed snapshot of a learner's offline ORNIVA progress statistics.
class LearningStats {
  const LearningStats({
    required this.totalCrafts,
    required this.completedCrafts,
    required this.totalQuizModes,
    required this.completedQuizModes,
    required this.totalQuizAttempts,
    required this.totalBestScore,
    required this.totalPossibleBestScore,
    required this.totalAccuracyPercent,
    required this.savedJewelleryCount,
    required this.savedDesignsCount,
    required this.recentlyViewedCount,
  });

  final int totalCrafts;
  final int completedCrafts;
  final int totalQuizModes;
  final int completedQuizModes;
  final int totalQuizAttempts;
  final int totalBestScore;
  final int totalPossibleBestScore;
  final int totalAccuracyPercent;
  final int savedJewelleryCount;
  final int savedDesignsCount;
  final int recentlyViewedCount;

  int get totalMilestones => totalCrafts + totalQuizModes;
  int get completedMilestones => completedCrafts + completedQuizModes;

  double get overallProgress =>
      totalMilestones == 0 ? 0.0 : (completedMilestones / totalMilestones).clamp(0.0, 1.0);

  int get overallPercent => (overallProgress * 100).round();

  String get rankTitle {
    if (overallPercent >= 85) return 'Master Artisan';
    if (overallPercent >= 50) return 'Heritage Scholar';
    if (overallPercent >= 20) return 'Craft Explorer';
    return 'Rising Apprentice';
  }
}
