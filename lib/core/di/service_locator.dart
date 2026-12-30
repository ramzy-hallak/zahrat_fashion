import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../features/auth/data/repos/auth_repo_impl.dart';
import '../../features/auth/domain/repos/user_repo.dart';
import '../../features/auth/presentation/manager/auth_cubit.dart';
import '../../features/chat/data/repos/chat_repo_impl.dart';
import '../../features/chat/domain/repos/chat_repo.dart';
import '../../features/chat/presentation/manager/chat_cubit.dart';
import '../../features/chat/presentation/manager/notifications_cubit.dart';
import '../../features/products/data/repos/products_repo_impl.dart';
import '../../features/products/domain/repos/products_repo.dart';
import '../../features/products/presentation/manager/favorites_cubit.dart';
import '../../features/products/presentation/manager/products_cubit.dart';
import '../../features/profile/data/repos/profile_repo_impl.dart';
import '../../features/profile/domain/repos/profile_repo.dart';
import '../../features/profile/presentation/manager/profile_cubit.dart';
import '../notifications/notification_service.dart';

final getIt = GetIt.instance;

void setupServiceLocator() {
  getIt.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  getIt.registerLazySingleton<SupabaseClient>(() => Supabase.instance.client);

  getIt.registerLazySingleton<AuthRepo>(
    () => AuthRepoImpl(getIt<FirebaseAuth>()),
  );
  getIt.registerLazySingleton<ProductsRepo>(
    () => ProductsRepoImpl(getIt<SupabaseClient>()),
  );
  getIt.registerLazySingleton<ProfileRepo>(
    () => ProfileRepoImpl(getIt<SupabaseClient>()),
  );
  getIt.registerLazySingleton<ChatRepo>(
    () => ChatRepoImpl(getIt<SupabaseClient>()),
  );

  getIt.registerFactory<AuthCubit>(
    () => AuthCubit(
      getIt<AuthRepo>(),
      getIt<ProfileRepo>(),
      getIt<NotificationService>(),
    ),
  );
  getIt.registerFactory<ProductsCubit>(
    () => ProductsCubit(getIt<ProductsRepo>()),
  );
  getIt.registerFactory<ProfileCubit>(
    () => ProfileCubit(getIt<ProfileRepo>()),
  );
  getIt.registerFactory<ChatCubit>(() => ChatCubit(getIt<ChatRepo>()));
  getIt.registerFactory<NotificationsCubit>(
    () => NotificationsCubit(getIt<ChatRepo>()),
  );
  getIt.registerFactory<FavoritesCubit>(
    () => FavoritesCubit(getIt<ProductsRepo>()),
  );
  getIt.registerLazySingleton<NotificationService>(
    () => NotificationService(getIt<SupabaseClient>()),
  );
}
