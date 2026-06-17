import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../UserProvider.dart';
import '../l10n/app_localizations.dart';
import '../theme/theme_provider.dart';
import '../localization/locale_provider.dart';
import '../utils/app_colors.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final localeProvider = context.watch<LocaleProvider>();
    final userProvider = context.watch<UserProvider>();

    final isDark = themeProvider.themeMode == ThemeMode.dark;
    final isArabic = localeProvider.locale.languageCode == 'ar';
    final t = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset(
                        'assets/login/logoR.png',
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userProvider.name.isNotEmpty ? userProvider.name : 'No Name',
                        style: const TextStyle(
                          fontSize: 24,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        userProvider.email.isNotEmpty ? userProvider.email : 'No Email',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    _buildDropdownTile(
                      label: t.t('language_label'),
                      value: isArabic ? 'Arabic' : 'English',
                      items: const ['Arabic', 'English'],
                      onChanged: (value) {
                        final code = value == 'Arabic' ? 'ar' : 'en';
                        localeProvider.setLocale(Locale(code));
                      },
                      isDark: isDark,
                    ),
                    const SizedBox(height: 20),
                    _buildDropdownTile(
                      label: t.t('Theme'),
                      value: isDark ? 'Dark' : 'Light',
                      items: const ['Light', 'Dark'],
                      onChanged: (value) {
                        themeProvider.toggleTheme(value == 'Dark');
                      },
                      isDark: isDark,
                    ),
                  ],
                ),
              ),
            ),

            Transform.translate(offset: const Offset(0, -15),
              child: Container(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      alignment: Alignment.centerLeft,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      fixedSize: const Size(350, 50),
                    ),
                    onPressed: () {
                      userProvider.clearUser();
                      Navigator.pushReplacementNamed(context, '/login');
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        const Icon(Icons.logout),
                        const SizedBox(width: 8),
                        Text(
                          t.t('Logout'),
                          style: const TextStyle(fontSize: 20,),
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

  Widget _buildDropdownTile({
    required String label,
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        Container
          (
          width: double.infinity,
          height: 48,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF101127) : Colors.white,
            border: Border.all(
              color: AppColors.primary,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            underline: const SizedBox(),
            icon: const Icon(
              Icons.arrow_drop_down,
              size: 40,
              color: AppColors.primary,
            ),
            dropdownColor: isDark ? const Color(0xFF101127) : Colors.white,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
            items: items
                .map(
                  (item) => DropdownMenuItem(
                    value: item,
                    child: Text(item),
                  ),
                )
                .toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}