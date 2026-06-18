class ExerciseModel {
  final String id;
  final String name;
  final List<String> muscleGroups;
  final String difficulty;
  final String instructions;
  final String tips;
  final String category;

  const ExerciseModel({
    required this.id,
    required this.name,
    required this.muscleGroups,
    required this.difficulty,
    required this.instructions,
    required this.tips,
    required this.category,
  });

  factory ExerciseModel.fromMap(Map<String, dynamic> map) {
    return ExerciseModel(
      id: map['id'] as String,
      name: map['name'] as String,
      muscleGroups: List<String>.from(map['muscleGroups'] as List),
      difficulty: map['difficulty'] as String,
      instructions: map['instructions'] as String,
      tips: map['tips'] as String,
      category: map['category'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'muscleGroups': muscleGroups,
      'difficulty': difficulty,
      'instructions': instructions,
      'tips': tips,
      'category': category,
    };
  }

  ExerciseModel copyWith({
    String? id,
    String? name,
    List<String>? muscleGroups,
    String? difficulty,
    String? instructions,
    String? tips,
    String? category,
  }) {
    return ExerciseModel(
      id: id ?? this.id,
      name: name ?? this.name,
      muscleGroups: muscleGroups ?? this.muscleGroups,
      difficulty: difficulty ?? this.difficulty,
      instructions: instructions ?? this.instructions,
      tips: tips ?? this.tips,
      category: category ?? this.category,
    );
  }
}
