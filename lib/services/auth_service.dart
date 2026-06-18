import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import 'firestore_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirestoreService _firestoreService = FirestoreService();

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserModel> signUp(String email, String password, String name) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user!;
    final userModel = UserModel(
      uid: user.uid,
      name: name,
      email: email,
      goal: '',
      streakCount: 0,
    );
    await _firestoreService.createUserProfile(userModel);
    return userModel;
  }

  Future<User> signIn(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user!;
    final existing = await _firestoreService.getUserProfile(user.uid);
    if (existing == null) {
      await _firestoreService.createUserProfile(UserModel(
        uid: user.uid,
        name: user.displayName ?? email.split('@').first,
        email: email,
        goal: '',
        streakCount: 0,
      ));
    }
    return user;
  }

  Future<void> signOut() => _auth.signOut();

  User? getCurrentUser() => _auth.currentUser;
}
