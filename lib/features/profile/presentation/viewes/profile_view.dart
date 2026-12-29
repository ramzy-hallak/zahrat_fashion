import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/localization/language_checkboxes.dart';
import '../../../../core/localization/locale_cubit.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../auth/presentation/manager/auth_cubit.dart';
import '../../domain/entities/profile_entity.dart';
import '../manager/profile_cubit.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final user = authState is AuthSuccess ? authState.user : null;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('الملف الشخصي', 'Profile'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF6D214F), Color(0xFF9B2C5F)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 42,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.person, size: 44, color: Colors.white),
                ),
                const SizedBox(height: 14),
                Text(
                  user?.email ?? '',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: context.tr('الاسم', 'Name'),
              prefixIcon: const Icon(Icons.badge_outlined),
            ),
          ),
          const SizedBox(height: 16),
          BlocConsumer<ProfileCubit, ProfileState>(
            listener: (context, state) {
              if (state is ProfileSuccess) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      context.tr('انحفظ الملف الشخصي', 'Profile saved'),
                    ),
                  ),
                );
              }
              if (state is ProfileFailure) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.errMessage)),
                );
              }
            },
            builder: (context, state) => SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: user == null || state is ProfileLoading
                    ? null
                    : () => context.read<ProfileCubit>().saveProfile(
                          ProfileEntity(
                            id: user.id,
                            email: user.email,
                            displayName: _nameController.text.trim(),
                          ),
                        ),
                child: Text(context.tr('حفظ', 'Save')),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Icon(Icons.language, color: Color(0xFF6D214F)),
                  const SizedBox(width: 12),
                  Text(
                    context.tr('اللغة', 'Language'),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: LanguageCheckboxes(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: SwitchListTile(
              secondary: const Icon(
                Icons.dark_mode_outlined,
                color: Color(0xFF6D214F),
              ),
              title: Text(
                context.tr('الوضع الليلي', 'Dark mode'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              value: context.watch<ThemeCubit>().isDark,
              onChanged: (value) =>
                  context.read<ThemeCubit>().setDark(value),
            ),
          ),
          const SizedBox(height: 32),
          OutlinedButton.icon(
            onPressed: () => context.read<AuthCubit>().signOut(),
            icon: const Icon(Icons.logout),
            label: Text(context.tr('تسجيل الخروج', 'Sign out')),
          ),
        ],
      ),
    );
  }
}
