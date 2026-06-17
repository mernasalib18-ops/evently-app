import 'package:flutter/widgets.dart';

class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'profile': 'Profile',
      'dark_mode': 'Dark Mode',
      'language_label': 'Language',
      'en': 'EN',
      'ar': 'AR',
      'onboarding_title': 'Personalize Your Experience',
      'onboarding_desc':
          'Choose your preferred theme and language to \nget started with a comfortable, tailored \n experience that suits your style.',
      'lets_start': "Let's Start",
      'login': 'Login',
      'email': 'Email',
      'password': 'Password',
      'forget_password': 'Forget Password?',
      'dont_have_account': "Don’t Have Account ? ",
      'create_account': 'Create Account',
      'name': 'Name',
      're_password': 'Re Password',
      'already_have_account': 'Already have an account? ',
      'or': 'Or',
      'login_with_google': 'Login With Google',
      'find_events_title': 'Find Events That Inspire You',
      'effortless_planning_title': 'Effortless Event Planning',
      'connect_share_title': 'Connect with Friends & Share Moments',
    },
    'ar': {
      'profile': 'الملف الشخصي',
      'dark_mode': 'الوضع الداكن',
      'language_label': 'اللغة (ع/إن)',
      'en': 'إن',
      'ar': 'ع',
      'onboarding_title': 'خصّص تجربتك',
      'onboarding_desc':
          'اختر المظهر واللغة المفضلة لديك\nلبدء استخدام تجربة مريحة ومخصّصة\nتناسب أسلوبك.',
      'lets_start': 'لنبدأ',
      'login': 'تسجيل الدخول',
      'email': 'البريد الإلكتروني',
      'password': 'كلمة المرور',
      'forget_password': 'نسيت كلمة المرور؟',
      'dont_have_account': 'ليس لديك حساب؟ ',
      'create_account': 'إنشاء حساب',
      'name': 'الاسم',
      're_password': 'تأكيد كلمة المرور',
      'already_have_account': 'هل لديك حساب؟ ',
      'or': 'أو',
      'login_with_google': 'تسجيل بواسطة جوجل',
      'find_events_title': 'اكتشف فعاليات تلهمك',
      'effortless_planning_title': 'تخطيط فعاليات بسهولة',
      'connect_share_title': 'تواصل مع الأصدقاء وشارك اللحظات',
    },
  };

  String t(String key) {
    final lang = locale.languageCode;
    return _localizedValues[lang]?[key] ?? _localizedValues['en']![key] ?? key;
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'ar'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale);

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) =>
      false;
}
