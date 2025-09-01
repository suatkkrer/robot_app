part of 'auth_cubit.dart';

class AuthState extends Equatable {
  final bool isAuthed;
  final String? error;


  const AuthState._({required this.isAuthed, this.error});
  const AuthState.unauthenticated() : this._(isAuthed: false);
  const AuthState.authenticated() : this._(isAuthed: true);
  const AuthState.error(String msg) : this._(isAuthed: false, error: msg);


  @override
  List<Object?> get props => [isAuthed, error];
}