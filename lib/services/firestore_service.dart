import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/exercise_model.dart';
import '../models/user_model.dart';
import '../models/workout_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');

  CollectionReference<Map<String, dynamic>> get _workouts =>
      _db.collection('workouts');

  CollectionReference<Map<String, dynamic>> get _exercises =>
      _db.collection('exercises');

  Stream<List<ExerciseModel>> streamExercises() {
    return _exercises.snapshots().map(
          (snap) => snap.docs
              .map((d) => ExerciseModel.fromMap({...d.data(), 'id': d.id}))
              .toList(),
        );
  }

  Future<void> createUserProfile(UserModel user) =>
      _users.doc(user.uid).set(user.toMap());

  Future<UserModel?> getUserProfile(String uid) async {
    final doc = await _users.doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromMap(doc.data()!);
  }

  Future<void> updateUserProfile(String uid, Map<String, dynamic> data) =>
      _users.doc(uid).update(data);

  Future<void> logWorkout(WorkoutModel workout) =>
      _workouts.doc(workout.id).set(workout.toMap());

  Future<List<WorkoutModel>> getWorkoutHistory(String uid) async {
    final snap = await _workouts
        .where('userId', isEqualTo: uid)
        .orderBy('date', descending: true)
        .get();
    return snap.docs.map((d) => WorkoutModel.fromMap(d.data())).toList();
  }

  Future<List<WorkoutModel>> getWorkoutsByDateRange(
    String uid,
    DateTime start,
    DateTime end,
  ) async {
    final snap = await _workouts
        .where('userId', isEqualTo: uid)
        .where('date', isGreaterThanOrEqualTo: start.millisecondsSinceEpoch)
        .where('date', isLessThanOrEqualTo: end.millisecondsSinceEpoch)
        .orderBy('date', descending: true)
        .get();
    return snap.docs.map((d) => WorkoutModel.fromMap(d.data())).toList();
  }

  Future<void> updateStreak(String uid) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final doc = await _users.doc(uid).get();
    if (!doc.exists) return;

    final user = UserModel.fromMap(doc.data()!);
    final last = user.lastWorkoutDate;

    int newStreak;
    if (last == null) {
      newStreak = 1;
    } else {
      final lastDay = DateTime(last.year, last.month, last.day);
      final diff = today.difference(lastDay).inDays;
      if (diff == 0) {
        return; // already counted today
      } else if (diff == 1) {
        newStreak = user.streakCount + 1;
      } else {
        newStreak = 1;
      }
    }

    await _users.doc(uid).update({
      'streakCount': newStreak,
      'lastWorkoutDate': today.millisecondsSinceEpoch,
    });
  }
}
