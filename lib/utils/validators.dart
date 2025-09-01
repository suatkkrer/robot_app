import 'package:flutter/services.dart';

class Validators {
  static final RegExp _forbidden = RegExp(
    r'''[&^%$#@!~`*+=(){}\[\]\\|;"'<>?/]''',
  );

  static String? username(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Username is required';
    if (_forbidden.hasMatch(v)) {
      return 'Username contains unallowed characters';
    }
    return null;
  }

  static String? password(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Password is required';
    return null;
  }

  static final List<TextInputFormatter> usernameFormatters = [
    FilteringTextInputFormatter.deny(_forbidden),
  ];
}