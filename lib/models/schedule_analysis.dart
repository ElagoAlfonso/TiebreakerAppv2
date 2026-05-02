class ScheduleAnalysis {
  final String conflicts;
  final String rankedTask;
  final String recommendedSchedule;
  final String explanation;
  final String prosAndCons;
  final String comparisonTable;
  final String swotAnalysis;

  ScheduleAnalysis({
    required this.conflicts,
    required this.rankedTask,
    required this.recommendedSchedule,
    required this.explanation,
    required this.prosAndCons,
    required this.comparisonTable,
    required this.swotAnalysis,
  });
}
