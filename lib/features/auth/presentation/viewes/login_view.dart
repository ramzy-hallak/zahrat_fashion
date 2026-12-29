import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/localization/language_checkboxes.dart';
import '../../../../core/localization/locale_cubit.dart';
import '../manager/auth_cubit.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  static const _primary = Color(0xFF6D214F);
  static const _gold = Color(0xFFC9A227);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [Color(0xFF3B1030), Color(0xFF6D214F), Color(0xFF9C3A67)],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                top: -70,
                left: -50,
                child: _circle(190, Colors.white.withValues(alpha: 0.07)),
              ),
              Positioned(
                bottom: -90,
                right: -60,
                child: _circle(230, _gold.withValues(alpha: 0.14)),
              ),
              SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 22, vertical: 28),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 430),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 84,
                            height: 84,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.12),
                              border: Border.all(color: _gold, width: 1.6),
                            ),
                            child: const Icon(
                              Icons.diamond_outlined,
                              color: _gold,
                              size: 42,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            context.tr('زهرة العرائس', 'Zahrat Al-Araus'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            context.tr(
                              'أهلاً فيك، ادخل بحساب غوغل لمتابعة التسوق',
                              'Welcome, sign in with Google to continue shopping',
                            ),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 28),
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 24,
                                  offset: Offset(0, 12),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  context.tr('تسجيل الدخول', 'Sign in'),
                                  style: const TextStyle(
                                    color: _primary,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  context.tr(
                                    'اختار حساب غوغل تبعك وبس، بدون كلمة سر',
                                    'Just pick your Google account, no password needed',
                                  ),
                                  style: const TextStyle(
                                    color: Colors.black54,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                BlocConsumer<AuthCubit, AuthState>(
                                  listener: (context, state) {
                                    if (state is AuthFailure) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(state.errMessage),
                                          backgroundColor: Colors.redAccent,
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    }
                                    if (state is AuthSuccess) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content:
                                              Text('أهلاً ${state.user.email}'),
                                          backgroundColor: _primary,
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    }
                                  },
                                  builder: (context, state) {
                                    final loading = state is AuthLoading;
                                    return SizedBox(
                                      height: 56,
                                      child: OutlinedButton.icon(
                                        onPressed: loading
                                            ? null
                                            : () => context
                                                .read<AuthCubit>()
                                                .loginWithGoogle(),
                                        style: OutlinedButton.styleFrom(
                                          backgroundColor: Colors.white,
                                          foregroundColor: Colors.black87,
                                          side: const BorderSide(
                                            color: Color(0xFFDADCE0),
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                        ),
                                        icon: loading
                                            ? const SizedBox(
                                                width: 22,
                                                height: 22,
                                                child:
                                                    CircularProgressIndicator(
                                                  color: _primary,
                                                  strokeWidth: 2.6,
                                                ),
                                              )
                                            : const Text(
                                                'G',
                                                style: TextStyle(
                                                  fontSize: 22,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFF4285F4),
                                                ),
                                              ),
                                        label: Text(
                                          context.tr(
                                            'المتابعة عبر Google',
                                            'Continue with Google',
                                          ),
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          const LanguageCheckboxes(textColor: Colors.white),
                          const Text(
                            'Zahrat Fashion',
                            style: TextStyle(
                              color: Colors.white54,
                              letterSpacing: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
    );
  }

  Widget _circle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}
