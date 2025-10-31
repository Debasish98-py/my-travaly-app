import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../../core/error/exceptions.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository repository;

  AuthCubit({required this.repository}) : super(const AuthState.initial());

  Future<void> signInWithGoogle() async {
    emit(const AuthState.loading());
    try {
      final user = await repository.signInWithGoogle();
      emit(AuthState.authenticated(user));
    } catch (e) {
      final message = e is ServerException ? e.message : 'Sign-in failed. Please try again.';
      emit(AuthState.error(message));
    }
  }

  Future<void> signOut() async {
    emit(const AuthState.loading());
    try {
      await repository.signOut();
      emit(const AuthState.unauthenticated());
    } catch (e) {
      final message = e is ServerException ? e.message : 'Sign-out failed. Please try again.';
      emit(AuthState.error(message));
    }
  }
}
