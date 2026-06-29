enum LessonPhase { explanation, drill, check, complete }

class LessonRunnerState {
  final LessonPhase phase;
  final int drillIndex;

  const LessonRunnerState({
    required this.phase,
    this.drillIndex = 0,
  });

  factory LessonRunnerState.initial() =>
      const LessonRunnerState(phase: LessonPhase.explanation);

  LessonRunnerState startDrills() =>
      const LessonRunnerState(phase: LessonPhase.drill, drillIndex: 0);

  LessonRunnerState advanceDrill(int totalDrills) {
    if (drillIndex + 1 >= totalDrills) {
      return const LessonRunnerState(phase: LessonPhase.check);
    }
    return LessonRunnerState(phase: LessonPhase.drill, drillIndex: drillIndex + 1);
  }

  LessonRunnerState advanceCheck() =>
      const LessonRunnerState(phase: LessonPhase.complete);
}
