import '../models/user_model.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource();

  Future<UserModel> signInWithGoogle() async {
    // Frontend-only mock
    await Future.delayed(const Duration(milliseconds: 400));
    return const UserModel(
      id: 'demo_user_id',
      name: 'Demo User',
      email: 'demo.user@example.com',
      photoUrl: null,
    );
  }

  Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 200));
  }
}
