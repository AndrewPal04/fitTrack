import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/exercise_model.dart';
import '../services/firestore_service.dart';

class ExerciseProvider extends ChangeNotifier {
  final FirestoreService _service;

  List<ExerciseModel> _exercises = [];
  StreamSubscription<List<ExerciseModel>>? _sub;
  bool _loading = true;
  String? _error;

  ExerciseProvider(this._service) {
    _sub = _service.streamExercises().listen(
      (list) {
        _exercises = list;
        _loading = false;
        _error = null;
        notifyListeners();
      },
      onError: (e) {
        _error = e.toString();
        _loading = false;
        notifyListeners();
      },
    );
  }

  List<ExerciseModel> get exercises => _exercises;
  bool get loading => _loading;
  String? get error => _error;

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
