import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/localization/locale_cubit.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import 'core/di/service_locator.dart';
import 'core/notifications/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'core/widgets/skeleton.dart';
import 'features/auth/presentation/manager/auth_cubit.dart';
import 'features/auth/presentation/viewes/login_view.dart';
import 'features/chat/presentation/manager/chat_cubit.dart';
import 'features/chat/presentation/viewes/chat_view.dart';
import 'features/products/presentation/manager/favorites_cubit.dart';
import 'features/products/presentation/manager/products_cubit.dart';
import 'features/profile/domain/entities/profile_entity.dart';
import 'features/profile/domain/repos/profile_repo.dart';
import 'features/profile/presentation/manager/profile_cubit.dart';
import 'home_view.dart';

final navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // حد لكاش الصور بالذاكرة حتى ما يثقل التطبيق
  PaintingBinding.instance.imageCache.maximumSize = 80;
  PaintingBinding.instance.imageCache.maximumSizeBytes = 60 << 20;

  // المفاتيح بتجي من config.json المحلي (مو مرفوع على GitHub):
  // flutter run --dart-define-from-file=config.json
  const supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://eqmscgevwqolgciwfhsh.supabase.co',
  );
  const supabaseKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  // تهيئة الخدمات بالتوازي بدل وحدة ورا التانية، إقلاع أسرع
  await Future.wait([
    Firebase.initializeApp(),
    GoogleSignIn.instance.initialize(),
    Supabase.initialize(url: supabaseUrl, publishableKey: supabaseKey),
  ]);

  setupServiceLocator();
  final notificationService = getIt<NotificationService>();
  await notificationService.initialize();
  notificationService.onNotificationTap = _openChatFromNotification;

  runApp(const ZahratFashionApp());

  // إذا انفتح التطبيق من كبسة إشعار وهو مسكر، منفتح المحادثة بعد ما يجهز
  final pending = notificationService.pendingSenderId;
  if (pending != null) {
    notificationService.pendingSenderId = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(
        const Duration(milliseconds: 600),
        () => _openChatFromNotification(pending),
      );
    });
  }
}

// بيفتح محادثة الباعث فوراً وقت المستخدم يكبس الإشعار
Future<void> _openChatFromNotification(String senderId) async {
  // وقت كبسة الإشعار والتطبيق مسكر، تسجيل الدخول بيكون لسا ما جهز،
  // منستنى شوي بدل ما نلغي فتح المحادثة
  BuildContext? context;
  AuthState? authState;
  for (var attempt = 0; attempt < 25; attempt++) {
    context = navigatorKey.currentContext;
    if (context != null) {
      authState = context.read<AuthCubit>().state;
      if (authState is AuthSuccess) break;
    }
    await Future.delayed(const Duration(milliseconds: 300));
  }
  if (context == null || authState is! AuthSuccess) return;
  final myId = authState.user.id;
  if (senderId == myId) return;

  final result = await getIt<ProfileRepo>().getProfiles();
  ProfileEntity? sender;
  result.fold((_) {}, (profiles) {
    for (final profile in profiles) {
      if (profile.id == senderId) sender = profile;
    }
  });
  sender ??= ProfileEntity(id: senderId, email: '', displayName: '');

  final navigator = navigatorKey.currentState;
  if (navigator == null) return;
  navigator.push(
    MaterialPageRoute(
      builder: (_) => BlocProvider(
        create: (_) => getIt<ChatCubit>()..listenToMessages(myId, senderId),
        child: ChatView(otherUser: sender!, myId: myId),
      ),
    ),
  );
}

class ZahratFashionApp extends StatelessWidget {
  const ZahratFashionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => getIt<AuthCubit>()..checkAuthStatus(),
        ),
        BlocProvider(
          create: (_) => getIt<ProductsCubit>()..getProducts(),
        ),
        BlocProvider(create: (_) => getIt<ProfileCubit>()),
        BlocProvider(create: (_) => getIt<FavoritesCubit>()),
        BlocProvider(create: (_) => LocaleCubit()),
        BlocProvider(create: (_) => ThemeCubit()),
      ],
      child: BlocBuilder<LocaleCubit, Locale>(
        builder: (context, locale) {
          final themeMode = context.watch<ThemeCubit>().state;
          return MaterialApp(
            navigatorKey: navigatorKey,
            debugShowCheckedModeBanner: false,
            title: 'زهرة العرائس',
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeMode,
            locale: locale,
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: BlocBuilder<AuthCubit, AuthState>(
              builder: (context, state) {
                if (state is AuthSuccess) return const HomeView();
                if (state is AuthInitial || state is AuthLoading) {
                  return const Scaffold(
                    body: SafeArea(
                      child: SingleChildScrollView(
                        physics: NeverScrollableScrollPhysics(),
                        child: Column(
                          children: [
                            HomeHeaderSkeleton(),
                            ProductGridSkeleton(),
                          ],
                        ),
                      ),
                    ),
                  );
                }
                return const LoginView();
              },
            ),
          );
        },
      ),
    );
  }
}
