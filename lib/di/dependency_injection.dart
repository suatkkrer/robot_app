import 'package:get_it/get_it.dart';

import '../cubit/usage_cubit/robot_time_cubit.dart';
import '../data/robot_time_repository.dart';

final getIt = GetIt.instance;

void setupDI() {
  getIt.registerLazySingleton(() => RobotTimeRepository(assetPath: 'assets/sample_data.json'));
  getIt.registerFactory(() => RobotTimeCubit(getIt<RobotTimeRepository>()));
}