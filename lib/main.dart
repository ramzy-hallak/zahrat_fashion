import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/localization/locale_cubit.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import 'core/di/service_locator.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'features/auth/presentation/manager/auth_cubit.dart';
import 'features/auth/presentation/viewes/login_view.dart';
import 'features/products/presentation/manager/products_cubit.dart';
import 'features/profile/presentation/manager/profile_cubit.dart';
import 'home_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();
  await GoogleSignIn.instance.initialize();

  // المفاتيح بتجي من config.json المحلي (مو مرفوع على GitHub):
  // flutter run --dart-define-from-file=config.json
  const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  const supabaseKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseKey);

  setupServiceLocator();

  runApp(const ZahratFashionApp());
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
        BlocProvider(create: (_) => LocaleCubit()),
        BlocProvider(create: (_) => ThemeCubit()),
      ],
      child: BlocBuilder<LocaleCubit, Locale>(
        builder: (context, locale) {
          final themeMode = context.watch<ThemeCubit>().state;
          return MaterialApp(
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
                return const LoginView();
              },
            ),
          );
        },
      ),
    );
  }
}
