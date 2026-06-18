class ExerciseLog {
  final String exerciseId;
  final String name;
  final int sets;
  final int reps;
  final List<String> muscleGroups;

  ExerciseLog({
    required this.exerciseId,
    required this.name,
    required this.sets,
    required this.reps,
    required this.muscleGroups,
  });

  factory ExerciseLog.fromMap(Map<String, dynamic> map) {
    return ExerciseLog(
      exerciseId: map['exerciseId'] as String,
      name: map['name'] as String,
      sets: map['sets'] as int,
      reps: map['reps'] as int,
      muscleGroups: List<String>.from(map['muscleGroups'] as List),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'exerciseId': exerciseId,
      'name': name,
      'sets': sets,
      'reps': reps,
      'muscleGroups': muscleGroups,
    };
  }

  ExerciseLog copyWith({
    String? exerciseId,
    String? name,
    int? sets,
    int? reps,
    List<String>? muscleGroups,
  }) {
    return ExerciseLog(
      exerciseId: exerciseId ?? this.exerciseId,
      name: name ?? this.name,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      muscleGroups: muscleGroups ?? this.muscleGroups,
    );
  }
}
