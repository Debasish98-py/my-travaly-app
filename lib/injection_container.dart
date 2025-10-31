import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/network/api_client.dart';
import 'core/utils/constants.dart';
import 'core/services/device_service.dart';

import 'features/auth/data/datasources/auth_remote_data_source.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';

import 'features/hotels/data/datasources/hotel_remote_data_source.dart';
import 'features/hotels/data/repositories/hotel_repository_impl.dart';
import 'features/hotels/domain/repositories/hotel_repository.dart';
import 'features/hotels/presentation/cubit/hotel_cubit.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Core
  sl.registerLazySingleton(() => ApiClient(baseUrl: kBaseUrl));

  // Shared Preferences
  final prefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => prefs);

  // Device service
  sl.registerLazySingleton<DeviceService>(() => DeviceService(
        sharedPreferences: sl<SharedPreferences>(),
        apiClient: sl<ApiClient>(),
      ));

  // Auth (frontend-only mock)
  sl.registerLazySingleton<AuthRemoteDataSource>(() => AuthRemoteDataSource());
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(remoteDataSource: sl()));
  sl.registerFactory(() => AuthCubit(repository: sl()));

  // Hotels
  sl.registerLazySingleton<HotelRemoteDataSource>(
    () => HotelRemoteDataSource(client: sl<ApiClient>(), deviceService: sl<DeviceService>()),
  );
  sl.registerLazySingleton<HotelRepository>(
    () => HotelRepositoryImpl(dataSource: sl()),
  );
  sl.registerFactory(() => HotelCubit(repository: sl()));
}
