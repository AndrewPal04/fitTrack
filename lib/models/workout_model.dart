import 'exercise_log_model.dart';

class WorkoutModel {
  final String id;
  final String userId;
  final DateTime date;
  final int durationMinutes;
  final double caloriesBurned;
  final List<ExerciseLog> exercises;

  WorkoutModel({
    required this.id,
    required this.userId,
    required this.date,
    required this.durationMinutes,
    required this.caloriesBurned,
    required this.exercises,
  });

  factory WorkoutModel.fromMap(Map<String, dynamic> map) {
    return WorkoutModel(
      id: map['id'] as String,
      userId: map['userId'] as String,
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
      durationMinutes: map['durationMinutes'] as int,
      caloriesBurned: (map['caloriesBurned'] as num).toDouble(),
      exercises: (map['exercises'] as List)
          .map((e) => ExerciseLog.fromMap(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'date': date.millisecondsSinceEpoch,
      'durationMinutes': durationMinutes,
      'caloriesBurned': caloriesBurned,
      'exercises': exercises.map((e) => e.toMap()).toList(),
    };
  }

  WorkoutModel copyWith({
    String? id,
    String? userId,
    DateTime? date,
    int? durationMinutes,
    double? caloriesBurned,
    List<ExerciseLog>? exercises,
  }) {
    return WorkoutModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      caloriesBurned: caloriesBurned ?? this.caloriesBurned,
      exercises: exercises ?? this.exercises,
    );
  }
}
