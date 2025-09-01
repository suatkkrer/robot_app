import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'auth_state.dart';


class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(const AuthState.unauthenticated());

  static const _hardcodedUser = 'Lely';
  static const _hardcodedPassword = 'LelyControl2';


  void login({required String username, required String password}) async {
    if (username == _hardcodedUser && password == _hardcodedPassword) {
      emit(const AuthState.authenticated());
    } else {
      emit(const AuthState.error('Invalid username or password'));
      emit(const AuthState.unauthenticated());
    }
  }
}