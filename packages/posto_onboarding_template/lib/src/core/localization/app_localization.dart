import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static final _localizedValues = <String, Map<String, String>>{
    'en': {
      'app_name': 'Posto POS',
      'language_selection': 'Language Selection',
      'select_language': 'Select your preferred language to continue',
      'language_en': 'English',
      'language_ur': 'Urdu',
      'module_selection': 'Module Selection',
      'select_module': 'Select Your Business Module',
      'select_module_subtitle': 'Choose one business module to get started',
      'module_subtitle':
          'Choose the module that best fits your business. You can add more later.',
      'create_workspace': 'Create Workspace',
      'workspace_ready': 'Your workspace is ready.',
      'welcome_org': 'Welcome to',
      'dashboard': 'Dashboard',
      'welcome': 'Welcome',
      'sign_out': 'Sign Out',
      'settings': 'Settings',
      'coming_soon': 'Coming soon',
      'error_prefix': 'Error:',
      'loading_workspace': 'Loading your workspace...',
      'select_workspace': 'Select your workspace',
      'choose_organization': 'Choose an organization to continue',
      'no_organizations_found': 'No organizations found',
      'sign_out_and_try_again': 'Sign out and try again',
      'create_your_workspace': 'Create Your Workspace',
      'setup_organization': 'Set up your organization to get started',
      'org_name': 'Organization Name',
      'org_name_hint': 'e.g. My Store, Joe\'s Restaurant',
      'org_name_required': 'Organization name is required',
      'org_name_min_length': 'Name must be at least 2 characters',
      'admin_account': 'Admin Account',
      'your_full_name': 'Your Full Name',
      'full_name_hint': 'Enter your full name',
      'full_name_required': 'Full name is required',
      'full_name_min_length': 'Name must be at least 2 characters',
      'phone': 'Phone Number',
      'phone_hint': 'e.g. +92 300 1234567',
      'phone_required': 'Phone number is required',
      'phone_invalid': 'Please enter a valid phone number',
      'email': 'Email',
      'email_hint': 'Enter your email',
      'email_required': 'Email is required',
      'email_invalid': 'Please enter a valid email',
      'password': 'Password',
      'password_hint': 'Create a password',
      'password_required': 'Password is required',
      'password_min_length': 'Password must be at least 8 characters',
      'password_uppercase': 'Must contain an uppercase letter',
      'password_lowercase': 'Must contain a lowercase letter',
      'password_digit': 'Must contain a number',
      'confirm_password': 'Confirm Password',
      'confirm_password_hint': 'Re-enter your password',
      'confirm_password_required': 'Please confirm your password',
      'passwords_do_not_match': 'Passwords do not match',
      'agree_to_terms': 'I agree to the Terms & Conditions and Privacy Policy',
      'already_have_account': 'Already have an account?',
      'sign_in': 'Sign In',
      'terms_of_service':
          'By creating a workspace, you agree to our Terms of Service',
      'terms_agree_required': 'Please agree to the Terms & Conditions',
      'org_name_unavailable':
          'This organization name is already taken. Please choose another.',
      'availability_check_failed':
          "We couldn't verify availability. You can continue and we'll check on submit.",
      'email_already_registered':
          'This email is already registered. Please use a different email or sign in.',
      'restaurant': 'Restaurant & Cafe',
      'retail': 'Retail & Fashion',
      'grocery': 'Grocery & Supermarket',
      'pharmacy': 'Health & Beauty / Pharmacy',
      'general': 'General / Other',
      'restaurant_desc': 'Food, beverages, desserts',
      'retail_desc': 'Clothing, accessories, footwear',
      'grocery_desc': 'Food items, vegetables, household',
      'pharmacy_desc': 'Medicine, supplements, cosmetics',
      'general_desc': 'Mixed items, gifts, services',
      'clinic': 'Clinic & Healthcare',
      'clinic_desc': 'Appointments, patients, prescriptions',
      'empty_dashboard_title': 'Workspace ready',
      'empty_dashboard_subtitle':
          'Your onboarding shell is connected. Add business modules to start using POS, inventory, orders, or reporting.',
      'add_first_module': 'Add your first business module',
      'role': 'Role',
      'login_title': 'Sign in to your account',
      'forgot_password': 'Forgot Password?',
      'forgot_password_enter_email': 'Please enter your email address first',
      'forgot_password_invalid': 'Please enter a valid email address',
      'forgot_password_sent':
          'Password reset link sent to \$email. Check your inbox.',
      'forgot_password_error': 'Unable to send reset email. Please try again.',
      'login_button': 'Sign In',
      'create_account': 'Create Account',
      'need_help': 'Need help? Contact your administrator',
      'remember_me': 'Remember Me',
      'no_account': 'Don\'t have an account?',
      'reset_password_title': 'Reset Password',
      'reset_password_subtitle': 'Enter your new password below',
      'new_password': 'New Password',
      'new_password_hint': 'Enter new password',
      'reset_password_button': 'Reset Password',
      'back_to_login': 'Back to Login',
      'password_reset_success': 'Password reset successfully',
      'operator_selection': 'Operator Setup',
      'operator_selection_subtitle': 'How will you operate this workspace?',
      'solo_operator': 'Solo Operator',
      'solo_operator_desc':
          'I will run this business by myself. No additional staff accounts needed right now.',
      'multi_operator': 'Multi-Operator',
      'multi_operator_desc':
          'I will have multiple staff members (cashiers, waiters, managers) using this system.',
      'continue_setup': 'Continue',
      'contact_support': 'Contact Support',
      'contact_delay_message':
          'Thank you for reaching out. Please note there may be a slight delay in our response. We apologize for any inconvenience and appreciate your patience.',
      'copied_phone': 'Phone number copied',
      'copied_email': 'Email copied',
      'account_details': 'Account Details',
      'business_type': 'Business Type',
      'operator_setup': 'Operator Setup',
      'creating_workspace': 'Creating your workspace...',
      'verify_email_title': 'Verify Your Email',
      'verify_email_subtitle':
          'We\'ve sent a verification link to your email. Please check your inbox and click the link to activate your account.',
      'verify_email_cta': 'I\'ve verified my email — Sign In',
      'verify_email_hint':
          'Didn\'t receive the email? Check your spam folder or contact support.',
      'verify_email_unconfirmed_subtitle':
          'Your email has not been confirmed yet. Please check your inbox or resend the confirmation email.',
      'resend_email': 'Resend Confirmation Email',
      'email_confirmed_title': 'Email Verified!',
      'email_confirmed_subtitle':
          'Your email has been confirmed. Continue setting up your workspace.',
      'continue_setup_title': 'Continue Your Setup',
      'continue_setup_subtitle':
          'Great, your email is verified! Let\'s pick up where you left off.',
      'no_draft_title': 'No Setup in Progress',
      'no_draft_subtitle':
          'We couldn\'t find a previous setup draft. Please start a new signup.',
      'start_fresh': 'Start a fresh signup',
      'capture_prescription': 'Capture Prescription',
      'patient_history': 'Patient History',
      'patient_name': 'Patient Name',
      'phone_number': 'Phone Number',
      'prescription_saved': 'Prescription saved successfully',
      'no_visits_found': 'No visits found',
      'add_prescription': 'Add Prescription',
      'cancel': 'Cancel',
      'continue': 'Continue',
    },
    'ur': {
      'app_name': 'پوسٹو POS',
      'language_selection': 'زبان کا انتخاب',
      'select_language': 'جاری رکھنے کے لیے اپنی پسندیدہ زبان منتخب کریں',
      'language_en': 'English',
      'language_ur': 'اردو',
      'module_selection': 'ماڈیول کا انتخاب',
      'select_module': 'اپنا بزنس ماڈیول منتخب کریں',
      'select_module_subtitle': 'شروعات کے لیے ایک بزنس ماڈیول منتخب کریں',
      'module_subtitle':
          'وہ ماڈیول منتخب کریں جو آپ کے بزنس سے بہترین مطابقت رکھتا ہے۔ بعد میں مزید شامل کر سکتے ہیں۔',
      'create_workspace': 'ورک سپیس بنائیں',
      'workspace_ready': 'آپ کا ورک سپیس تیار ہے۔',
      'welcome_org': 'خوش آمدید',
      'dashboard': 'ڈیش بورڈ',
      'welcome': 'خوش آمدید',
      'sign_out': 'لاگ آؤٹ',
      'settings': 'سیٹنگز',
      'coming_soon': 'جلد آرہا ہے',
      'error_prefix': 'خرابی:',
      'loading_workspace': 'آپ کا ورک سپیس لوڈ ہو رہا ہے...',
      'select_workspace': 'اپنا ورک سپیس منتخب کریں',
      'choose_organization': 'جاری رکھنے کے لیے کوئی تنظیم منتخب کریں',
      'no_organizations_found': 'کوئی تنظیم نہیں ملی',
      'sign_out_and_try_again': 'لاگ آؤٹ کریں اور دوبارہ کوشش کریں',
      'create_your_workspace': 'اپنا ورک سپیس بنائیں',
      'setup_organization': 'شروعات کے لیے اپنی تنظیم سیٹ اپ کریں',
      'org_name': 'تنظیم کا نام',
      'org_name_hint': 'مثال: می اسٹور، جو کا ریسٹورنٹ',
      'org_name_required': 'تنظیم کا نام درکار ہے',
      'org_name_min_length': 'نام کم از کم 2 حروف کا ہونا چاہیے',
      'admin_account': 'ایڈمن اکاؤنٹ',
      'your_full_name': 'آپ کا پورا نام',
      'full_name_hint': 'اپنا پورا نام داخل کریں',
      'full_name_required': 'پورا نام درکار ہے',
      'full_name_min_length': 'نام کم از کم 2 حروف کا ہونا چاہیے',
      'phone': 'فون نمبر',
      'phone_hint': 'مثال: +92 300 1234567',
      'phone_required': 'فون نمبر درکار ہے',
      'phone_invalid': 'براہ کرم درست فون نمبر داخل کریں',
      'email': 'ای میل',
      'email_hint': 'اپنا ای میل داخل کریں',
      'email_required': 'ای میل درکار ہے',
      'email_invalid': 'براہ کرم درست ای میل داخل کریں',
      'password': 'پاسورڈ',
      'password_hint': 'پاسورڈ بنائیں',
      'password_required': 'پاسورڈ درکار ہے',
      'password_min_length': 'پاسورڈ کم از کم 8 حروف کا ہونا چاہیے',
      'password_uppercase': 'بڑا حرف ہونا ضروری ہے',
      'password_lowercase': 'چھوٹا حرف ہونا ضروری ہے',
      'password_digit': 'نمبر ہونا ضروری ہے',
      'confirm_password': 'پاسورڈ کی تصدیق',
      'confirm_password_hint': 'پاسورڈ دوبارہ داخل کریں',
      'confirm_password_required': 'براہ کرم پاسورڈ کی تصدیق کریں',
      'passwords_do_not_match': 'پاسورڈز میل نہیں کھاتے',
      'agree_to_terms':
          'میں شرائط و ضوابط اور رازداری کی پالیسی سے اتفاق کرتا ہوں',
      'already_have_account': 'پہلے سے اکاؤنٹ ہے؟',
      'sign_in': 'سائن ان',
      'terms_of_service':
          'ورک سپیس بناتے ہوئے آپ ہماری سروس کی شرائط سے اتفاق کرتے ہیں',
      'terms_agree_required': 'براہ کرم شرائط و ضوابط سے اتفاق کریں',
      'org_name_unavailable':
          'یہ ورگنائزیشن کا نام پہلے سے استعمال میں ہے۔ براہ کرم دوسرا نام منتخب کریں۔',
      'availability_check_failed':
          'دستیابی کی تصدیق نہیں ہو سکی۔ آپ جاری رکھ سکتے ہیں اور ہم جمع کرانے پر چیک کریں گے۔',
      'email_already_registered':
          'یہ ای میل پہلے سے رجسٹرڈ ہے۔ براہ کرم دوسری ای میل استعمال کریں یا سائن ان کریں۔',
      'restaurant': 'ریسٹورنٹ اور کافی',
      'retail': 'ریٹیل اور فیشن',
      'grocery': 'گروسری اور سپر مارکیٹ',
      'pharmacy': 'صحت و زیبائشی / فارماسی',
      'general': 'عام / دیگر',
      'restaurant_desc': 'خوراک، مشروبات، ڈیزرٹس',
      'retail_desc': 'کپڑے، ایکسسریز، جوتے',
      'grocery_desc': 'خوراک کی اشیاء، سبزیاں، گھر کے سامان',
      'pharmacy_desc': 'دوا، سپلیمنٹس، کاسمیٹکس',
      'general_desc': 'مشمولات، تحائف، سروسز',
      'clinic': 'کلینک اور ہیلتھ کیئر',
      'clinic_desc': 'مواقعات، مریضوں، نسخے',
      'empty_dashboard_title': 'ورک سپیس تیار',
      'empty_dashboard_subtitle':
          'آپ کا آن بورڈینگ شیل کنیکٹڈ ہے۔ POS، انوینٹری، آرڈرز یا رپورٹنگ استعمال کرنے کے لیے بزنس ماڈیولز شامل کریں۔',
      'add_first_module': 'اپنا پہلا بزنس ماڈیول شامل کریں',
      'role': 'رول',
      'login_title': 'اپنے اکاؤنٹ میں سائن ان کریں',
      'forgot_password': 'پاسورڈ بھول گئے؟',
      'forgot_password_enter_email': 'براہ کرم پہلے اپنا ای میل پتہ داخل کریں',
      'forgot_password_invalid': 'براہ کرم درست ای میل پتہ داخل کریں',
      'forgot_password_sent':
          'پاسورڈ ری سیٹ لنک \$email پر بھیج دیا گیا ہے۔ اپنا ان باکس چیک کریں۔',
      'forgot_password_error': 'ری سیٹ ای میل بھیجنا ممکن نہیں ہوا۔ براہ کرم دوبارہ کوشش کریں۔',
      'login_button': 'سائن ان',
      'create_account': 'اکاؤنٹ بنائیں',
      'need_help': 'مدد چاہیے؟ اپنے ایڈمنسٹریٹر سے رابطہ کریں',
      'remember_me': 'مجھے یاد رکھیں',
      'no_account': 'اکاؤنٹ نہیں ہے؟',
      'reset_password_title': 'پاسورڈ ری سیٹ کریں',
      'reset_password_subtitle': 'نیچے اپنا نیا پاسورڈ داخل کریں',
      'new_password': 'نیا پاسورڈ',
      'new_password_hint': 'نیا پاسورڈ داخل کریں',
      'reset_password_button': 'پاسورڈ ری سیٹ کریں',
      'back_to_login': 'لاگ ان پر واپس',
      'password_reset_success': 'پاسورڈ کامیابی سے ری سیٹ ہو گیا',
      'operator_selection': 'آپریٹر سیٹ اپ',
      'operator_selection_subtitle': 'آپ اس ورک سپیس کو کیسے چلائیں گے؟',
      'solo_operator': 'تنہا آپریٹر',
      'solo_operator_desc':
          'میں اس بزنس کو خود ہی چلاؤں گا۔ فی الحال اضافی سٹاف اکاؤنٹس کی ضرورت نہیں۔',
      'multi_operator': 'ملٹی آپریٹر',
      'multi_operator_desc':
          'میرے پاس متعدد سٹاف ممبران (کیشئر، ویٹر، منیجر) ہوں گے جو اس سسٹم کا استعمال کریں گے۔',
      'continue_setup': 'آگے بڑھیں',
      'contact_support': 'سپورٹ سے رابطہ کریں',
      'contact_delay_message':
          'رابطہ کرنے کے لیے شکریہ۔ براہ کرم نوٹ کریں کہ ہماری رد عمل میں تھوڑی تاخیر ہو سکتی ہے۔ ہم خوشی سے معذور رہے۔',
      'copied_phone': 'فون نمبر کاپی ہو گیا',
      'copied_email': 'ای میل کاپی ہو گئی',
      'account_details': 'اکاؤنٹ کی تفصیلات',
      'business_type': 'کاروبار کی قسم',
      'operator_setup': 'آپریٹر سیٹ اپ',
      'creating_workspace': 'آپ کا ورک سپیس بن رہا ہے...',
      'verify_email_title': 'اپنی ای میل کی تصدیق کریں',
      'verify_email_subtitle':
          'ہم نے آپ کی ای میل پر تصدیقی لنک بھیج دیا ہے۔ براہ کرم اپنا ان باکس چیک کریں اور اکاؤنٹ فعال کرنے کے لیے لنک پر کلک کریں۔',
      'verify_email_cta': 'میں نے ای میل کی تصدیق کر لی — سائن ان',
      'verify_email_hint':
          'ای میل موصول نہیں ہوا؟ اپنا سپام فولڈر چیک کریں یا سپورٹ سے رابطہ کریں۔',
      'verify_email_unconfirmed_subtitle':
          'آپ کی ای میل کی تصدیق ابھی تک نہیں ہوئی۔ براہ کرم ان باکس چیک کریں یا تصدیقی ای میل دوبارہ بھیجیں۔',
      'resend_email': 'تصدیقی ای میل دوبارہ بھیجیں',
      'email_confirmed_title': 'ای میل کی تصدیق ہو گئی!',
      'email_confirmed_subtitle':
          'آپ کی ای میل کی تصدیق ہو گئی ہے۔ اپنے ورک سپیس کے سیٹ اپ کو جاری رکھیں۔',
      'continue_setup_title': 'اپنا سیٹ اپ جاری رکھیں',
      'continue_setup_subtitle':
          'بہترین، آپ کی ای میل کی تصدیق ہو گئی ہے! آئیے وہاں سے جاری کریں جہاں آپ چھوڑے تھے۔',
      'no_draft_title': 'سیٹ اپ جاری نہیں',
      'no_draft_subtitle':
          'ہمیں پچھلا سیٹ اپ ڈرافٹ نہیں ملا۔ براہ کرم نیا سائن اپ شروع کریں۔',
      'start_fresh': 'نیا سائن اپ شروع کریں',
      'capture_prescription': 'نسخة کا تصویر لیں',
      'patient_history': 'مریض کی تاریخ',
      'patient_name': 'مریض کا نام',
      'phone_number': 'فون نمبر',
      'prescription_saved': 'نسخة محفوظ کر لی گئی',
      'no_visits_found': 'کوئی ملاقات نہیں ملی',
      'add_prescription': 'نسخة شامل کریں',
      'cancel': 'منسوخ کریں',
      'continue': 'جاری رکھیں',
    },
  };

  String get(String key) {
    return _localizedValues[locale.languageCode]?[key] ??
        _localizedValues['en']?[key] ??
        key;
  }

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'ur'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale);

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}
