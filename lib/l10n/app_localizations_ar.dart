// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'SmartStock';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get emailHint => 'أدخل بريدك الإلكتروني';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get passwordHint => 'أدخل كلمة المرور';

  @override
  String get loginLabel => 'تسجيل الدخول';

  @override
  String get loginFailed => 'فشل تسجيل الدخول';

  @override
  String get passwordResetSent => 'تم إرسال رابط إعادة تعيين كلمة المرور!';

  @override
  String get errorLabel => 'خطأ:';

  @override
  String get enterValidEmailFirst => 'أدخل بريداً إلكترونياً صحيحاً أولاً';

  @override
  String get googleSignInCanceled => 'تم إلغاء تسجيل الدخول عبر جوجل';

  @override
  String get googleSignInFailed => 'فشل تسجيل الدخول عبر جوجل:';

  @override
  String get dontHaveAccount => 'ليس لديك حساب؟';

  @override
  String get signUpLabel => 'إنشاء حساب';

  @override
  String get nameLabel => 'الاسم';

  @override
  String get confirmPasswordLabel => 'تأكيد كلمة المرور';

  @override
  String get acceptTermsLabel => 'أوافق على الشروط والأحكام';

  @override
  String get loggedInSuccessfully => 'تم تسجيل الدخول بنجاح';

  @override
  String get pleaseAcceptTerms => 'يرجى الموافقة على الشروط والأحكام';

  @override
  String get welcomeToSmartStock => 'مرحبًا بك في SmartStock!';

  @override
  String get totalClients => 'إجمالي العملاء';

  @override
  String get quickActions => 'إجراءات سريعة';

  @override
  String get addClient => 'إضافة عميل';

  @override
  String get viewClients => 'عرض العملاء';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get settings => 'الإعدادات';

  @override
  String get clientsList => 'قائمة العملاء';

  @override
  String get noClientsYet => 'لا يوجد عملاء بعد.';

  @override
  String get close => 'إغلاق';

  @override
  String get screenUnderDevelopment => 'هذه الشاشة قيد التطوير...';

  @override
  String get companyLabel => 'الشركة:';

  @override
  String get uploadImageOptional => 'رفع صورة (اختياري)';

  @override
  String get productName => 'اسم المنتج';

  @override
  String get productType => 'نوع المنتج';

  @override
  String get numberOfProducts => 'عدد المنتجات';

  @override
  String get startDate => 'تاريخ البدء';

  @override
  String get endDate => 'تاريخ الانتهاء';

  @override
  String get cancel => 'إلغاء';

  @override
  String get update => 'تعديل';

  @override
  String get delete => 'حذف';

  @override
  String get alreadyHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String get signupFailed => 'البريد مستخدم بالفعل أو حدث خطأ';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get signInWithGoogle => 'تسجيل الدخول عبر جوجل';

  @override
  String get pleaseEnterEmail => 'يرجى إدخال بريدك الإلكتروني';

  @override
  String get enterValidEmail => 'أدخل بريداً إلكترونياً صحيحاً';

  @override
  String get pleaseEnterPassword => 'يرجى إدخال كلمة المرور';

  @override
  String get passwordMinLength => 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';

  @override
  String get pleaseEnterName => 'يرجى إدخال اسمك';

  @override
  String get passwordsDoNotMatch => 'كلمات المرور غير متطابقة';

  @override
  String get editProduct => 'تعديل المنتج';

  @override
  String get createProduct => 'إنشاء منتج';

  @override
  String get pleaseEnterProductName => 'يرجى إدخال اسم المنتج';

  @override
  String get pleaseEnterProductType => 'يرجى إدخال نوع المنتج';

  @override
  String get pleaseEnterNumberOfProducts => 'يرجى إدخال عدد المنتجات';

  @override
  String get pleaseEnterValidNumber => 'يرجى إدخال رقم صحيح موجب';

  @override
  String get pleaseSelectStartDate => 'يرجى اختيار تاريخ البدء';

  @override
  String get pleaseSelectEndDate => 'يرجى اختيار تاريخ الانتهاء';

  @override
  String get save => 'حفظ';

  @override
  String get clientListTitle => 'قائمة العملاء';

  @override
  String get searchByClientName => 'ابحث باسم العميل...';

  @override
  String get noMatchingClients => 'لا يوجد عملاء متطابقين.';

  @override
  String get editClient => 'تعديل العميل';

  @override
  String get createClient => 'إنشاء عميل';

  @override
  String get clientName => 'الاســـم';

  @override
  String get companyName => 'الــشركة';

  @override
  String get updateData => 'تحديث البيانات';

  @override
  String get saveClient => 'حفظ العميل';

  @override
  String pleaseEnterField(String fieldName) {
    return 'المعذرة، يجب إدخال $fieldName';
  }

  @override
  String get savedSuccessfully => 'تم الحفظ..';

  @override
  String get saveFailed => 'فشل الحفظ..';

  @override
  String get updatedSuccessfully => 'تم التعديل..';

  @override
  String get deletedSuccessfully => 'تم الحــذف..';

  @override
  String get noData => 'لا يوجـد بيانات.';

  @override
  String get exportAsPdf => 'تصدير كـ PDF';

  @override
  String get add => 'إضافة';

  @override
  String get typeLabel => 'النوع:';

  @override
  String get quantityLabel => 'الكمية:';

  @override
  String get startDateLabel => 'تاريخ البدء:';

  @override
  String get endDateLabel => 'تاريخ الانتهاء:';

  @override
  String get noName => 'بدون اسم';

  @override
  String get notAvailable => 'غير متوفر';

  @override
  String get notSpecified => 'غير محدد';

  @override
  String get unknown => 'غير معروف';

  @override
  String get smartInventoryManagement => 'إدارة المخزون الذكية';

  @override
  String get language => 'اللغة';

  @override
  String get theme => 'المظهر';

  @override
  String get lightMode => 'مضيء';

  @override
  String get darkMode => 'داكن';

  @override
  String get systemDefault => 'تلقائي';

  @override
  String get generalPreferences => 'المفضّلات العامة';

  @override
  String get applicationSection => 'معلومات التطبيق';

  @override
  String get appVersion => 'إصدار التطبيق';

  @override
  String get currentLanguage => 'اللغة الحالية';

  @override
  String get currentTheme => 'المظهر الحالي';

  @override
  String get aboutSection => 'حول التطبيق';

  @override
  String get aboutDescription =>
      'SmartStock هو تطبيق ذكي ومبتكر مصمم خصيصاً لمساعدتك في إدارة المخزون واشتراكات العملاء بكفاءة وسهولة.';

  @override
  String get developerInfo => 'المطور';

  @override
  String get contactInfo => 'الدعم الفني';

  @override
  String get english => 'الإنجليزية';

  @override
  String get arabic => 'العربية';

  @override
  String get backupAndRestore => 'النسخ الاحتياطي والاستعادة';

  @override
  String get comingSoon => 'قريباً';

  @override
  String get notificationsSettings => 'الإشعارات';

  @override
  String get chooseLanguage => 'اختر اللغة';

  @override
  String get chooseTheme => 'اختر المظهر';

  @override
  String get errorUserNotFound => 'لا يوجد حساب مرتبط بهذا البريد الإلكتروني.';

  @override
  String get errorWrongPassword => 'كلمة المرور غير صحيحة.';

  @override
  String get errorInvalidEmail => 'صيغة البريد الإلكتروني غير صحيحة.';

  @override
  String get errorWeakPassword => 'كلمة المرور المدخلة ضعيفة جداً.';

  @override
  String get errorEmailInUse => 'البريد الإلكتروني مسجل مسبقاً.';

  @override
  String get errorNetworkRequestFailed =>
      'خطأ في الشبكة، يرجى التحقق من اتصالك.';

  @override
  String get errorTooManyRequests => 'طلبات كثيرة جداً. يرجى المحاولة لاحقاً.';

  @override
  String get errorUnknown => 'حدث خطأ غير معروف.';

  @override
  String get verifyEmailTitle => 'تحقق من بريدك الإلكتروني';

  @override
  String get verifyEmailMessage => 'تم إرسال رابط التحقق إلى البريد التالي:';

  @override
  String get checkVerificationStatus => 'تم التحقق';

  @override
  String get resendVerificationEmail => 'إعادة إرسال الرابط';

  @override
  String get emailVerifiedSuccess => 'تم التحقق من البريد بنجاح!';

  @override
  String get emailNotVerifiedYet =>
      'لم يتم التحقق من البريد بعد. تفقد صندوق الوارد.';

  @override
  String get resendEmailSuccess => 'تم إعادة إرسال رابط التحقق!';

  @override
  String get resendEmailWait => 'يرجى الانتظار قبل إعادة الإرسال مرة أخرى.';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get termsOfService => 'شروط الخدمة';

  @override
  String get featureNotAvailableTitle => 'قريباً';

  @override
  String get featureNotAvailableMessage =>
      'هذه الميزة قيد التطوير حالياً وستكون متاحة في التحديثات القادمة.';

  @override
  String get exportDatabase => 'تصدير قاعدة البيانات';

  @override
  String get importDatabase => 'استيراد قاعدة البيانات';

  @override
  String get accountSection => 'الحساب';

  @override
  String get appearanceSection => 'المظهر';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get dashboard => 'الرئيسية';

  @override
  String get inventory => 'المخزون';

  @override
  String get alerts => 'التنبيهات';

  @override
  String get safeStatus => 'حالة آمنة';

  @override
  String get warningStatus => 'يقترب من الانتهاء';

  @override
  String get dangerStatus => 'يتطلب تدخلاً';

  @override
  String get totalProducts => 'إجمالي المنتجات';

  @override
  String get expiredProducts => 'المنتجات المنتهية';

  @override
  String get expiringSoon => 'تقترب من الانتهاء';

  @override
  String get scanBarcode => 'مسح باركود';

  @override
  String get newProduct => 'منتج جديد';

  @override
  String get newClient => 'عميل جديد';

  @override
  String get dashboardGreeting => 'مرحباً! مخزنك ذكي اليوم.';

  @override
  String get searchProducts => 'ابحث عن المنتجات...';

  @override
  String get quantityLbl => 'الكمية: ';

  @override
  String get edit => 'تعديل';

  @override
  String get details => 'التفاصيل';

  @override
  String get emptyInventoryTitle => 'مخزنك فارغ';

  @override
  String get emptyInventoryDesc =>
      'لنبدأ في إضافة منتجاتك لحمايتها من الانتهاء.';

  @override
  String get safe => 'آمن';

  @override
  String get warning => 'قريب';

  @override
  String get danger => 'منتهي';

  @override
  String get allAlerts => 'كل التنبيهات';

  @override
  String get expiredAlerts => 'منتهية';

  @override
  String get expiringSoonAlerts => 'تقترب من الانتهاء';

  @override
  String expiredDaysAgo(Object days) {
    return 'منتهي منذ $days أيام';
  }

  @override
  String expiringInDays(Object days) {
    return 'ينتهي خلال $days أيام';
  }

  @override
  String get updateExpiry => 'تحديث الصلاحية';

  @override
  String get alertSummary => 'ملخص التنبيهات';

  @override
  String get mostCritical => 'الأكثر خطورة';

  @override
  String get noAlertsTitle => 'عمل رائع!';

  @override
  String get noAlertsDesc => 'لا توجد منتجات تحتاج اهتمامك حالياً.';

  @override
  String get pointCameraToBarcode => 'وجه الكاميرا نحو الباركود للمسح';

  @override
  String get cameraPermissionDenied => 'تم رفض صلاحية الكاميرا';

  @override
  String scannerError(Object error) {
    return 'خطأ في الماسح: $error';
  }

  @override
  String get barcodeField => 'الباركود (اختياري)';

  @override
  String get dataManagement => 'إدارة البيانات';

  @override
  String get backupData => 'نسخة احتياطية (JSON)';

  @override
  String get restoreData => 'استعادة البيانات (JSON)';

  @override
  String get exportCsv => 'تصدير تقرير (CSV)';

  @override
  String get restoreSummaryTitle => 'ملخص الاستعادة';

  @override
  String restoreSummaryContent(int productsCount, int clientsCount) {
    return 'سيتم استيراد:\n\n- $productsCount منتجات\n- $clientsCount عملاء\n\nسيتم استبدال جميع البيانات الحالية. سيتم إنشاء نسخة احتياطية تلقائية قبل الاستبدال. هل تريد المتابعة؟';
  }

  @override
  String get proceed => 'متابعة';

  @override
  String get success => 'نجاح';

  @override
  String get backupSuccess => 'تم إنشاء النسخة الاحتياطية بنجاح';

  @override
  String get restoreSuccess => 'تمت استعادة البيانات بنجاح';

  @override
  String get invalidBackup => 'ملف النسخة الاحتياطية غير صالح أو تالف';

  @override
  String get emptyClientsTitle => 'لا يوجد عملاء بعد';

  @override
  String get emptyClientsDesc =>
      'أضف أول عميل لك للبدء في إدارة علاقاتك التجارية';

  @override
  String get products => 'منتجات';
}
