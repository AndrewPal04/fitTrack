import 'package:flutter/foundation.dart';

import '../constants/exercise_data.dart';
import '../models/exercise_model.dart';

class ExerciseProvider extends ChangeNotifier {
  final List<ExerciseModel> _exercises = kExercises;
  final bool _loading = false;
  final String? _error = null;

  List<ExerciseModel> get exercises => _exercises;
  bool get loading => _loading;
  String? get error => _error;
}
