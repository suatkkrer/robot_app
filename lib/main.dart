import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robot_app/presentation/pages/stats_page.dart';

import 'cubit/auth_cubit/auth_cubit.dart';
import 'cubit/usage_cubit/robot_time_cubit.dart';
import 'data/robot_time_repository.dart';
import 'di/dependency_injection.dart';
import 'presentation/pages/login_page.dart';

void main() {
  setupDI();
  runApp(const RobotUsageApp());
}

class RobotUsageApp extends StatelessWidget {
  const RobotUsageApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit()),
        BlocProvider(create: (_) => getIt<RobotTimeCubit>()),
      ],
      child: MaterialApp(
        title: 'Robot Usage',
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
        initialRoute: '/',
        routes: {
          '/': (_) => const LoginPage(),
          '/stats': (_) => const StatsPage(),
        },
      ),
    );
  }
}
