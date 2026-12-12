// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Zap';

  @override
  String get homeTitle => 'Zap';

  @override
  String get profileTitle => 'الملف الشخصي';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get historyTitle => 'السجل';

  @override
  String get friendsTitle => 'الأصدقاء';

  @override
  String get receiveTitle => 'استلام';

  @override
  String get sendTitle => 'إرسال';

  @override
  String get themeTitle => 'المظهر';

  @override
  String get languageTitle => 'اللغة';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get languageEnglish => 'الإنجليزية';

  @override
  String get languageHindi => 'الهندية';

  @override
  String get trayOpenZap => 'فتح Zap';

  @override
  String get trayStatusTransferring => 'Zap — جارٍ النقل';

  @override
  String get trayStatusReady => 'Zap — جاهز للاستقبال';

  @override
  String get trayCloseMessage =>
      'لا يزال Zap يعمل في علبة النظام. استخدم قائمة العلبة للخروج.';

  @override
  String get onboardingSkip => 'تخطٍّ';

  @override
  String get onboardingContinue => 'متابعة';

  @override
  String get onboardingFinish => 'ابدأ';

  @override
  String get onboardingSetupChecklist => 'تشغيل قائمة التحقق من الإعداد';

  @override
  String onboardingStepLabel(int step, int total) {
    return 'الخطوة $step من $total';
  }

  @override
  String get onboardingDiscoverTitle => 'اكتشف الأجهزة';

  @override
  String get onboardingDiscoverDescription =>
      'تظهر الأجهزة القريبة في لحظة. لا يوجد اقتران ولا كلمات مرور، فقط اضغط وانطلق.';

  @override
  String get onboardingSelectTitle => 'اختر ملفاتك';

  @override
  String get onboardingSelectDescription =>
      'الصور ومقاطع الفيديو والمستندات. قم بتكديسها وإرسال المجموعة بأكملها مرة واحدة.';

  @override
  String get onboardingTransferTitle => 'نقل فوري';

  @override
  String get onboardingTransferDescription =>
      'شاهد الملفات تتحرك عبر الغرفة في الوقت الفعلي. لا سحابة ولا انتظار.';

  @override
  String get onboardingVerifyTitle => 'تحقق دائم';

  @override
  String get onboardingVerifyDescription =>
      'يتم التحقق من كل عملية نقل من البداية إلى النهاية، بحيث تصل الملفات تمامًا كما تم إرسالها.';

  @override
  String get qrMyCodeTitle => 'رمز الاستجابة السريعة الخاص بي';

  @override
  String get qrSetupNotReadyTitle => 'إعداد QR ليس جاهزًا بعد';

  @override
  String get qrSetupNotReadyMessage =>
      'يرجى الانتظار حتى انتهاء تسجيل الجهاز، ثم افتح هذه الشاشة مرة أخرى.';

  @override
  String get qrScanToConnect => 'مسح للاتصال';

  @override
  String get qrConnectionCode => 'رمز الاتصال';

  @override
  String get qrCopyConnectionCode => 'نسخ الرمز';

  @override
  String get qrConnectionCodeCopied => 'تم نسخ رمز الاتصال';

  @override
  String get qrShowConnectionDetails => 'إظهار تفاصيل الاتصال';

  @override
  String get qrHideConnectionDetails => 'إخفاء تفاصيل الاتصال';

  @override
  String get qrConnectionDetailsWarning =>
      'لا تشارك هذا الرمز إلا مع الشخص الذي تريد التواصل معه.';

  @override
  String get ui4d2cf951 => 'جارٍ الاتصال…';

  @override
  String ui65393754(String p0) {
    return 'جاري الاستلام… $p0%';
  }

  @override
  String get ui76fc465e => 'حدث خطأ ما';

  @override
  String get uife2079dc => 'Zap';

  @override
  String get ui2fce4529 => 'إشارة';

  @override
  String get uidb9cc3e => 'نبض';

  @override
  String get uib6e9217c => 'ازدهار';

  @override
  String get ui7354314e => 'أزرق كهربائي مع لمسات نقل كهرمانية دافئة.';

  @override
  String get uif39caff4 => 'توهج اجتماعي أرجواني مع لمسات اتصال زرقاء.';

  @override
  String get ui3c45c2e2 => 'حركة كهرمانية مع لمسات نهائية خضراء حية.';

  @override
  String get ui29cc3b47 => 'ضوء النهار';

  @override
  String get ui3f412a9e => 'كسوف';

  @override
  String get uifc321421 => 'منتصف الليل';

  @override
  String get uic2954bc2 => 'خلف';

  @override
  String get uicd86acc3 => 'إغلاق';

  @override
  String get ui9c70263c => 'عينة اللون';

  @override
  String get ui35afca3b => 'إلغاء';

  @override
  String get uif28e14cf => 'إرسال';

  @override
  String get uiabcd3a39 => 'إزالة الملف';

  @override
  String get uia0fee571 => 'نوع الملف';

  @override
  String get ui1a36a166 => 'التقدم';

  @override
  String get ui826bac69 => 'نسخ الرمز';

  @override
  String get ui5a13e946 => 'مسح البحث';

  @override
  String get ui500e3555 => 'إظهار كلمة المرور';

  @override
  String get uicd577cde => 'إخفاء كلمة المرور';

  @override
  String get uid36a45c0 => 'المشاركة ليست جاهزة. يرجى المحاولة مرة أخرى.';

  @override
  String get ui71ab25f5 => 'لا يمكن قراءة بعض العناصر المحددة.';

  @override
  String get ui521fb838 => 'هل تريد استبدال الملفات المحددة؟';

  @override
  String get uif18a56fc => 'سيتم استبدال مسودتك الحالية بالملفات من Explorer.';

  @override
  String get uie4d54f63 => 'استبدال';

  @override
  String get uic7d473a => 'هل تريد إنهاء Zap؟';

  @override
  String get uiac87c7d =>
      'سيتم مقاطعة عمليات النقل النشطة. يمكنك إعادة تجربتها عند فتح Zap مرة أخرى.';

  @override
  String get uic7b3d356 => 'إنهاء';

  @override
  String get ui545ead3e => 'الحافظة فارغة';

  @override
  String get uicdff6b87 => 'لا يمكن قراءة الحافظة';

  @override
  String get uifbaf1b33 => 'مزامنة الهدف';

  @override
  String get ui2bb86d40 => 'تحميل الأجهزة والأهداف المحفوظة';

  @override
  String get ui4e570d50 => 'مزامنة الأصدقاء';

  @override
  String get ui327af582 => 'تحميل الأصدقاء والأهداف المشتركة';

  @override
  String get uiba669c74 => 'نقل قيد التشغيل في الخلفية';

  @override
  String get uic60cabbb =>
      'يسمح نظام iOS بما يصل إلى 30 ثانية تقريبًا، مع إبقاء التطبيق مفتوحًا للملفات الكبيرة.';

  @override
  String get uid3c61db7 => 'مركز الإخطار';

  @override
  String get ui6d267c97 => 'وضع علامة على الكل كمقروءة';

  @override
  String get ui797a9445 => 'مسح الكل';

  @override
  String get ui265915f3 => 'رفض';

  @override
  String get uib057c8ee => 'إرسال إلى الجهاز';

  @override
  String get ui766a583e => 'ابدأ النقل';

  @override
  String get uif629ec3e => 'قائمة التحقق من الإعداد';

  @override
  String get ui27ad7c16 => 'لصق من الحافظة';

  @override
  String get ui381d190f => 'إشعارات';

  @override
  String get ui9cb97ca5 => 'اذهب مخفيا';

  @override
  String get ui48363871 =>
      'سيرى الأصدقاء أنك غير متصل بالإنترنت حتى تقوم بتشغيل هذا مرة أخرى. التحويلات التي تبدأها بنفسك تستمر في العمل.';

  @override
  String get ui24d8dcdf => 'لا يمكن تحديث حالتك';

  @override
  String get ui48ef35cc => 'تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get uie9ec213f => 'إجراءات سريعة';

  @override
  String get ui8f185e21 => 'إرسال النص أو الرابط';

  @override
  String get ui6bbd49b1 => 'مشاركة الملاحظات والروابط';

  @override
  String get ui34f48578 => 'إرسال الملفات';

  @override
  String get uieae74749 => 'مشاركة أي ملف أو وسائط';

  @override
  String get ui13badd69 => 'تلقي الملفات';

  @override
  String get ui94f2d1a3 => 'إظهار رمز الاستجابة السريعة للاتصال';

  @override
  String get ui334aaf1b => 'مسح QR';

  @override
  String get uiadef371b => 'مسح رمز الاستجابة السريعة للجهاز';

  @override
  String get ui4b058728 => 'إعدادات';

  @override
  String get ui4c7552b0 => 'إدارة التفضيلات';

  @override
  String get ui50e888fe => 'مؤخرًا';

  @override
  String get ui708cee6e => 'لا يوجد نشاط حديث';

  @override
  String get ui9e549ac6 => 'ستظهر عمليات النقل المكتملة هنا.';

  @override
  String get ui5213420e => 'تحقق من البريد الوارد الخاص بك';

  @override
  String get ui679a51e9 => 'إعادة تعيين كلمة المرور';

  @override
  String uidcd01328(String p0) {
    return 'لقد أرسلنا رابط إعادة التعيين إلى $p0';
  }

  @override
  String get ui1742ce50 =>
      'أدخل بريدك الإلكتروني وسنرسل لك رابط إعادة التعيين.';

  @override
  String get ui5b7ba2af => 'العودة لتسجيل الدخول';

  @override
  String get ui43352167 => 'بريد إلكتروني';

  @override
  String get ui94e61966 => 'email@example.com';

  @override
  String get uid36dc6d0 => 'الرجاء إدخال البريد الإلكتروني الخاص بك';

  @override
  String get uib3bf70c => 'الرجاء إدخال بريد إلكتروني صالح';

  @override
  String get uie10f2988 => 'إرسال رابط إعادة التعيين';

  @override
  String get ui16437fb6 => 'تم حفظ اسم المستخدم';

  @override
  String get uif074a3a2 => 'اسم المستخدم لم يعد متاحا';

  @override
  String get ui1086715 => 'اختر اسم مستخدم آخر وحاول مرة أخرى.';

  @override
  String get uife04fc0 => 'لا يمكن حفظ اسم المستخدم';

  @override
  String get uiddea5a0d => 'اختار إسم المستخدم الخاص بك';

  @override
  String get uif86cc04a =>
      'يتيح اسم المستخدم الفريد للأصدقاء العثور عليك في Zap.';

  @override
  String get uiab43d664 => 'متابعة';

  @override
  String get ui1ed888f4 => 'دعونا تسجيل الدخول';

  @override
  String get ui377594b4 => 'ابدأ باستخدام حساب مسجل';

  @override
  String get ui2cc30838 => 'كلمة المرور';

  @override
  String get uif8b9b41 => 'الرجاء إدخال كلمة المرور الخاصة بك';

  @override
  String get uic936ae54 => 'يجب أن تتكون كلمة المرور من 6 أحرف على الأقل';

  @override
  String get ui844e6efc => 'تذكرني';

  @override
  String get uie2619568 => 'هل نسيت كلمة السر؟';

  @override
  String get ui744be623 => 'تسجيل الدخول';

  @override
  String get ui50dc6622 => 'إنشاء حساب';

  @override
  String get ui54251ef9 => 'قم بإنشاء حساب للمتابعة';

  @override
  String get ui3ec793ba => 'تم إرسال بريد إلكتروني للتحقق.';

  @override
  String get uid92a8284 => 'تم التحقق من البريد الإلكتروني. فتح Zap.';

  @override
  String get ui39cc21f6 => 'لا تزال تنتظر التحقق.';

  @override
  String get ui50ec3767 => 'تحقق من بريدك الإلكتروني';

  @override
  String get ui8904008f => 'افتح الرابط الذي أرسلناه، ثم ارجع إلى هنا.';

  @override
  String get uifdf49204 => 'التحقق من حالة التأكيد';

  @override
  String ui45102e8a(String p0) {
    return 'إعادة إرسال البريد الإلكتروني (${p0}s)';
  }

  @override
  String get ui329d64e6 => 'إعادة إرسال البريد الإلكتروني';

  @override
  String get ui7f914f2a => 'أدخل عنوان بريد إلكتروني صالحًا.';

  @override
  String get uif481a681 => 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get ui8e631098 =>
      'تحقق من بريدك الإلكتروني وكلمة المرور، ثم حاول مرة أخرى.';

  @override
  String get uid3bc332e => 'لقد تم تعطيل هذا الحساب.';

  @override
  String get ui956341cc =>
      'لا يمكن إنشاء الحساب. حاول تسجيل الدخول أو استخدم بريدًا إلكترونيًا مختلفًا.';

  @override
  String get uic9e0e45c => 'اختر كلمة مرور أقوى.';

  @override
  String get ui3d1de66e =>
      'محاولات كثيرة جدًا. الرجاء الانتظار لحظة وحاول مرة أخرى.';

  @override
  String get ui12b2ce2a =>
      'لم يتم تمكين تسجيل الدخول بالبريد الإلكتروني وكلمة المرور.';

  @override
  String get uidac1b838 => 'طريقة تسجيل الدخول هذه مرتبطة بالفعل بحساب آخر.';

  @override
  String get uia7731081 => 'الرجاء تسجيل الدخول مرة أخرى للمتابعة.';

  @override
  String get ui637088ba => 'انتهت صلاحية هذا الرابط. طلب واحدة جديدة.';

  @override
  String get uia20799ab => 'هذا الرابط لم يعد صالحا. طلب واحدة جديدة.';

  @override
  String get ui1553cfbc => 'اسم المستخدم مأخوذ بالفعل. الرجاء اختيار آخر.';

  @override
  String get ui3cf999d2 => 'لم يتم استيفاء متطلبات اسم المستخدم.';

  @override
  String get uib583a9e3 => 'تنسيق اسم المستخدم غير صالح.';

  @override
  String get uib3c04cad => 'ليس لديك الإذن للقيام بهذا الإجراء.';

  @override
  String get uiad7b0fa9 => 'الرجاء تسجيل الدخول للمتابعة.';

  @override
  String get ui452214db => 'الخدمة غير متاحة مؤقتا. حاول مرة أخرى لاحقًا.';

  @override
  String get ui24546606 => 'تم تثبيت التحديث';

  @override
  String ui98f5003c(String p0) {
    return 'تم تنزيل التصحيح $p0. أعد تشغيل Zap لإنهاء تطبيق التحديث.';
  }

  @override
  String get uic309c973 => 'تم تنزيل تحديث جديد. أعد تشغيل Zap لإنهاء تطبيقه.';

  @override
  String get ui8dfd6c42 => 'جارٍ بدء Zap...';

  @override
  String get uibbcf88 => 'جارٍ فتح Zap...';

  @override
  String get uid36ed6cc => '3-20 حرفًا أو رقمًا أو شرطات سفلية';

  @override
  String get ui1c08d4d9 => 'اسم المستخدم';

  @override
  String get uic6127a81 => 'your_handle';

  @override
  String get ui373bfc47 => 'استخدم من 3 إلى 20 حرفًا أو رقمًا أو شرطات سفلية';

  @override
  String get uiacf22070 => 'اختر اسم مستخدم متاحًا';

  @override
  String get ui56a785a9 => 'دع الناس يجدونني عن طريق اسم المستخدم';

  @override
  String get uid450faf4 =>
      'هذا الإعداد منفصل عن البحث في البريد الإلكتروني ويمكن تغييره لاحقًا.';

  @override
  String get uif88ce2e9 => 'قوة كلمة المرور';

  @override
  String get ui49614039 => 'أنا أوافق على الشروط والأحكام';

  @override
  String get ui2e6acad => 'الشروط المطلوبة';

  @override
  String get ui909885ac => 'يرجى قبول الشروط والأحكام.';

  @override
  String get uid0c9f614 =>
      'تم إرسال بريد إلكتروني للتحقق. تحقق من البريد الوارد.';

  @override
  String get ui9010932f => 'الاسم الكامل';

  @override
  String get ui45e079f8 => 'جون دو';

  @override
  String get ui55f3e10b => 'الرجاء إدخال اسمك';

  @override
  String get ui5ad9dc20 => 'تأكيد كلمة المرور';

  @override
  String get uia8bf4976 => 'كلمات المرور غير متطابقة';

  @override
  String get ui2c681f6f => 'لا يمكن البحث الآن';

  @override
  String uifb1ac22a(String p0, String p1) {
    return 'تم قبول طلبات $p0/$p1';
  }

  @override
  String uie843d29a(String p0) {
    return 'تم قبول طلبات $p0';
  }

  @override
  String ui2ae1864f(String p0, String p1) {
    return 'تم رفض طلبات $p0/$p1';
  }

  @override
  String ui1d6dd199(String p0) {
    return 'تم رفض طلبات $p0';
  }

  @override
  String get ui1b6055cb => 'إزالة صديق';

  @override
  String uie3423280(String p0) {
    return 'هل أنت متأكد أنك تريد إزالة $p0؟';
  }

  @override
  String get ui21a5901d => 'إزالة';

  @override
  String get ui690f1139 => 'حظر المستخدم';

  @override
  String ui36189d23(String p0) {
    return 'منع $p0؟ لن يتمكنوا من العثور عليك أو إرسال طلبات جديدة.';
  }

  @override
  String get uibd074002 => 'حاجز';

  @override
  String get uib0a2dbb9 => 'لا يمكن حظر المستخدم';

  @override
  String get ui1e440972 => 'ابحث عن شخص يمكنك إضافته أولاً';

  @override
  String get ui765bc5a9 => 'بحث البريد الإلكتروني';

  @override
  String get ui3c2dfe59 => 'مختفي';

  @override
  String get ui9dada1a2 =>
      'يمكن للأشخاص العثور عليك باستخدام بداية عنوان بريدك الإلكتروني.';

  @override
  String get ui8acc49b4 =>
      'لن يظهر ملفك الشخصي في بحث البريد الإلكتروني الخاص بـ \"البحث عن أشخاص\".';

  @override
  String get uif955511d => 'ابحث عن الناس';

  @override
  String get ui6e1e19e9 => 'البحث عن طريق المقبض أو البريد الإلكتروني';

  @override
  String get ui63cc7b7a => 'أصدقاء';

  @override
  String get ui65720d51 => 'إدارة اتصالاتك وطلباتك';

  @override
  String get ui47a22ca6 => 'تم إرسال طلب الصداقة';

  @override
  String get ui499ffd12 => 'طلب صداقة جديد';

  @override
  String uie3932ed8(String p0) {
    return '$p0 أرسل لك طلب صداقة.';
  }

  @override
  String get ui8e251a0d => 'تمت إزالة الصديق';

  @override
  String get ui83750471 => 'فشلت إزالة الصديق';

  @override
  String get uia12c6979 => 'فشل في تحديث المفضلة';

  @override
  String get uid4027991 => 'تم قبول طلب الصداقة';

  @override
  String get uid349b94e => 'فشل قبول الطلب';

  @override
  String get ui3bde9a3a => 'تم رفض طلب الصداقة';

  @override
  String get ui584d551d => 'فشل رفض الطلب';

  @override
  String get ui84cf15cb => 'تم إلغاء طلب الصداقة';

  @override
  String get ui266258b4 => 'فشل إلغاء الطلب';

  @override
  String get uif4392052 => 'تم حظر المستخدم';

  @override
  String get ui33be84c3 => 'تم إلغاء حظر المستخدم';

  @override
  String get ui71322d9f => 'تفاصيل الصديق';

  @override
  String get ui13788018 => 'ملفات المشاركة السريعة';

  @override
  String get ui95ed8147 => 'إزالة المفضلة';

  @override
  String get ui90dc84ec => 'ضع علامة على المفضلة';

  @override
  String get ui67624834 => 'البحث عن الأصدقاء';

  @override
  String get ui5cf817d2 => 'تم الاستلام';

  @override
  String get ui3171a39a => 'الإجراءات السائبة';

  @override
  String get ui74b18739 => 'قبول جميع الطلبات؟';

  @override
  String ui4ecbf2b9(String p0) {
    return 'سيؤدي هذا إلى قبول طلبات $p0 الواردة.';
  }

  @override
  String get ui77e04f49 => 'هل ترفض جميع الطلبات؟';

  @override
  String uib763d4a9(String p0) {
    return 'سيؤدي هذا إلى رفض طلبات $p0 الواردة.';
  }

  @override
  String get uie28dfb9f => 'مرسل';

  @override
  String get uia183c9ef => 'تأكيد';

  @override
  String get ui3074e04b => 'المزيد من الإجراءات';

  @override
  String get uif42ffecf => 'غير متصل أو مخفي';

  @override
  String get ui50b26149 => 'قبول';

  @override
  String get ui58eaef39 => 'انخفاض';

  @override
  String get uif47caeb8 => 'ابحث عن الأجهزة القريبة على الفور';

  @override
  String get ui4b7508ea =>
      'تظهر الأجهزة الموجودة على شبكة Wi-Fi أو نقطة الاتصال المحلية لديك على الفور. لا توجد رموز الاقتران، لا الاحتكاك.';

  @override
  String get uiecaa0a37 => 'لا حاجة للاقتران';

  @override
  String get ui3b47703b => 'شبكة Wi-Fi ونقطة اتصال محلية';

  @override
  String get ui91174e97 => 'أندرويد وويندوز';

  @override
  String get ui8da5a8b1 => 'إرسال أي شيء، غير مضغوط';

  @override
  String get uibe5273e7 =>
      'صور أولية ومقاطع فيديو بدقة 4K ومجلدات كاملة وأرشيفات كبيرة. كل شيء يصل متطابقًا بعض الشيء.';

  @override
  String get ui23b67f3b => 'أصلي 4K وRAW';

  @override
  String get ui8cd313dd => 'لا حدود للحجم';

  @override
  String get ui2d382b77 => 'الدلائل الكاملة';

  @override
  String get uic6706d3a => 'أقصى سرعة، صفر انحراف سحابة';

  @override
  String get ui8dca926a =>
      'يتم بث الملفات مباشرة من جهاز إلى جهاز بنطاق ترددي محلي كامل. لا شيء يمس الخادم السحابي.';

  @override
  String get uiad890318 => 'ما يصل إلى 100+ ميجا بايت / ثانية';

  @override
  String get ui9cc40c3b => 'تخزين سحابي صفر';

  @override
  String get uibc3af3b2 => 'يعمل دون اتصال';

  @override
  String get uidf37cdd1 => 'خاص بالتصميم';

  @override
  String get ui4b56bf67 =>
      'اتصال مباشر من نظير إلى نظير مع التحقق من التشفير. انتقالاتك لا تغادر غرفتك أبدًا.';

  @override
  String get uia7f835fc => 'تم التحقق من النهاية إلى النهاية';

  @override
  String get ui15661eb9 => '100% على الجهاز';

  @override
  String get ui4265a5f2 => 'رابط P2P مباشر';

  @override
  String get uie83ca5ee => 'ابدأ';

  @override
  String get ui65f50b6b => 'تشغيل قائمة التحقق من الإعداد';

  @override
  String get ui49e4f6f5 => 'الجودة الكاملة';

  @override
  String get ui9570ab7e => 'مباشر P2P';

  @override
  String get uid8afe88c => 'مشاركة السجل غير متاحة على الويب';

  @override
  String get ui6241dfc => 'خدمة السجل غير متوفرة';

  @override
  String get uic595853 => 'لا يوجد ملف سجل متاح حتى الآن';

  @override
  String get uid7ecab2a => 'ملف السجل فارغ';

  @override
  String get ui47971dfd => 'مسح السجل غير متاح على الويب';

  @override
  String get uid012157a => 'تم مسح السجلات';

  @override
  String get ui5bce1716 => 'تم إنشاء التصدير';

  @override
  String get ui2ffbfcdc => 'لا يمكن إنشاء التصدير';

  @override
  String get ui9c9a92a1 => 'تم حذف الحساب';

  @override
  String get ui644e46a1 => 'لا يمكن حذف الحساب';

  @override
  String get ui76a85421 => 'حذف الحساب';

  @override
  String get ui5a7b4d74 => 'تأكيد';

  @override
  String get uicfeba444 => 'اكتب حذف';

  @override
  String get ui7b5830fd => 'أدخل كلمة المرور الخاصة بك';

  @override
  String get uid8100383 => 'حذف نهائيا';

  @override
  String get ui40192f12 => 'الحساب والبيانات';

  @override
  String get ui68ed19b4 => 'منطقة الخطر';

  @override
  String get ui4cbbbdfc => 'طلب التصدير';

  @override
  String get uie87485d0 => 'التصدير جاهز';

  @override
  String get ui6964bb19 => 'تحميل';

  @override
  String get ui37cb16ff => 'سياسة الخصوصية';

  @override
  String get ui70ad7706 => 'التحقق من وجود تحديثات';

  @override
  String get uif6458364 => 'نسخ البريد الإلكتروني';

  @override
  String get ui88c6d8b5 => 'تسجيل الخروج';

  @override
  String get ui114b5092 => 'هل تريد تسجيل الخروج من Zap على هذا الجهاز؟';

  @override
  String get uicd17328e => 'الملف الشخصي';

  @override
  String get ui81f51acc => 'برنامج';

  @override
  String get ui58fd874f => 'التحويلات';

  @override
  String get ui9ea4ff9 => 'اتصال';

  @override
  String get ui31018b9f => 'مظهر';

  @override
  String get uida76db83 => 'الخصوصية والاكتشاف';

  @override
  String get uifb84c56c => 'الحساب والأمن';

  @override
  String get ui837a3d6 => 'الإعداد';

  @override
  String get ui18916907 => 'الدعم والمعلومات';

  @override
  String get uia0c93121 => 'الوصول إلى الصور والملفات';

  @override
  String get ui6a53f14d =>
      'اختر الملفات المراد إرسالها ومجلدًا للملفات المستلمة.';

  @override
  String get ui1684f7fd => 'إقران QR بالكاميرا';

  @override
  String get uibb8748ee => 'لإقران الأجهزة عن طريق مسح رموز QR.';

  @override
  String get uied8c0511 => 'إخطارات الخلفية';

  @override
  String get ui8693f92b => 'لتنبيهك عند انتهاء عمليات النقل في الخلفية.';

  @override
  String get ui363398db => 'لم يتم إنشاء أي تصدير حتى الآن';

  @override
  String get uiff45ebb4 => 'تم نسخ البريد الإلكتروني للدعم';

  @override
  String get uie90c6bba => 'أرسل ملفك الأول';

  @override
  String get ui829f4dad => 'إضافة صديق';

  @override
  String get ui3c004cbe => 'إعداد تنبيهات النقل';

  @override
  String get ui9978a05f => 'مسح رمز الاستجابة السريعة';

  @override
  String get ui547179c9 => 'قم بتوصيل جهاز استقبال QR';

  @override
  String get ui9eacf9c8 => 'تخصيص الملف الشخصي والصورة الرمزية';

  @override
  String get uibc3b88aa => 'متصل';

  @override
  String get ui31c91431 => 'عرض QR الخاص بي';

  @override
  String get ui27acf320 => 'الأجهزة';

  @override
  String get ui6c31e08c => 'تحرير الملف الشخصي';

  @override
  String uid479447a(String p0) {
    return 'إرسال رابط إعادة تعيين كلمة المرور إلى $p0؟';
  }

  @override
  String get ui54c6f521 => 'إرسال الرابط';

  @override
  String get ui38e640cf =>
      'تم إرسال البريد الإلكتروني لإعادة تعيين كلمة المرور';

  @override
  String get ui336da2ba => 'فشل إرسال البريد الإلكتروني لإعادة التعيين';

  @override
  String get ui54d2ca80 => 'بيانات الحساب والتصدير';

  @override
  String get uia4b2c4d7 => 'تصدير سجل النقل أو إدارة بيانات الحساب';

  @override
  String ui6d09e012(String p0) {
    return 'أرسل رابط إعادة تعيين كلمة المرور إلى $p0';
  }

  @override
  String get ui8a2b0259 => 'اختر اللغة';

  @override
  String get uif93c7238 => 'حدد الموضوع';

  @override
  String get ui4eaf7c92 => 'سمة';

  @override
  String get ui9a73db9b => 'لغة';

  @override
  String uid238c97c(String p0) {
    return 'الحالي: $p0';
  }

  @override
  String get uid1d5de63 => 'توجيه الاتصال';

  @override
  String get ui70ef668d => 'تم تحديث إعدادات التوجيه';

  @override
  String get uifc85b24a => 'تلقائي (مستحسن)';

  @override
  String get uicfe7e163 => 'يختار تلقائيًا أسرع طريق متاح.';

  @override
  String get ui22fab1fb => 'فرض الشبكة المحلية (LAN)';

  @override
  String get ui1569be44 => 'اتصالات مباشرة فقط. تم تعطيل مرحلات الإنترنت.';

  @override
  String get ui98651be4 => 'ترحيل الخصوصية (TURN فقط)';

  @override
  String get ui71aeb879 =>
      'فرض كل حركة المرور من خلال خوادم الترحيل. أقنعة IP الخاص بك.';

  @override
  String get uieaa9a274 => 'خوادم STUN/TURN المخصصة';

  @override
  String get ui71c0f1f0 => 'صاعقة:my-server.com:3478\n(واحد لكل سطر، اختياري)';

  @override
  String get ui61efb279 => 'حفظ التغييرات';

  @override
  String get ui7d7f936a => 'تلقائي (أفضل طريق)';

  @override
  String get uib66ebd5a => 'إعدادات الاتصال المتقدمة';

  @override
  String get ui2bf6e11a =>
      'لا يمكن تحديث إعدادات سطح المكتب. يرجى المحاولة مرة أخرى.';

  @override
  String get uidb418603 => 'سلوك سطح المكتب';

  @override
  String get ui3a50cdbd => 'عند إغلاق Zap';

  @override
  String get uibf2098b8 => 'ابدأ مع ويندوز';

  @override
  String get uic9d7cf4d => 'أضف Zap إلى قائمة \"إرسال إلى\" في Explorer';

  @override
  String get uia61983c1 => 'عمليات النقل المكتملة';

  @override
  String get uie72ef35f => 'إعلام على الملفات المكتملة';

  @override
  String get uic07e2bc4 => 'طلبات النقل';

  @override
  String get ui23d195e1 => 'تنبيه بشأن الملفات الواردة';

  @override
  String get uid40ba662 => 'المؤثرات الصوتية';

  @override
  String get ui9398a773 => 'العب إشارة عند انتهاء عمليات النقل أو فشلها';

  @override
  String get uiaf2641f5 => 'ردود الفعل اللمسية';

  @override
  String get uic21b5ad6 => 'الاهتزاز على الصنابير والنتائج';

  @override
  String get uiecb1db73 => 'ساعات هادئة وتجاوزات';

  @override
  String get ui442ba761 => 'جدولة وقت هادئ وتكوين تنبيهات لكل صديق';

  @override
  String get uib9d1cbf9 =>
      'البحث عن اسم المستخدم ورؤية البريد الإلكتروني والدعوات والمستخدمين المحظورين';

  @override
  String get uia2e83a6c => 'تكوين الأذونات والخيارات';

  @override
  String get uid3dc12ac => 'اتصل بالدعم';

  @override
  String get ui541948d9 => 'اقرأ التزاماتنا المتعلقة بالخصوصية';

  @override
  String get ui51325705 => 'الإبلاغ عن مشكلة';

  @override
  String get uie8f636f6 => 'إرسال السجلات أو ردود الفعل عبر البريد الإلكتروني';

  @override
  String get uid98ffb79 => 'حول Zap';

  @override
  String get uie0635379 => 'الإصدار والمعلومات القانونية';

  @override
  String get ui9ccbf986 => 'موقع الحفظ الافتراضي';

  @override
  String get uic4e2f181 => 'جارٍ التحميل…';

  @override
  String get ui254f60a5 => 'اختيار…';

  @override
  String get uia1de2fdd => 'تغيير';

  @override
  String get uie1eb1c2f => 'معالجة مكررة';

  @override
  String get uib10902e => 'العمل على الملفات الموجودة';

  @override
  String get ui509b7286 => 'القبول التلقائي من الأصدقاء';

  @override
  String get uieeb2e737 => 'تخطي مربع الحوار للأصدقاء الموثوق بهم';

  @override
  String get ui87c520ea => 'البيانات والتخزين';

  @override
  String get ui2f9e56fd => 'إجمالي التحويلات';

  @override
  String get ui8ff341c9 => 'تم إرسال البيانات';

  @override
  String get ui1ebf690 => 'تم استلام البيانات';

  @override
  String get uife7aeb98 => 'تم نقل إجمالي البيانات';

  @override
  String get uie54b24e9 => 'مسح تاريخ النقل';

  @override
  String get ui10a76e23 => 'مسح التاريخ؟';

  @override
  String get ui6cd71667 => 'سيؤدي هذا إلى حذف جميع سجلات سجل النقل نهائيًا.';

  @override
  String get ui4a57fc2 => 'واضح';

  @override
  String get uif77ba266 => 'تم مسح سجل النقل';

  @override
  String get uic737aba3 => 'لا يمكن أن يكون الاسم فارغًا';

  @override
  String get ui2247edc5 => 'تم تحديث الملف الشخصي';

  @override
  String get uia2efbfb7 => 'فشل في تحديث الملف الشخصي';

  @override
  String get ui4e167b8c => 'اسم العرض';

  @override
  String get uida35da87 => 'أدخل اسمك';

  @override
  String get ui319d40af => 'لا يمكن تغيير اسم المستخدم';

  @override
  String get ui7dbb062c => 'ربما تم أخذها. اختر آخر وحاول مرة أخرى.';

  @override
  String get ui9560812f => 'تغيير اسم المستخدم';

  @override
  String get ui4d2d5d68 => 'حفظ';

  @override
  String get uibe88f667 => 'إذن النظام وتفضيلات التنبيه داخل التطبيق';

  @override
  String get ui66fb0320 => 'تفضيلات التنبيه داخل التطبيق';

  @override
  String get uic663e65c =>
      'يتم حفظ رموز التبديل هذه على هذا الجهاز ولا تغير إلا ما يعرضه Zap.';

  @override
  String get uie1ff4a96 => 'طلبات النقل الواردة';

  @override
  String get ui87ace084 => 'يظهر تنبيهًا عندما يريد شخص ما أن يرسل لك ملفًا.';

  @override
  String get ui84605b6d => 'تقدم النقل';

  @override
  String get ui5d8a3798 => 'يعرض التحديثات أثناء عملية النقل.';

  @override
  String get ui970e09a8 => 'اكتمال النقل';

  @override
  String get uibd5cf30d => 'يظهر تنبيه نهائي عند انتهاء عملية النقل.';

  @override
  String get ui721abce4 => 'ساعات هادئة';

  @override
  String get ui9eedccd0 =>
      'منع كافة الإخطارات خلال هذه النافذة بالتوقيت المحلي.';

  @override
  String get uia5605bc0 => 'البداية (سم:مم)';

  @override
  String get uid596144d => 'النهاية (سمو: مم)';

  @override
  String get uic08934ed => 'ساعات هادئة واضحة';

  @override
  String get uia61b1804 => 'نافذة الحفظ';

  @override
  String get ui79d57a06 => 'التجاوزات المتقدمة';

  @override
  String get uiea0dd92d => 'تمكين تجاوزات التفضيلات لكل صديق أو لكل جهاز.';

  @override
  String get ui2eed3132 => 'إعدادات خاصة لكل صديق';

  @override
  String get ui99605347 =>
      'السماح بقواعد تجاوز الإشعارات على مستوى جهة الاتصال.';

  @override
  String get ui25d3a27d => 'إدارة قواعد الأصدقاء';

  @override
  String ui8d39bbdf(String p0) {
    return 'تم تكوين $p0';
  }

  @override
  String get ui5c7cd9d8 => 'التجاوزات لكل جهاز';

  @override
  String get ui3e9afb6a => 'السماح بقواعد الإشعارات الخاصة بالجهاز المستهدف.';

  @override
  String get ui97aa1d3 => 'إدارة قواعد الجهاز';

  @override
  String get ui760aaee6 => 'تم تمكين الإخطارات';

  @override
  String get ui43bcacf1 =>
      'الإخطارات لا تزال متوقفة. يمكنك تمكينها لاحقًا في إعدادات النظام.';

  @override
  String get uif66eef1d => 'لا يمكن حفظ تفضيلات الإخطار';

  @override
  String get uid5487daf => 'قواعد إعلام الأصدقاء';

  @override
  String get uif998f5a9 => 'قواعد إعلام الجهاز';

  @override
  String get ui340586f3 => 'الطلبات';

  @override
  String get uieb58d4c7 => 'انتهاء';

  @override
  String get uifff00206 =>
      'التحكم في اكتشاف اسم المستخدم والبريد الإلكتروني والطلبات والحظر';

  @override
  String get uiedfc4af6 => 'لم يتم تعيين اسم مستخدم';

  @override
  String get uia9ac1cbb => 'ابحث عني عن طريق اسم المستخدم';

  @override
  String get uia70e3092 =>
      'يمكن للأشخاص العثور على حسابك عن طريق بادئة اسم المستخدم. هذا لا يغير رؤية البحث في البريد الإلكتروني.';

  @override
  String get ui1ac70285 => 'قبول طلبات الصداقة الجديدة';

  @override
  String get ui432b5f5c =>
      'قم بإيقاف تشغيل هذا لإيقاف طلبات البحث عن الأشخاص وطلبات QR الجديدة.';

  @override
  String get ui21e3bb05 => 'إظهار حالتي على الإنترنت';

  @override
  String get ui9e3aa962 =>
      'قم بإيقاف تشغيل هذا لتظهر للأصدقاء في وضع عدم الاتصال أثناء استخدام Zap.';

  @override
  String get ui987c7d5f => 'إلغاء الحظر';

  @override
  String get ui1ed50feb => 'جميع الملفات';

  @override
  String get ui277ef7e2 => 'هل تريد تجاهل الملفات المحددة؟';

  @override
  String get uifbcf46f0 =>
      'لديك دفعة نقل جاهزة. ستؤدي المغادرة الآن إلى إزالة الملفات المحددة.';

  @override
  String get ui1e706c21 => 'تجاهل';

  @override
  String get uid233d38c => 'استمر في التحرير';

  @override
  String get ui4dce18e => 'حدد الملفات';

  @override
  String get ui17ec53cb => 'الصور';

  @override
  String get ui63609fed => 'فيديوهات';

  @override
  String get ui88971439 => 'صوتي';

  @override
  String get ui8fcacbf2 => 'المستندات';

  @override
  String get ui542fed8a => 'المجلدات';

  @override
  String uifee74d6e(String p0, String p1) {
    return 'تم تحديد $p0 - إجمالي $p1';
  }

  @override
  String get uib27e438d => 'اختر الملفات أولاً، ثم اختر هدفًا.';

  @override
  String get uie71d1b30 => 'ملفات';

  @override
  String get uia6478e7c => 'مقاس';

  @override
  String get ui7914d749 => 'مُقدَّر';

  @override
  String get ui48d3f4c1 => 'أسرع على نفس شبكة Wi-Fi، وأبطأ عبر الإنترنت.';

  @override
  String get uif99fb30d => 'إزالة الملفات غير الصالحة';

  @override
  String get ui7c773c02 => 'لم يتم تحديد أي ملفات';

  @override
  String get uib1bca6e => 'أضف ملفات أو مجلدًا لإنشاء دفعة نقل.';

  @override
  String get uife07306 => 'اسم';

  @override
  String get uid155d06d => 'النوع';

  @override
  String get uieb66e456 => 'طريق';

  @override
  String get ui8dd31791 => 'منتهي';

  @override
  String get uib7b36609 => 'اختر الهدف';

  @override
  String get uidd45c7bb => 'إضافة ملفات';

  @override
  String get uiee6f9829 => 'قم بمسح رمز الاستجابة السريعة بدلاً من ذلك';

  @override
  String get uiee58d1e6 => 'ملف غير صالح';

  @override
  String get uic554a193 => 'حجم الملف غير صالح.';

  @override
  String get uif1892a1a => 'الملف كبير جدًا';

  @override
  String ui3ee793bb(String p0) {
    return 'الحد الأقصى للحجم هو $p0 جيجابايت.';
  }

  @override
  String get ui625e6b4b => 'لا يمكن الإرسال من هذا الجهاز';

  @override
  String get ui15fdc3ba =>
      'لا يستطيع هذا الجهاز إنشاء اتصالات مباشرة. حدّث Zap أو أرسل من جهاز آخر.';

  @override
  String get uia7785792 => 'مطلوب صديق';

  @override
  String get uif572bb6b => 'يمكنك فقط إرسال الملفات إلى الأصدقاء.';

  @override
  String get ui1ad8fd82 => 'الدفعة كبيرة جدًا';

  @override
  String uif1a39bc(String p0) {
    return 'الحجم الإجمالي يتجاوز $p0 غيغابايت.';
  }

  @override
  String get uiad344b0c => 'يظهر الصديق في وضع عدم الاتصال';

  @override
  String ui6683a89c(String p0) {
    return 'يظهر $p0 في وضع عدم الاتصال. إرسال الطلب على أي حال؟';
  }

  @override
  String get ui95b82514 => 'إرسال على أي حال';

  @override
  String get ui81d492e6 => 'تم الوصول إلى الحد الأقصى للسعر';

  @override
  String ui2bdd8816(String p0, String p1, String p2) {
    return 'يمكنك إرسال ما يصل إلى طلب (طلبات) $p0 لكل $p1 إلى نفس المستلم. حاول مرة أخرى في $p2.';
  }

  @override
  String ui4ef954ed(String p0) {
    return 'عمليات نقل $p0 في قائمة الانتظار';
  }

  @override
  String get ui6fb649ee => 'تعذر بدء النقل. يرجى إعادة المحاولة.';

  @override
  String get uie3cc5c0a => 'تمت الإزالة من قائمة الانتظار';

  @override
  String get uifc966021 => 'الجهاز غير جاهز';

  @override
  String get uiae9f3da4 => 'الرجاء المحاولة مرة أخرى في لحظة.';

  @override
  String get ui9021f278 => 'في انتظار اتصال المرسل…';

  @override
  String get ui92243173 => 'تم قبول النقل';

  @override
  String get ui6c1f346c => 'تمت معالجة الطلب بالفعل';

  @override
  String get ui4896335f => 'جهاز آخر قبله أو رفضه.';

  @override
  String get ui14d643a6 => 'فشل القبول';

  @override
  String get uiae4bc148 => 'افتح Zap وحاول القبول مرة أخرى بعد قليل.';

  @override
  String get ui9b539395 => 'اكتمل النقل.';

  @override
  String get ui7c1c51d0 => 'أوقف المرسل عملية النقل.';

  @override
  String get ui878b22e0 => 'انتهت مهلة تحديثات التقدم أثناء انتظار المرسل.';

  @override
  String get uicdb373ba => 'تم رفض الإذن أثناء قراءة تقدم المرسل.';

  @override
  String get ui7128e835 => 'لا يمكن قراءة تقدم المرسل.';

  @override
  String ui8abd0241(String p0) {
    return 'الاستلام من $p0';
  }

  @override
  String get ui38a50b10 => 'استخدام إعدادات الاستلام الافتراضية المحفوظة.';

  @override
  String get ui1aeb17a2 => 'الملفات الواردة';

  @override
  String get uiaf565765 => 'ملف وارد';

  @override
  String get ui708f6d67 => 'لا توجد مساحة تخزين كافية';

  @override
  String get ui9a8f1dc1 => 'اختر مجلدًا آخر وحاول مرة أخرى.';

  @override
  String get ui7b9999aa => 'اضغط على \"إعادة المحاولة\" لمواصلة الإرسال.';

  @override
  String get uie8a961bd => 'الملفات الأصلية لم تعد متوفرة.';

  @override
  String get ui18c6da5f => 'تمت إزالة الملفات المفقودة من إعادة المحاولة هذه.';

  @override
  String get ui8036af59 => 'أعد المحاولة';

  @override
  String get ui34a5f472 => 'في انتظار القبول…';

  @override
  String get uif5910557 => 'أرسل مرة أخرى';

  @override
  String get ui8d95e2ad => 'أعد محاولة الدفعة';

  @override
  String get uia884d27c => 'فشل طلب النقل';

  @override
  String get ui3688ca7f => 'اضغط على إلغاء للتوقف';

  @override
  String get ui6437cb8b => 'أعد محاولة الاتصال';

  @override
  String get uie182a7a6 => 'الاتصال المباشر مفتوح.';

  @override
  String get ui5bfa2ae0 => 'أكد المستلم أنه تم حفظ الملف.';

  @override
  String ui93faae63(String p0) {
    return 'تم الإلغاء بواسطة $p0.';
  }

  @override
  String get ui7cbb7401 => 'تم إلغاء النقل.';

  @override
  String get ui9b839d1 => 'تم رفض الإذن أثناء التحقق من حالة الطلب.';

  @override
  String get ui1bae747e => 'طلب النقل لم يعد متاحا';

  @override
  String get ui61753079 => 'لم يقبل المستلم النقل.';

  @override
  String get ui3434c2ff => 'لم يقبل الصديق النقل.';

  @override
  String get ui3e21cc4b => 'لم يقبل الصديق النقل';

  @override
  String get uia9b0c64 => 'تم الإلغاء بواسطتك.';

  @override
  String get uidc1b10a2 => 'تم الإلغاء بواسطتك';

  @override
  String get ui35eb80b5 => 'تم إلغاء النقل';

  @override
  String get uif93b3e8e => 'انتهت مهلة الاتصال. يرجى إعادة المحاولة.';

  @override
  String get uidf515d7 => 'هل تريد إلغاء النقل؟';

  @override
  String uib454ab75(String p0) {
    return 'سيؤدي هذا إلى إيقاف $p0 وإنهاء الجلسة الحالية.';
  }

  @override
  String get ui8228f82b => 'استمر في النقل';

  @override
  String get ui5f355512 => 'إلغاء النقل';

  @override
  String get ui6d23bbbc => 'جارٍ إيقاف النقل…';

  @override
  String get uib6e11c0e => 'تم استلام الملف';

  @override
  String get ui538b10e9 => 'فتح';

  @override
  String get ui63890d31 => 'عرض في المجلد';

  @override
  String get uia130993f => 'هناك عملية نقل أخرى قيد التقدم';

  @override
  String get ui17da6d71 => 'قم بإنهاء عملية النقل الحالية، ثم حاول مرة أخرى.';

  @override
  String ui10380094(String p0) {
    return 'الجلسة الحالية: $p0';
  }

  @override
  String get ui3f5decad => 'الملف المحذوف والتاريخ';

  @override
  String get uifd4a0565 => 'تمت إزالته من التاريخ';

  @override
  String get uia8594442 => 'الملف لم يعد متوفرا';

  @override
  String get uibd78d3a1 => 'الفتح غير متوفر على هذه المنصة';

  @override
  String get ui7607c754 => 'الكشف غير متوفر على هذا النظام الأساسي';

  @override
  String uie369b5f1(String p0) {
    return 'تمت إعادة توصيل الجهاز \"$p0\". جارٍ استئناف عملية النقل الفاشلة…';
  }

  @override
  String ui9dd9e17a(String p0) {
    return 'الصديق \"$p0\" متصل بالإنترنت. جارٍ استئناف عملية النقل الفاشلة…';
  }

  @override
  String get ui9ed8952 => 'الملفات المحددة لم تعد متوفرة';

  @override
  String uic2540667(String p0) {
    return 'تم إعداد ملفات $p0 لإعادة إرسالها';
  }

  @override
  String get uifed724f6 => 'الملف جاهز. اختر هدفًا لإرساله.';

  @override
  String get uiba26331a => 'الدفعة لم تعد متوفرة';

  @override
  String get uic658d87d => 'الملفات لم تعد متوفرة';

  @override
  String ui56056156(String p0) {
    return 'جارٍ الإرسال إلى $p0 مرة أخرى...';
  }

  @override
  String ui9a89f696(String p0) {
    return 'ملفات $p0';
  }

  @override
  String get uia2a24532 => 'تفاصيل الملف والنقل';

  @override
  String get uic6ad2d39 => 'معلومات الملف';

  @override
  String get ui84aecf35 => 'الحالة على القرص';

  @override
  String get ui789c166c => 'متوفر محليا';

  @override
  String get ui21b18e23 => 'ليس على الجهاز';

  @override
  String get uifd6a4df1 => 'مسار التخزين';

  @override
  String get ui8f1204 => 'نقل المعلومات';

  @override
  String get ui61fefc0a => 'اتجاه';

  @override
  String get ui1e9b3a8b => 'الملف المرسل';

  @override
  String get uifb1b510 => 'تم استلام الملف';

  @override
  String get ui3d8e8284 => 'الخصم';

  @override
  String get ui282db3b3 => 'اكتمل في';

  @override
  String get ui6ed44af3 => 'طريق النقل';

  @override
  String get uic2fe21db => 'حماية';

  @override
  String get ui5a874e8 => 'مشفرة من طرف إلى طرف';

  @override
  String get uic01ba290 => 'اتصال قياسي';

  @override
  String get uibd385078 => 'تم النسخ إلى الحافظة';

  @override
  String get uiaf6bd13a => 'استئناف تلقائي عند إعادة الاتصال';

  @override
  String get ui53557dd =>
      'يبدأ النقل تلقائيًا عندما يكون النظير متصلاً بالإنترنت';

  @override
  String get ui210d68ec => 'إيصال المشاركة';

  @override
  String get ui2514b55c => 'إعادة إرسال الملف';

  @override
  String get ui74b93237 => 'تم تصدير الإيصال بنجاح';

  @override
  String get ui2094b3ad => 'لا يمكن تصدير الدليل';

  @override
  String get ui500bcacd => 'مسار الملف غير صالح';

  @override
  String get ui1acb7a85 => 'لا يمكن فتح الملف';

  @override
  String get ui8d6d2c2f => 'فشل في فتح الملف';

  @override
  String get ui59caa9be => 'لا يمكن مشاركة الملف';

  @override
  String get ui3e890e04 => 'فتح في…';

  @override
  String get ui4f856dd8 => 'مشاركة';

  @override
  String get uiec24245 => 'تفاصيل';

  @override
  String get uie3e47f => 'الملف لم يعد موجودا على القرص';

  @override
  String get uiff50eb3 => 'المعاينة غير مدعومة لهذا النوع من الملفات';

  @override
  String get ui7beee351 => 'حذف الملفات';

  @override
  String ui91b42fd0(String p0) {
    return 'سيتم حذف عمليات النقل المحددة $p0 نهائيًا من هذا الجهاز وإزالتها من السجل.';
  }

  @override
  String get ui5797ea6a => 'حذف';

  @override
  String get uie7409664 => 'لا يوجد تحويلات بعد';

  @override
  String get uie7ed6381 =>
      'ستظهر هنا عمليات النقل المكتملة والفاشلة والمنتهية والملغاة حتى تتمكن من إعادة فتحها وإعادة إرسالها واستعادتها بسرعة.';

  @override
  String get ui3f5279c5 => 'بيانات';

  @override
  String get ui9c85df05 => 'افتح الملف';

  @override
  String get ui136a35ae => 'عرض التفاصيل';

  @override
  String get uib26d54ce => 'حدد / الإجراء المجمع';

  @override
  String get ui5f9ef9c3 => 'إزالة من التاريخ';

  @override
  String get uicc200e59 => 'مجهول';

  @override
  String get uif333e253 => 'مشفرة';

  @override
  String get ui7d96597f => 'السجل';

  @override
  String uic25fc0d8(String p0, String p1, String p2) {
    return 'عمليات نقل $p0 • تم إرسال $p1 • حجم $p2';
  }

  @override
  String get ui3813826e => 'مسح التاريخ';

  @override
  String get uic8612678 => 'حذف الملف';

  @override
  String uiea033631(String p0) {
    return 'سيتم حذف \"$p0\" نهائيًا من هذا الجهاز وإزالته من السجل.';
  }

  @override
  String get uid485938d => 'افتح ب…';

  @override
  String get ui1236df3e => 'مشاركة الملف';

  @override
  String get ui38781f66 => 'إعادة إرسال الدفعة';

  @override
  String get ui121c8c1e => 'إعادة الإرسال';

  @override
  String get ui5d8d5261 => 'تم قبول الجهاز الموثوق به تلقائيًا';

  @override
  String uid2ed9494(String p0) {
    return 'الحفظ في $p0';
  }

  @override
  String uiddec938b(String p0) {
    return 'جارٍ تنزيل $p0...';
  }

  @override
  String get ui7348bc60 => 'تحضير الجهاز المحدد للاستقبال تلقائيا.';

  @override
  String get ui1c278f46 => 'أكد الجهاز المستلم أنه تم حفظ الملف.';

  @override
  String get uibf2605b5 => 'لم يتم توصيل الجهاز المستلم في الوقت المناسب.';

  @override
  String get ui7ecf7d6a => 'انتهت مهلة الاتصال';

  @override
  String get ui9d6aad16 => 'تحقق من شبكتك وحاول مرة أخرى.';

  @override
  String get ui57610f00 => 'فشل إلغاء النقل';

  @override
  String get ui7a27ff7d => 'رمز المسح';

  @override
  String get ui912a6556 => 'أدخل الرمز';

  @override
  String get ui5d7875 => 'رمز الاتصال أو الرابط';

  @override
  String get uidb89a899 => 'اتصال';

  @override
  String ui69e2109a(String p0) {
    return 'الإرسال إلى $p0';
  }

  @override
  String get ui213e90fa => 'حاول ثانية';

  @override
  String get ui14f08730 => 'الكود اليدوي';

  @override
  String get ui87f62cb7 => 'جارٍ التحقق…';

  @override
  String get uicc19f4c0 => 'الكود الخاص بي';

  @override
  String get ui9662f8e6 => 'تم نسخ الرابط إلى الحافظة';

  @override
  String get uia15f37e4 => 'انسخ رابط الاتصال';

  @override
  String get ui8aa23e3f => 'إخفاء التفاصيل';

  @override
  String get uidc152062 => 'إظهار التفاصيل';

  @override
  String get ui81adfaaa => 'تم نسخ رمز الاتصال';

  @override
  String get ui26237259 => 'يجب أن يبدأ رمز الاتصال بـ \"Zap://connect\"';

  @override
  String get uia726bd10 => 'تنسيق رمز الاتصال غير صالح';

  @override
  String get uid1dcc966 => 'رمز الاتصال يفتقد المعلومات المطلوبة';

  @override
  String get ui1db070cf =>
      'رمز الاتصال يفتقد معلومات المستخدم. يرجى لصق الرابط الكامل.';

  @override
  String uifeb00abc(String p0) {
    return 'جارٍ الاتصال بـ $p0...';
  }

  @override
  String get uidfbac333 => 'الجهاز لم يسجل بعد حاول مرة أخرى بعد قليل.';

  @override
  String get ui91379574 => 'يجب عليك تسجيل الدخول للاتصال';

  @override
  String get ui70048249 => 'فشلت معالجة رمز الاتصال';

  @override
  String get uic5358468 => 'مسح رمز الاستجابة السريعة';

  @override
  String get uida059c79 => 'قم بتوجيه الكاميرا إلى رمز الاستجابة السريعة Zap';

  @override
  String ui330fe8a5(String p0) {
    return 'إرسال إلى $p0؟';
  }

  @override
  String get ui86b3c8a8 =>
      'تحقق من الاسم الموجود على الجهاز الآخر قبل الإرسال.';

  @override
  String get ui65293d55 => 'اتصال يدوي';

  @override
  String get uia16fe8e4 =>
      'مسح QR غير متوفر على هذا النظام الأساسي. الرجاء إدخال رمز الاتصال يدويًا:';

  @override
  String get uicbc2fe2 => 'رمز الاتصال';

  @override
  String get uief97074d => 'Zap://connect?id=...';

  @override
  String get ui659f8cca => 'إذن الكاميرا مطلوب';

  @override
  String get uid014e1bd =>
      'تم حظر الوصول إلى الكاميرا في إعدادات النظام. افتح الإعدادات لتمكينه، أو أدخل رمز الاتصال يدويًا.';

  @override
  String get uic55522fc =>
      'هناك حاجة إلى الوصول إلى الكاميرا لمسح رموز QR. افتح الإعدادات لتمكينه، أو أدخل رمز الاتصال يدويًا.';

  @override
  String get ui1336b4d6 => 'افتح الإعدادات';

  @override
  String get ui34462 => 'أدخل يدويا';

  @override
  String get uif96641ba => 'الرجاء تحديد الملفات لمشاركتها أولا';

  @override
  String get ui79b86482 => 'حدد الجهاز القريب';

  @override
  String get ui14c7dcec => 'تم تسجيل الدخول باستخدام حسابك';

  @override
  String ui5f6451c1(String p0) {
    return 'جهاز $p0';
  }

  @override
  String get uiad97af38 => 'في انتظار الاتصال النشط.';

  @override
  String get uidb6dc985 => 'تم إلغاء الدفعة من قبل المستخدم.';

  @override
  String ui24e3c7be(String p0) {
    return 'تم تخطي الملف غير القابل للقراءة: $p0';
  }

  @override
  String get uif5dcb0bb => 'اختر صديقًا';

  @override
  String get ui6d441aba => 'الاتصال المحلي غير متوفر';

  @override
  String get ui9620257b =>
      'اختر جهازًا قريبًا على نفس شبكة Wi-Fi أو نقطة الاتصال، أو اختر الإنترنت.';

  @override
  String ui6e664a47(String p0) {
    return 'لم يتم العثور على المستخدم الذي لديه بريد إلكتروني $p0';
  }

  @override
  String get ui567eaecc => 'تم رفض النقل من قبل المستلم.';

  @override
  String get ui5717ee8e => 'تم قبول الطلب وهو يفتقد الجهاز المستهدف.';

  @override
  String get ui28765aea => 'لا يوجد رد من المتلقي.';

  @override
  String get uie1be7ddb => 'المجلدات غير مدعومة هنا';

  @override
  String get uia55cd584 =>
      'انتقاء المجلدات متاح على إصدارات الأجهزة المحمولة وسطح المكتب.';

  @override
  String get ui52b8bfaa => 'المجلد فارغ';

  @override
  String get uiaa3f8ce0 => 'اختر مجلدًا يحتوي على ملفات لمشاركتها.';

  @override
  String get ui58742b43 => 'تمت إضافة المجلد';

  @override
  String uiec8c7db2(String p0, String p1) {
    return 'تمت إضافة $p0 ملفات من $p1.';
  }

  @override
  String uicc0eb1a(String p0) {
    return 'تم تخطي $p0 ملفات مكررة';
  }

  @override
  String get ui835808fb => 'بدأ النقل';

  @override
  String ui856d5122(String p0, String p1) {
    return '$p0 ملفات في قائمة الانتظار لـ $p1.';
  }

  @override
  String get ui300cf4c9 =>
      'وصّل الجهازين بنفس شبكة Wi-Fi أو نقطة الاتصال، أو اختر الإنترنت.';

  @override
  String get uibdb86db1 => 'اختر الملفات أولاً';

  @override
  String get ui1d90bf8e => 'اختر ملفًا واحدًا أو أكثر قبل تحديد الهدف.';

  @override
  String get ui894da8a3 => 'يجب عليك تسجيل الدخول لإرسال الملفات';

  @override
  String get uiee3b7825 => 'إعادة الإرسال الأخيرة غير متاحة هنا';

  @override
  String get ui7898aac4 => 'استخدم المنتقي العادي لاختيار الملفات في المتصفح.';

  @override
  String get uie6036a04 => 'الملف الأخير لم يعد متاحا';

  @override
  String ui4757389d(String p0) {
    return 'اختر ملفًا آخر لإرساله إلى $p0.';
  }

  @override
  String get uie70470ef =>
      'اختر جهازًا على نفس شبكة Wi-Fi أو نقطة الاتصال، أو استخدم الإنترنت.';

  @override
  String get ui8aca607b => 'تم قبوله على هذا الجهاز.';

  @override
  String get uid365c52f => 'في انتظار الاتصال…';

  @override
  String get uia83cf3e4 => 'تسجيل الدخول مطلوب';

  @override
  String get uifc27d663 => 'الرجاء تسجيل الدخول قبل إرسال الملفات.';

  @override
  String get ui141b4d41 => 'قم بالتحقق من بريدك الإلكتروني أولاً';

  @override
  String get ui82ed0536 =>
      'تحقق من صندوق الوارد الخاص بك، وتحقق من حسابك، ثم أعد المحاولة.';

  @override
  String get uic66ecba3 =>
      'تم الإخلاء: تم الوصول إلى الحد الأقصى لعمليات النقل عن بعد النشطة.';

  @override
  String get ui9710b1e6 => 'نقل طرد';

  @override
  String ui222d636a(String p0) {
    return 'تم الوصول إلى الحد الأقصى لعمليات النقل عن بعد النشطة $p0. تم إلغاء أقدم عملية نقل.';
  }

  @override
  String get uia20e7220 => 'طلب ملف وارد';

  @override
  String get ui9396bdf6 => 'الحفظ في المجلد المحدد.';

  @override
  String uif03a7352(String p0) {
    return 'سيؤدي هذا إلى إيقاف $p0 وإزالة الاتصال الحالي.';
  }

  @override
  String get ui7a1a59cc => 'أرسل إلى';

  @override
  String get ui792e2160 => 'اختر مستلمًا، ثم حدد الملفات.';

  @override
  String ui31d6d95d(String p0) {
    return 'اختر مستلمًا لـ $p0.';
  }

  @override
  String get uic627bfbe => 'تغيير الملفات';

  @override
  String get ui95bc003f => 'البحث عن المستلمين';

  @override
  String get ui301a1bca => 'قريب';

  @override
  String get ui17b9f9c => 'أجهزتي';

  @override
  String get ui2db80312 => 'استقبال الواي فاي المباشر غير متاح';

  @override
  String get uif71092f2 =>
      'تعذر على هذا الجهاز بدء تشغيل خادم النقل المحلي الخاص به، لذا لا يمكن للأجهزة الأخرى الإرسال إليه عبر Wi-Fi مباشرةً. لا تزال عمليات النقل عبر الإنترنت تعمل.';

  @override
  String get uid740be84 => 'الطريق: مقبس LAN';

  @override
  String get ui44cad7a6 => 'تم الحفظ على هذا الجهاز عبر الشبكة المحلية (LAN).';

  @override
  String get uif9663874 => 'تم التخطي لأن الملف موجود بالفعل.';

  @override
  String get ui2b5d3fd5 =>
      'تم الحفظ على جهاز المستلم عبر الشبكة المحلية (LAN).';

  @override
  String ui32ab404a(String p0) {
    return 'فشل نقل الشبكة المحلية: $p0';
  }

  @override
  String ui927195cc(String p0) {
    return 'الطريق: مقبس LAN | $p0';
  }

  @override
  String uif0a4409(String p0, String p1) {
    return 'الطريق: مقبس LAN | $p0 | $p1';
  }

  @override
  String get ui9dadb872 => 'الطريق: مواطن قريب';

  @override
  String get ui5e6f1bf1 => 'تم الحفظ على هذا الجهاز عبر موقع محلي قريب.';

  @override
  String get ui2a951d42 => 'ملف قريب وارد';

  @override
  String get ui48eddaf4 => 'رفض المستلم عملية النقل المحلية القريبة.';

  @override
  String get ui69cd4420 =>
      'قم بتسجيل الدخول مرة أخرى لاستخدام الأجهزة المجاورة.';

  @override
  String get ui54878ff8 =>
      'يحتاج الجهاز المجاور إلى هذا الجهاز لإنهاء التسجيل.';

  @override
  String get uif36a7f67 => 'قريب لا يمكن أن تبدأ. يرجى المحاولة مرة أخرى.';

  @override
  String uic06fb671(String p0) {
    return 'مرئي بالقرب من $p0';
  }

  @override
  String uib026ff84(String p0) {
    return 'قريب لا يمكن أن تبدأ. $p0';
  }

  @override
  String get uif0447a17 =>
      'اتصل بنفس شبكة Wi-Fi أو نقطة الاتصال لاستخدام Local Share.';

  @override
  String get uic52d5021 => 'القريبة جاهزة.';

  @override
  String get ui3b79aa8 => 'تم الإلغاء من قبل المتلقي.';

  @override
  String get ui1a22b397 =>
      'انقر فوق \"إعادة المحاولة\" للمتابعة على نفس الشبكة المحلية.';

  @override
  String get ui584b2813 => 'التحقق من الجهاز القريب';

  @override
  String get uie526e4a9 => 'تطابقات الكود';

  @override
  String get uiaef49b77 => 'انتهت صلاحية الجلسة القريبة';

  @override
  String get ui1172895a => 'افتح المشاركة القريبة وحاول مرة أخرى.';

  @override
  String get uibff05de0 => 'قريب غير متوفر';

  @override
  String get ui7dd1497a => 'تم رفض النقل القريب';

  @override
  String get uic48aaa77 => 'هل تريد إلغاء النقل؟';

  @override
  String get ui76e862a => 'استمر';

  @override
  String get ui8f6e8163 => 'فشل النقل';

  @override
  String get ui8e848f3 => 'لا يمكن قراءة الملف المحدد في هذه الجلسة.';

  @override
  String get ui993a9730 => 'لان';

  @override
  String get ui7bfbbbbc => 'مباشر';

  @override
  String get uibeea5c62 => 'ترحيل';

  @override
  String get uic0cc603d => 'متوازن';

  @override
  String get uie7f50dc1 => 'الشبكة المحلية الأمثل';

  @override
  String get ui55e92233 => 'التتابع الأمثل';

  @override
  String get uibecb56cc => 'راجع عملية النقل على هذا الجهاز للمتابعة.';

  @override
  String get ui8061cac0 => 'نقل وارد';

  @override
  String ui66888157(String p0) {
    return '$p0 جاهز للمراجعة.';
  }

  @override
  String get uieaf9dad1 => 'اتصالات مباشرة فقط';

  @override
  String get uia966d0f0 =>
      'خوادم الترحيل غير قابلة للوصول الآن. ستستخدم عمليات النقل اتصالات مباشرة وقد تفشل على الشبكات الصارمة.';

  @override
  String uid66e00f2(String p0) {
    return 'الإجراء المطلوب: مراجعة $p0';
  }

  @override
  String ui75655f13(String p0) {
    return 'يريد $p0 إرسال ملف إليك';
  }

  @override
  String get ui7f9bd4c => 'تعذّر استلام هذا الملف';

  @override
  String get uia62c1875 => 'تعذّر إرسال هذا الملف';

  @override
  String get uia4392345 => 'جارٍ الاستلام';

  @override
  String get ui83fd00e9 => 'جارٍ الإرسال';

  @override
  String get uie84a8faf => 'تم التسليم';

  @override
  String get uiffb5b7dd => 'في انتظار حفظ المستلم للملف';

  @override
  String get ui4d2c3701 => 'ينبّهك عندما يريد أحد إرسال ملفات إليك';

  @override
  String get ui5be345b4 => 'يعرض الملفات أثناء إرسالها أو استلامها';

  @override
  String get ui1d2c3b8b => 'عمليات النقل المنتهية';

  @override
  String get uif92c11a3 => 'يخبرك عند انتهاء النقل أو فشله';

  @override
  String get uiae17e2d0 => 'تحديثات النقل المباشرة';

  @override
  String get ui9d70a4 =>
      'يعرض عمليات النقل الجارية كتحديث مباشر في شريط الحالة';

  @override
  String get ui4f5a851d => 'النقل في الخلفية';

  @override
  String get ui8cc7feb0 => 'يواصل عمليات النقل أثناء عمل Zap في الخلفية';

  @override
  String get ui682e977 => 'تحديثات أخرى';

  @override
  String get uid5e1cfac => 'إشعارات أخرى من Zap';

  @override
  String get ui3ecdc898 => 'النقل قيد التقدّم';

  @override
  String get uid63ab2d5 => 'يستمر النقل في الخلفية';

  @override
  String get ui9ddc09b => 'تم الحفظ على هذا الجهاز';

  @override
  String get uib3eed218 => 'تم الحفظ على جهاز المستلم';

  @override
  String get ui7d00138b => 'النقل نشط على هذا الجهاز';

  @override
  String get uie51a102 => 'نقل نشط إلى المستلم';

  @override
  String get ui8877d311 => 'افتح Zap لعرض هذا التحديث';

  @override
  String ui76965f17(String p0, String p1) {
    return '$p0 يريد أن يرسل لك \"$p1\"';
  }

  @override
  String get ui2ac7a3f9 => 'تستعد لاستقبال';

  @override
  String get uif74cf0e => 'جارٍ تحضير النقل';

  @override
  String get uic9854ac => 'تم رفض النقل';

  @override
  String get uidb2a1cea => 'فشل قبول النقل';

  @override
  String get uif7b0257e => 'فشل رفض النقل';

  @override
  String get ui4f748fdf => 'طلب النقل';

  @override
  String get ui183bdd3 => 'افتح Zap لمواصلة قبول هذا النقل.';

  @override
  String get ui85d95242 => 'افتح Zap لإنهاء رفض هذا الطلب.';

  @override
  String get uicc29904e =>
      'لا يمكن فتح التطبيق في الوقت المناسب. يرجى محاولة المشاركة مرة أخرى.';

  @override
  String get uic5e1f8b =>
      'شبكة Wi-Fi المباشرة غير متاحة — باستخدام طريق الإنترنت';

  @override
  String get ui126befb6 => 'آلي';

  @override
  String get ui8570d5 => 'القوة المباشرة';

  @override
  String get uid8ab261d => 'تتابع القوة';

  @override
  String get ui7a9b0017 => 'احتفظ بكليهما';

  @override
  String get ui60d134c0 => 'استبدال الموجودة';

  @override
  String get ui75072687 => 'تخطي التكرارات';

  @override
  String get ui3d54363b => 'اتصال مصادق جاهز.';

  @override
  String get uie030dc74 => 'انتهت مهلة التحقيق.';

  @override
  String get ui9dd9ee2a => 'فشل تحميل LAN بعد بدء النقل';

  @override
  String get ui28b223a8 => 'محلي';

  @override
  String get uida0f373 => 'بعيد';

  @override
  String get ui96668938 => 'يفضل الاتصال المحلي، وإلا استخدم الإنترنت.';

  @override
  String get ui328845a1 =>
      'استخدم نفس شبكة Wi-Fi أو نقطة الاتصال. لا يوجد احتياطي الإنترنت.';

  @override
  String get ui2ea7ce3d => 'استخدم اتصال الإنترنت للوصول إلى جهاز آخر.';

  @override
  String ui9cbdb4d(String p0, String p1) {
    return 'فشل إرسال \"$p0\" إلى $p1';
  }

  @override
  String ui77b9c131(String p0, String p1) {
    return 'فشل تلقي \"$p0\" من $p1';
  }

  @override
  String get ui3352afdc => 'قيد الانتظار';

  @override
  String get ui383a8dc6 => 'في انتظار القبول';

  @override
  String get ui41d09a60 => 'مقبول';

  @override
  String get ui30e84ec7 => 'الاتصال';

  @override
  String get uiabc58ffc => 'نقل';

  @override
  String get uif47b555d => 'جارٍ الاسترداد';

  @override
  String get uiec88aab2 => 'مكتمل';

  @override
  String get ui5579c3d4 => 'فشل';

  @override
  String get uia62b09bc => 'تم الإلغاء';

  @override
  String get ui478d190e => 'لم يتم التحقق منها';

  @override
  String get uic89721e5 => 'تم التحقق منه';

  @override
  String get uicfc2598b => 'فشل التحقق';

  @override
  String get uife5bd142 => 'تم تخطي التحقق';

  @override
  String get uif7f62b49 => 'لاحقاً';

  @override
  String get ui8614a9ee => 'تفعيل';

  @override
  String get ui2e823442 => 'استلام';

  @override
  String get uic4e23f84 => 'إظهار رمز الاستجابة السريعة';

  @override
  String get ui3bc0e3b7 => 'مسح للاتصال';

  @override
  String get ui3dd0a1d9 => 'اختر ملفًا، ثم أرسله إلى جهاز آخر على حسابك.';

  @override
  String get uie13c6bd0 =>
      'قم بالمسح أولاً، ثم اختر الملفات فقط بعد العثور على الجهاز.';

  @override
  String get uic0a8e29e =>
      'اختر ملفًا، ثم أرسله إلى إحدى جهات الاتصال الخاصة بك.';

  @override
  String get ui2fce5efe => 'اسمح لأجهزتك الخاصة بالمسح والاتصال بسرعة.';

  @override
  String get ui90344cd2 => 'توقف تلقي قريب';

  @override
  String get uib3e104e6 => 'لم يعد هذا الجهاز مرئيًا على الشبكة المحلية.';

  @override
  String get uid9b1545a => 'تم تمكين الاستقبال القريب';

  @override
  String get uidb25d2e4 =>
      'يكون هذا الجهاز مرئيًا على نفس الشبكة المحلية لمدة 15 دقيقة.';

  @override
  String get ui37c9f0fa => 'استخدم الإنترنت';

  @override
  String get ui6a7bbb34 => 'إضافة صديق';

  @override
  String get uiaff0c27f => 'خيارات الاتصال';

  @override
  String get uiafa6c0a3 => 'ابحث مرة أخرى';

  @override
  String get uib46dd872 => 'لا يمكن معاينة هذا المحتوى.';

  @override
  String get ui658f3664 => 'نسخ';

  @override
  String get ui173a8def => 'فتح الرابط';

  @override
  String get ui1ecc4ef9 => 'لا يمكن فتح هذا الرابط.';

  @override
  String get ui6d2a6275 => 'سيتم استبدال مسودتك الحالية بهذا النص أو الرابط.';

  @override
  String get uiff76963e => 'لا يمكن إعداد هذا المحتوى. يرجى المحاولة مرة أخرى.';

  @override
  String get ui8cffd9d1 => 'رابط نصي أو HTTP/HTTPS';

  @override
  String get uif2d8afbf => 'اختر المستلم';

  @override
  String get ui98bfff6f => 'جارٍ التحضير';

  @override
  String get uic9450e48 => 'منتظر';

  @override
  String get ui299ee3d4 => 'التحقق';

  @override
  String get uied8ccc73 => 'إعداد قناة آمنة';

  @override
  String get ui4a737cc6 => 'في انتظار تأكيد الزملاء';

  @override
  String get uib0a79728 => 'نقل الملفات الآن';

  @override
  String get uic9bf778 => 'تشغيل اختبارات النزاهة';

  @override
  String get ui6dc68a8b => 'الإيصال متاح في التاريخ';

  @override
  String get ui675d458e => 'أعد المحاولة من أزرار الإجراءات';

  @override
  String get ui5207cfce => 'استئناف أو إعادة الإرسال من التاريخ';

  @override
  String get ui59ec076 => 'مطلوب تحديث للمتابعة.';

  @override
  String get ui5edca568 => 'التطبيق محدث.';

  @override
  String get ui40c424d6 => 'لم يتم تحميل حالة تحديث التطبيق بعد.';

  @override
  String get ui27b05f68 => 'التحقق من وجود تحديثات';

  @override
  String get ui825b7695 => 'التحديث مطلوب';

  @override
  String get uibbbbda26 => 'أعد التشغيل للتحديث';

  @override
  String get ui676409df => 'التحديث متاح';

  @override
  String get ui889579c => 'لا يمكن بدء التحديث';

  @override
  String uib883fc60(String p0) {
    return 'فشلت وظيفة السحابة (HTTP $p0)';
  }

  @override
  String get ui4941342a =>
      'انتهت مهلة العملية. تحقق من الاتصال وحاول مرة أخرى.';

  @override
  String get uia7c8539 => 'الشبكة غير متاحة. أعد الاتصال ثم أعد المحاولة.';

  @override
  String get ui20fb27c9 =>
      'فشل الوصول إلى التخزين. التحقق من توفر الملف والأذونات.';

  @override
  String get ui79280c61 => 'مطلوب إذن للمتابعة. تحديث إعدادات الوصول.';

  @override
  String get ui7fc42596 => 'الخدمة غير متاحة مؤقتا. حاول مرة أخرى قريبا.';

  @override
  String get ui73a78f5c =>
      'تم رفض الوصول. تحقق من أذونات الحساب ثم أعد المحاولة.';

  @override
  String get ui4877bc61 =>
      'انتهت صلاحية المصادقة. قم بتسجيل الدخول مرة أخرى ثم أعد المحاولة.';

  @override
  String get uib61a81f9 =>
      'غير قادر على الوصول إلى الخدمة. تحقق من الاتصال وأعد المحاولة.';

  @override
  String get uibaf32f26 => 'الخدمة غير متوفرة حاليا. أعد المحاولة بعد قليل.';

  @override
  String get uib3e407d5 =>
      'تم اكتشاف مشكلة في الشبكة. تحقق من الاتصال وأعد المحاولة.';

  @override
  String get ui6a8b7280 => 'الخدمة غير متوفرة حاليا. حاول مرة أخرى قريبا.';

  @override
  String get ui4670fe76 =>
      'إدخال غير صالح أو بيانات غير مدعومة. يرجى التحقق وإعادة المحاولة.';

  @override
  String get uif7eb6dc4 => 'انتهت المهلة';

  @override
  String get uiddf203fe => 'التحديثات غير متوفرة في هذا الإصدار.';

  @override
  String get ui23ca2c1c =>
      'استخدم إصدار إصدار Shorebird لاختبار التحديثات داخل التطبيق.';

  @override
  String get uia96577a4 => 'التطبيق محدث بالفعل.';

  @override
  String get uib37ba663 => 'التحديث متاح.';

  @override
  String get ui2ea337a6 =>
      'لم يتم الكشف عن حجم التصحيح وتقدم التنزيل بواسطة Shorebird حتى الآن.';

  @override
  String get ui429ca228 => 'تم تنزيل التحديث بنجاح.';

  @override
  String ui4f0090fc(String p0) {
    return 'التصحيح $p0 جاهز وسيتم تطبيقه بعد إعادة التشغيل.';
  }

  @override
  String get uia7fb6121 => 'أعد تشغيل التطبيق لتطبيق التصحيح الذي تم تنزيله.';

  @override
  String get uibe6379ec => 'التحديث الذي تم تنزيله في انتظار تطبيقه.';

  @override
  String uidd414563(String p0) {
    return 'التصحيح $p0 جاهز. أعد تشغيل التطبيق لإنهاء التحديث.';
  }

  @override
  String get ui2aebbf4 => 'أعد تشغيل التطبيق لإنهاء التحديث.';

  @override
  String get ui910d6c54 => 'تتبع المكدس:';

  @override
  String get uicb4844e6 => 'رفض';

  @override
  String get ui744f18ca => 'قبول المحدد';

  @override
  String uia8ce5bdf(String p0) {
    return 'المساحة الحرة: $p0';
  }

  @override
  String get ui539307de => 'التنزيلات';

  @override
  String get uif8f3c436 => 'ملفات أخرى';

  @override
  String get ui6749c5ea => 'أدخل بعض النص أو الرابط.';

  @override
  String get ui403528f5 => 'يجب أن يكون حجم النص 64 كيلو بايت أو أصغر.';

  @override
  String get uibafcdd26 => 'أدخل رابط HTTP أو HTTPS صالحًا.';

  @override
  String get ui93a27e55 => 'فشلت إعادة التعيين';

  @override
  String get ui743c7de0 => 'يرجى المحاولة مرة أخرى.';

  @override
  String get uib62966b7 => 'فشل تسجيل الدخول';

  @override
  String get uibb5088ab => 'فشلت إعادة الإرسال';

  @override
  String get ui5a5fd5d => 'حاول مرة أخرى قريبا.';

  @override
  String get ui6dc44571 => 'فشل التحديث';

  @override
  String get uicd97d886 => 'فشل الاشتراك';

  @override
  String get uia57007d7 => 'تعذر تحديث الاسم';

  @override
  String get uia636709e => 'لا يمكن إرسال السجلات';

  @override
  String get uiddf4f36b => 'تحقق من الوصول إلى مساحة التخزين وأعد المحاولة.';

  @override
  String get ui68939bad => 'لا يمكن مسح السجلات';

  @override
  String get ui96b112a1 => 'لا يمكن تحديث الإعدادات';

  @override
  String get uif74b459a => 'تعذر إلغاء حظر المستخدم';

  @override
  String get ui433d7a46 => 'لا يمكن قبول طلب النقل.';

  @override
  String get uidab04c8e => 'يرجى محاولة الإلغاء مرة أخرى.';

  @override
  String get ui111d6118 => 'فشل في مسح التاريخ';

  @override
  String get uid85891e0 => 'لا يمكن إزالة العنصر';

  @override
  String get ui37b532df => 'تعذر إعداد إعادة الإرسال';

  @override
  String get ui659e4021 => 'الرجاء التحقق من توفر الملف وإعادة المحاولة.';

  @override
  String get ui9a1e579f => 'فشل النقل عن بعد';

  @override
  String get ui43abdc9 => 'تحقق من الاتصال وتوافر الهدف، ثم أعد المحاولة.';

  @override
  String get ui4593fae8 => 'فشل في حل المستخدم';

  @override
  String get ui6631dde3 =>
      'تحقق من البريد الإلكتروني والاتصال، ثم أعد المحاولة.';

  @override
  String get ui91d68789 => 'فشل في اختيار الملفات';

  @override
  String get ui2194336e => 'تحقق من الوصول إلى مساحة التخزين وحاول مرة أخرى.';

  @override
  String get ui939972b6 => 'فشل في اختيار المجلد';

  @override
  String get uif99572e0 => 'تحقق من أذونات الوصول إلى المجلد وأعد المحاولة.';

  @override
  String get ui6e13cbcb => 'تحقق من الاتصال وحاول الإرسال مرة أخرى.';

  @override
  String get uiff9fd14e => 'تحقق من توفر المستلم وأعد المحاولة.';

  @override
  String get ui5f8d9a4a => 'تعذر بدء النقل القريب. حاول ثانية.';

  @override
  String get uia79b77ff =>
      'لا يمكن الوصول إلى الجهاز المستهدف. أعد المحاولة بعد قليل.';

  @override
  String get ui55c5943a => 'فشل النقل القريب';

  @override
  String get uiebb598e8 =>
      'تأكد من وجود كلا الجهازين على نفس الشبكة وأعد المحاولة.';

  @override
  String get ui5dd76094 => 'حدث خطأ غير متوقع. لقد تم إخطار الفريق.';

  @override
  String get ui14515e31 => 'جهاز غير معروف';

  @override
  String get uicc810ae4 => 'مشاركة الرابط المنسوخ';

  @override
  String get ui27e1123 => 'مشاركة النص المنسوخ';

  @override
  String get ui4b0fd830 => 'اضغط × للرفض';

  @override
  String get uibbd12f21 => 'المشاركة المباشرة من جهاز إلى جهاز';

  @override
  String get uib71d4612 =>
      'حدد الصور أو مقاطع الفيديو أو المجلدات لإرسالها مباشرةً إلى الأجهزة أو الأصدقاء القريبين.';

  @override
  String get uicb7a044f => 'مرئية للأصدقاء';

  @override
  String get uidbaec539 => 'مخفي - انقر لتصبح مرئية';

  @override
  String get uia9789e95 => 'تحديث Zap';

  @override
  String get ui642d8934 => 'فحص التحديث';

  @override
  String get uiedd06259 => 'الإصدار غير متوفر';

  @override
  String ui1609c444(String p0) {
    return 'الإصدار الحالي: $p0';
  }

  @override
  String get ui6f2c7466 => 'من خلال الاستمرار، فإنك توافق وتقبل لدينا';

  @override
  String get ui2526541f => 'سياسة الخصوصية';

  @override
  String get uid63843d4 => 'نقل بسرعة الضوء';

  @override
  String get uic47c37c8 => 'غير متصل';

  @override
  String get uid0efcbee => 'قبول الكل';

  @override
  String get ui60937e5e => 'رفض الكل';

  @override
  String get uiccc53ed6 => 'غير مفضلة';

  @override
  String get ui7c6c19ed => 'مفضل';

  @override
  String ui75995d2b(String p0) {
    return '$p0 · معلق';
  }

  @override
  String get uic197c7e2 => 'تخطٍّ';

  @override
  String get ui1742fd3e => 'ماك بوك برو';

  @override
  String get ui8d5a8c84 => 'جاهز للاستقبال';

  @override
  String get uif3e05a2c => 'أليكس بكسل 9';

  @override
  String get ui5f1c1daf => 'نفس شبكة الواي فاي';

  @override
  String get uib8b931bf => 'Vacation_RAW';

  @override
  String get uiaed3c5d8 => '48 ملفًا · 4.8 جيجابايت';

  @override
  String get uia36eb1db => 'Project_Film_4K.mov';

  @override
  String get uifb771552 => 'بروريس · 8.2 جيجابايت';

  @override
  String get uie427b7c => 'تم التحقق من النهاية إلى النهاية';

  @override
  String get ui959e38be => 'رمز الأمان:';

  @override
  String get uic02ae80 => 'لا تترك عمليات النقل شبكتك المحلية أبدًا';

  @override
  String get ui694c5671 => '58 ميجابايت/ثانية';

  @override
  String get uibdaa9426 => '3.2 جيجا بايت 4.5 جيجا بايت';

  @override
  String get uife5eef91 => '18 ثانية متبقية';

  @override
  String get uia143683f =>
      'يؤدي هذا إلى حذف حسابك وملفك الشخصي ونقل البيانات الوصفية بشكل دائم. اكتب DELETE لفتح الإجراء النهائي.';

  @override
  String get ui819f3fe => 'البيانات الخاصة بك';

  @override
  String get uib307f160 =>
      'قم بإنشاء حزمة تحتوي على إعدادات حسابك ونقل إحصائيات البيانات الوصفية.';

  @override
  String uic748bef3(String p0) {
    return 'آخر طلب $p0';
  }

  @override
  String get uib10d4f4e => 'بمجرد حذف حسابك، لن يكون هناك عودة.';

  @override
  String get uia620b366 => 'أسئلة أو طلبات البيانات؟';

  @override
  String get ui3d2097b4 => 'الإعداد الأول';

  @override
  String get ui32e60e16 => 'سأنتهي لاحقا';

  @override
  String get uib281961f => 'المزيد من الأشياء التي يمكنك تجربتها';

  @override
  String get ui603ef3f7 => 'النشاط والتخزين';

  @override
  String get ui6a180d15 => 'إدارة الملفات';

  @override
  String uif8c2e14f(String p0, String p1) {
    return 'قام Zap بنقل $p0 عبر عمليات نقل $p1.';
  }

  @override
  String get ui7ca39490 => 'جميع الأنظمة نشطة';

  @override
  String get ui77006e3e => 'تكوين النظام';

  @override
  String get ui884edc85 => 'أنت جاهز لإرسال واستقبال الملفات على الفور.';

  @override
  String get ui72bb6e29 =>
      'قم بمنح الأذونات المطلوبة أدناه لتمكين المشاركة مع الأجهزة القريبة.';

  @override
  String ui917dae9(String p0, String p1) {
    return 'تم إعداد $p0 من $p1';
  }

  @override
  String get ui7da450dc =>
      'اختر كيفية توجيه Zap لاتصالك وتكوين خوادم STUN/TURN المخصصة.';

  @override
  String get uie352a53a => 'تصغير إلى الدرج';

  @override
  String get uief198661 => 'قم بإنهاء التطبيق';

  @override
  String get uib4bb78d9 => 'اختر الصورة الرمزية';

  @override
  String get ui6e3c0713 => 'اختر لون الخلفية';

  @override
  String get uif9528907 =>
      'تحكم في إذن النظام بشكل منفصل عن فئات التنبيه الثلاثة أدناه.';

  @override
  String get ui97c1cc57 =>
      'إشعارات النظام محظورة حاليًا، لذلك سيتم تطبيق هذه التفضيلات بمجرد استعادة الإذن.';

  @override
  String get ui83fd046f => 'رؤية البحث في البريد الإلكتروني';

  @override
  String get ui1fc1a882 => 'الناس المحظورة';

  @override
  String get ui4a4ae4ba => 'لا أحد محظور الآن.';

  @override
  String get uic2c76cb1 => 'تعديل';

  @override
  String get ui138f40b0 => 'تصفح الملفات';

  @override
  String get ui43efba47 =>
      'اختر الصور أو مقاطع الفيديو أو المستندات أو الأرشيفات';

  @override
  String get uif4acc73a => 'جاهز لاختيار الهدف';

  @override
  String get ui74a0ae7 => 'بناء قائمة انتظار الإرسال الخاصة بك';

  @override
  String uid7a29917(String p0) {
    return '$p0 ملفات تفتقد المسار. أزِلها أو استبدلها قبل الإرسال.';
  }

  @override
  String get ui13d0aec => '0 ملفات · 0 كيلو بايت';

  @override
  String uic4eeaa73(String p0, String p1) {
    return '$p0 جاهز | $p1';
  }

  @override
  String get ui3bef723f => 'لا توجد تفاصيل متاحة';

  @override
  String get ui72a02209 => 'لم يتم العثور على ملفات الوسائط';

  @override
  String get ui927aaf9a => 'فشل تشغيل الفيديو';

  @override
  String get uibcade02b => 'التحليلات';

  @override
  String ui3826ddde(String p0) {
    return 'تم تحديد $p0';
  }

  @override
  String get ui2124c3c5 => 'حجم 7 أيام';

  @override
  String uidfa4f7c7(String p0) {
    return 'الحد الأقصى: $p0';
  }

  @override
  String get uibba2a3f0 => 'إظهار';

  @override
  String get uiade3b28d => 'حذف الملف والتاريخ';

  @override
  String uiece34790(String p0, String p1) {
    return '$p0 • ملف $p1';
  }

  @override
  String get ui8300979f => 'ملخص الدفعة';

  @override
  String get uiee83229e => 'ملخص النقل';

  @override
  String get uic5f11e28 => 'تم النقل بنجاح';

  @override
  String get ui1b927d2 => 'تم الإرسال إلى:';

  @override
  String get ui72ad2498 => 'تم الاستلام من:';

  @override
  String get uib4a5eeab => 'المسح بالكاميرا غير متاح';

  @override
  String get ui4bc33d06 =>
      'أدخل رمز الاتصال الذي يظهر على الجهاز الآخر لإقران ملفاتك وإرسالها.';

  @override
  String get ui21350d43 => 'تم إنشاء الاتصال';

  @override
  String get uicba1427f => 'جارٍ فحص الاتصال QR…';

  @override
  String get uid781bc61 => 'لا يمكن إظهار الرمز الخاص بك بعد';

  @override
  String get ui9391d555 =>
      'جارٍ الانتهاء من إعداد هذا الجهاز. حاول مرة أخرى بعد قليل.';

  @override
  String get ui90a7e9cd =>
      'قم بتسجيل الدخول إلى Zap حتى تتمكن الأجهزة القريبة من التحقق من هويتك.';

  @override
  String ui7d564449(String p0) {
    return 'الجهاز: $p0';
  }

  @override
  String ui58007d04(String p0) {
    return 'المستخدم: $p0';
  }

  @override
  String get uifd349395 => 'لا تتوفر أي أجهزة مجاورة في الوقت الحالي';

  @override
  String get ui5808e843 => 'المحلية القريبة';

  @override
  String get ui5c29b1fb => 'لم يتم العثور على أصدقاء';

  @override
  String ui1cae4d3b(String p0) {
    return 'تم القبول تلقائيًا من $p0 - بدء النقل';
  }

  @override
  String ui6199fa64(String p0) {
    return 'قارن هذا الرمز بـ $p0 قبل الإرسال.';
  }

  @override
  String ui5455f616(String p0) {
    return 'اطلب من $p0 تأكيد هذا الرمز قبل استلام الملفات.';
  }

  @override
  String ui4289de6b(String p0) {
    return 'هل تريد إيقاف $p0 الآن؟ ستتم إزالة البيانات الجزئية ولن يتم استئناف النقل.';
  }

  @override
  String get uif174705b => 'تمكين تحديثات شريط الحالة';

  @override
  String get ui1d350ed9 =>
      'شاهد تقدم نقل الملفات في الوقت الفعلي مباشرة في شريحة شريط الحالة والإشعارات المستمرة.';

  @override
  String get ui4da23db0 => 'اختر المستلم، ثم الملفات';

  @override
  String get uib7833b1d => 'اختر الملفات أولاً، ثم اختر مكان إرسالها.';

  @override
  String get ui5ba40b6c =>
      'اختر الطريقة التي يجب أن ترسل بها الأجهزة الأخرى الملفات إلى هذا الجهاز.';

  @override
  String get ui9a76fea7 => 'التحويلات النشطة';

  @override
  String get ui4e66f4c5 => 'لا يوجد مستلمون متاحون';

  @override
  String get ui18f82bd3 =>
      'قم بتوصيل كلا الجهازين بنفس شبكة Wi-Fi أو نقطة الاتصال وافتح Zap. لن يستخدم الوضع المحلي احتياطيًا للإنترنت.';

  @override
  String get uid3ffc33f =>
      'قم بتوصيل كلا الجهازين بالإنترنت وافتح Zap. أضف صديقًا أو امسح رمز الاستجابة السريعة الخاص به للاتصال.';

  @override
  String get ui76d1b7d7 =>
      'افتح Zap على جهاز آخر. استخدم نفس شبكة Wi-Fi للاتصال المحلي، أو قم بإضافة صديق لإرساله عبر الإنترنت.';

  @override
  String get ui8fd4cc07 => 'النشاط الأخير';

  @override
  String get uia475d9f3 => 'شاهد الكل';

  @override
  String get ui1b4eb2a => 'تلقائي (مستحسن)';

  @override
  String get ui3e142d5e => 'نص';

  @override
  String get ui8e08e589 => 'وصلة';

  @override
  String ui7e289577(String p0, String p1) {
    return 'ملف $p0 من $p1';
  }

  @override
  String get uide98eb3e => 'تعذّر عرض هذه الشاشة:';

  @override
  String get uif1c67ab1 => 'حفظ ل';

  @override
  String get uief87c8fb => 'إذا كان الملف موجودًا بالفعل';

  @override
  String get uic6e4fcbf =>
      'ستستخدم الطلبات المستقبلية المجلد المحفوظ والسياسة المكررة.';

  @override
  String ui3f51462b(String p0) {
    return 'الحجم المحدد: $p0';
  }

  @override
  String get ui823681e8 => 'الملفات التي سيتم استلامها';

  @override
  String uie7855fa0(String p0, String p1) {
    return 'تم تحديد $p0/$p1';
  }

  @override
  String uic75b62f6(String p0, String p1) {
    return 'ملفات $p0 · $p1';
  }

  @override
  String get ui52f50eae => 'بيت';

  @override
  String get ui6de87ae9 => 'ضعيف';

  @override
  String get ui82fa0d53 => 'عدل';

  @override
  String get ui7a8c7df8 => 'جيد';

  @override
  String get uidad409a => 'قوي';

  @override
  String get ui1b9ae0bb => 'English';

  @override
  String get ui6afed25 => 'موضوع ضوء شهادة جامعية دافئة';

  @override
  String get ui55e3ba2f => 'موضوع الفحم العميق المظلم';

  @override
  String get uif6fe6860 => 'لون OLED أسود نقي';

  @override
  String get ui6a4179d8 => 'لا حاجة إلى إذن إضافي';

  @override
  String get ui3966b4e5 =>
      'يمكن لهذا الجهاز عرض تنبيهات Zap بدون مطالبة إعلام منفصلة.';

  @override
  String get ui59a6ebea => 'الإخطارات قيد التشغيل';

  @override
  String get uiab0ffc47 => 'تم تمكين تنبيهات النقل لهذا الجهاز.';

  @override
  String get uibdb15edc => 'الإخطارات معطلة';

  @override
  String get ui81aead6b => 'قم بتشغيلها لتلقي طلبات النقل وتنبيهات التقدم.';

  @override
  String get ui3fe0ca70 => 'محظور في إعدادات النظام';

  @override
  String get uiea76c8ab => 'افتح إعدادات النظام لتمكين الإشعارات مرة أخرى.';

  @override
  String get ui79d04770 => 'عرض التاريخ';

  @override
  String get ui4e4885ac => 'عرض الإيصال';

  @override
  String get ui5353e207 => 'نقل Zap';

  @override
  String get uid48ce16f => 'الاستعداد لاستقبال…';

  @override
  String get uid6a53243 => 'الإجراء المطلوب على هذا الجهاز';

  @override
  String get ui67dde974 => 'طلب وارد';

  @override
  String get ui444dd63a => 'التحضير للإرسال';

  @override
  String get ui349f4172 => 'نقل الصادرة';

  @override
  String get uie6cbf045 => 'الاتصال بالمرسل';

  @override
  String get ui980aa8d3 => 'الاتصال بالمستلم';

  @override
  String get ui1c282c33 => 'مقبول. في انتظار المرسل';

  @override
  String get ui92a54e06 => 'في انتظار الموافقة';

  @override
  String get ui38be57e4 => 'الاستلام على هذا الجهاز';

  @override
  String get ui5d93a339 => 'إرسال إلى المستلم';

  @override
  String get ui6e0a640c => 'استئناف الاستلام';

  @override
  String get uif4f6d601 => 'استئناف الإرسال';

  @override
  String get uid285f18e => 'الحفظ على هذا الجهاز';

  @override
  String get uia613a292 => 'في انتظار تأكيد حفظ المستلم';

  @override
  String get ui652ef2f5 => 'الانتهاء من الاستلام';

  @override
  String get ui4a9494b6 => 'الانتهاء من الإرسال';

  @override
  String get ui699ef19 => 'اكتمل النقل';

  @override
  String get ui36df4431 => 'الملف الموجود محفوظ على هذا الجهاز';

  @override
  String get ui3bd2fc46 => 'احتفظ المستلم بالملف الموجود';

  @override
  String get uia5d944ca => 'تم تخطي النقل';

  @override
  String get uia16b60bf => 'لا يمكن الحفظ على هذا الجهاز';

  @override
  String get ui1cd10190 => 'لم يتمكن المستلم من حفظ الملف';

  @override
  String get ui5290260f => 'توقف النقل';

  @override
  String get uid95075eb => 'تحديث النقل';

  @override
  String get ui9e437c74 => 'في قائمة الانتظار';

  @override
  String get ui86e0e3ee => 'التشطيب';

  @override
  String get uiSidebarExpand => 'قم بتوسيع الشريط الجانبي';

  @override
  String get uiSidebarCollapse => 'طي الشريط الجانبي';

  @override
  String get uiManageSavedDevice => 'إدارة الجهاز المحفوظ';

  @override
  String get uiRemoveSavedDevice => 'قم بإزالة الجهاز المحفوظ';

  @override
  String uiQueuePosition(String p0) {
    return 'قائمة الانتظار #$p0';
  }

  @override
  String get uiaf34335c => 'إنترنت';

  @override
  String get ui62fda38d => 'كيف يتصل';

  @override
  String get ui4b91d34b => 'استخدم الإنترنت بدلا من ذلك';

  @override
  String get uic5f1f3fb => 'قريب عندما يكون ذلك ممكنا، وإلا عبر الإنترنت.';

  @override
  String get ui982b5338 =>
      'نفس شبكة Wi-Fi أو نقطة الاتصال فقط. لا حاجة للإنترنت.';

  @override
  String get ui1b5b590f =>
      'يعمل في أي مكان يكون كلا الجهازين متصلين بالإنترنت.';

  @override
  String get uie99bd022 => 'جارٍ البحث عن أجهزة…';

  @override
  String get uie3f24339 => 'افتح Zap على جهازك الآخر، أو قم بإضافة صديق.';

  @override
  String get uife31b3f8 =>
      'افتح Zap على جهاز متصل بنفس شبكة Wi-Fi أو نقطة الاتصال.';

  @override
  String get ui13820c38 =>
      'أضف صديقًا أو امسح رمز الاستجابة السريعة الخاص به للاتصال.';

  @override
  String get uifd8a0849 => 'أي شيء ترسله أو تستقبله يظهر هنا.';

  @override
  String uif61870e7(String p0) {
    return '$p0 عمليات النقل قيد التقدم';
  }

  @override
  String get ui502b7d7a => 'احتفظ بـ Zap مفتوحًا حتى ينتهي هذا';

  @override
  String get ui1aed6aaa =>
      'يقوم نظام iOS بإيقاف عمليات النقل مؤقتًا بعد حوالي 30 ثانية من مغادرة التطبيق.';

  @override
  String get ui5d0f1e01 => 'قم بإسقاط الملفات لإرسالها';

  @override
  String get ui32d7a557 => 'تم تخطيه';

  @override
  String get uif050c067 => 'مرفوض';

  @override
  String get uid29421ef => 'لا توجد مباريات';

  @override
  String get uic7dd223e => 'لا شيء يطابق بحثك أو عوامل التصفية.';

  @override
  String get ui240d53c9 => 'مسح المرشحات';

  @override
  String get ui4c107cc7 => 'جارٍ البحث في التحويلات القديمة...';

  @override
  String get uie7c0775e => 'اليوم';

  @override
  String get ui93ae68c7 => 'أمس';

  @override
  String get uif0a1b2c3 => 'حدد مجلدًا لمشاركته';

  @override
  String ui3c9d5e71(String p0) {
    return 'تم تخطي العناصر غير القابلة للقراءة $p0';
  }

  @override
  String ui7a2e4b90(String p0) {
    return 'مسح المجلد... ملفات $p0';
  }

  @override
  String get uid4e6f803 => 'شارك مع أجهزتك وأصدقائك عبر الإنترنت.';

  @override
  String get uiSenderCancelled => 'تم إلغاء المرسل';

  @override
  String get uiChooseReceiveFolder => 'اختر مكان حفظ الملفات المستلمة';

  @override
  String get uiVerifyEmailPending =>
      'لم يتم التحقق منها بعد. افتح الرابط الموجود في البريد الإلكتروني الذي أرسلناه، ثم تحقق مرة أخرى. يمكن أن يستغرق الأمر دقيقة، لذا تحقق من مجلد الرسائل غير المرغوب فيها أيضًا.';

  @override
  String get uiVerifyEmailWrongAddress => 'عنوان خاطئ؟';

  @override
  String get uiVerifyEmailUseDifferent => 'استخدم بريدًا إلكترونيًا مختلفًا';

  @override
  String get uiTransferSendingNow => 'جارٍ الإرسال…';

  @override
  String get uiTransferReceivingNow => 'جارٍ الاستلام…';

  @override
  String get uiTransferSending => 'إرسال';

  @override
  String get uiTransferReceiving => 'استلام';

  @override
  String uiTransferTimeLeft(String p0) {
    return 'متبقٍ $p0 تقريبًا';
  }

  @override
  String uiTransferToTarget(String p0) {
    return 'إلى $p0';
  }

  @override
  String uiTransferFromTarget(String p0) {
    return 'من $p0';
  }

  @override
  String get uiTransferWaitingForSender => 'في انتظار المرسل';

  @override
  String uiTransferWaitingForNamed(String p0) {
    return 'في انتظار أن يرسل $p0';
  }

  @override
  String get uiTransferFailedSendHint =>
      'انقطع الاتصال قبل اكتمال هذا الملف. يمكنك إرساله مرة أخرى من السجل.';

  @override
  String get uiTransferFailedReceiveHint =>
      'انقطع الاتصال قبل اكتمال هذا الملف. اطلب من المرسل إرساله مرة أخرى.';

  @override
  String get uiTargetNearbyDevice => 'جهاز قريب';

  @override
  String get uiTargetOnYourNetwork => 'على شبكتك';

  @override
  String get uiTargetCloseBy => 'بالقرب منك';

  @override
  String get uiTargetOpenZapOnDevice => 'افتح Zap على هذا الجهاز';

  @override
  String get uiTargetOnYourWifi => 'على شبكة Wi-Fi لديك';

  @override
  String get uiTargetNotFoundNearby => 'لم يُعثر عليه بالقرب بعد';

  @override
  String get uiTargetOverInternet => 'عبر الإنترنت';

  @override
  String get uiTargetOfflineRequest => 'غير متصل · سيصله طلب';

  @override
  String get uiTargetFriendFallback => 'صديق';

  @override
  String get uiTargetRoleMyDevice => 'جهازي';

  @override
  String get uiTargetAvailable => 'متاح';

  @override
  String get uiModeAutoSummary =>
      'يتصل تلقائيًا: عبر الشبكة القريبة عند الإمكان، وإلا عبر الإنترنت.';

  @override
  String get uiHotspotHelpLink => 'لا توجد شبكة Wi-Fi؟ استخدم نقطة اتصال';

  @override
  String get uiHotspotHelpTitle => 'المشاركة بدون Wi-Fi';

  @override
  String get uiHotspotHelpIntro =>
      'يمكن أن تكون نقطة اتصال أحد الهواتف هي الشبكة. عندها يرسل Zap مباشرة بين الجهازين.';

  @override
  String get uiHotspotStepTurnOn =>
      'على أحد الهواتف، شغّل نقطة الاتصال من الإعدادات.';

  @override
  String get uiHotspotStepJoin =>
      'على الجهاز الآخر، اتصل بشبكة Wi-Fi لنقطة الاتصال هذه.';

  @override
  String get uiHotspotStepOpen =>
      'افتح Zap على الجهازين. سيظهر الجهاز الآخر ضمن \"قريب\".';

  @override
  String get uiHotspotHelpNoData =>
      'الملفات المرسلة بهذه الطريقة لا تستهلك بيانات الجوال.';

  @override
  String get uiHotspotHelpDone => 'حسنًا';

  @override
  String uiPickerNoMatches(String p0) {
    return 'لا أحد يطابق \"$p0\"';
  }

  @override
  String get uiFileCountOne => 'ملف واحد';

  @override
  String uiFileCountMany(String p0) {
    return '$p0 ملفات';
  }

  @override
  String uiFilesQueuedOne(String p0) {
    return 'ملف واحد في قائمة الانتظار لـ $p0.';
  }

  @override
  String uiFilesAddedOne(String p0) {
    return 'تمت إضافة ملف واحد من $p0.';
  }

  @override
  String get uiDuplicatesSkippedOne => 'تم تخطي ملف مكرر واحد';

  @override
  String get uiMissingPathOne =>
      'ملف واحد يفتقد المسار. أزِله أو استبدله قبل الإرسال.';

  @override
  String get uiPickerNoOneYet => 'لا يوجد من ترسل إليه بعد';

  @override
  String get uiSelectionDirectPicks => 'الملفات المختارة';

  @override
  String get uiSelectionRootFolder => 'المجلد الرئيسي';

  @override
  String get uiCancelAll => 'إلغاء الكل';

  @override
  String get uiCancelAllTitle => 'إلغاء كل عمليات النقل؟';

  @override
  String uiCancelAllBody(String p0) {
    return 'ستتوقف $p0 عمليات نقل جارية.';
  }

  @override
  String uiTransferBytesOf(String p0, String p1) {
    return '$p0 من $p1';
  }

  @override
  String uiFriendInternetLimitNote(String p0) {
    return 'يمكن للأصدقاء استلام ما يصل إلى $p0 في كل إرسال عبر الإنترنت. أجهزتك تتسع لأكثر.';
  }

  @override
  String get uiDropToAddFiles => 'أفلت الملفات لإضافتها';

  @override
  String get uiBrowseOrDropFiles =>
      'أفلت الملفات هنا، أو اختر صورًا أو فيديوهات أو مستندات أو أرشيفات';

  @override
  String get uiUndo => 'تراجع';

  @override
  String get uiSelectionClearedOne => 'تمت إزالة ملف واحد من اختيارك';

  @override
  String uiSelectionClearedMany(String p0) {
    return 'تمت إزالة $p0 ملفات من اختيارك';
  }

  @override
  String uiDurationSeconds(String p0) {
    return '$p0 ث';
  }

  @override
  String uiDurationMinutes(String p0) {
    return '$p0 د';
  }

  @override
  String uiDurationHours(String p0) {
    return '$p0 س';
  }

  @override
  String uiNavItemWithCount(String p0, String p1) {
    return '$p0، $p1 جديد';
  }

  @override
  String get uiSignOut => 'تسجيل الخروج';

  @override
  String get uiHandleRules =>
      'يمكن أن يحتوي اسم المستخدم على أحرف وأرقام وشرطات سفلية فقط (3-20 حرفًا)';

  @override
  String get uiHandleAvailable => 'متاح';

  @override
  String get uiHandleTaken => 'اسم المستخدم هذا مأخوذ';

  @override
  String get uiHandleCheckFailed => 'تعذّر التحقق من التوفر. حاول مرة أخرى.';

  @override
  String get uiRestartApp => 'إعادة تشغيل التطبيق';

  @override
  String get uiZapUser => 'مستخدم Zap';

  @override
  String get uiSetupFilesReady => 'منتقي الملفات جاهز للاستخدام.';

  @override
  String get uiSetupNoSetupNeeded => 'لا حاجة إلى إعداد';

  @override
  String get uiSetupCameraWeb => 'سيطلب متصفحك الوصول إلى الكاميرا عند المسح.';

  @override
  String get uiSetupCameraReady => 'تبدو رسميًا بالفعل!';

  @override
  String get uiSetupNearbyTitle => 'المشاركة القريبة';

  @override
  String get uiSetupNearbyReady => 'يمكن لـ Zap العثور على الهواتف من حولك.';

  @override
  String get uiSetupNotificationsReady => 'تم تفعيل تنبيهات النقل!';

  @override
  String uiSetupTimeSeconds(String p0) {
    return '~ $p0 ث';
  }

  @override
  String get uiChecklistAllActive => 'كل شيء يعمل!';

  @override
  String get uiChecklistHalfway => 'تجاوزت منتصف الطريق!';

  @override
  String get uiChecklistGreatStart => 'بداية رائعة! تابع.';

  @override
  String get uiChecklistAlreadyDone => 'تم بالفعل';

  @override
  String get uiSaveFolderIos => 'الحفظ في مجلد مستندات التطبيق (يديره iOS)';

  @override
  String get uiSaveFolderAndroid => 'الحفظ في Downloads/Zap (يديره Android)';

  @override
  String get uiChooseDefaultReceiveFolder => 'اختر مجلد الاستلام الافتراضي';

  @override
  String get uiSaveFolderWeb => 'يحفظ متصفحك التنزيلات.';

  @override
  String get uiAnalyticsTitle => 'ساعدنا في تحسين المنتج';

  @override
  String get uiAnalyticsSubtitle => 'مشاركة بيانات اتصال وأداء مجهولة الهوية';

  @override
  String get uiUpdatePreferenceSaveFailed =>
      'تعذّر حفظ تفضيل التحديث. حاول مرة أخرى.';

  @override
  String get uiDiscoveryOn => 'يمكن للآخرين الآن العثور عليك باسم المستخدم';

  @override
  String get uiDiscoveryOff => 'تم إيقاف البحث باسم المستخدم';

  @override
  String get uiVisibilityUpdated => 'تم تحديث الظهور';

  @override
  String get uiFriendRequestsOn => 'تم تفعيل طلبات الصداقة';

  @override
  String get uiFriendRequestsOff => 'تم إيقاف طلبات الصداقة';

  @override
  String get uiPresenceOnline => 'تظهر متصلًا لأصدقائك';

  @override
  String get uiPresenceOffline => 'تظهر الآن غير متصل';

  @override
  String get uiTurnOnNotifications => 'تفعيل الإشعارات';

  @override
  String get uiOpenSystemSettings => 'فتح إعدادات النظام';

  @override
  String get uiNoDevicesFound => 'لم يتم العثور على أجهزة';

  @override
  String get uiFriendRequestSent => 'تم إرسال الطلب';

  @override
  String get uiFriendRequestReceived => 'تم استلام الطلب';

  @override
  String get uiNoPendingRequests => 'لا توجد طلبات معلّقة';

  @override
  String get uiNoPendingRequestsBody => 'ستظهر الطلبات الجديدة هنا.';

  @override
  String get uiAddFirstFriend => 'أضف صديقك الأول';

  @override
  String get uiAddFirstFriendBody => 'شارك الملفات عبر الإنترنت مع من تثق بهم.';

  @override
  String uiIncomingRequestFrom(String p0) {
    return 'طلب وارد • $p0';
  }

  @override
  String get uiRemoveSavedDeviceTitle => 'إزالة الجهاز المحفوظ؟';

  @override
  String uiRemoveSavedDeviceBody(String p0, String p1) {
    return 'هل تريد إزالة «$p0» من قائمة أجهزتك؟ سيظهر مجددًا إذا فتحت Zap على ذلك الجهاز.\n\nآخر نشاط: $p1';
  }

  @override
  String get uiSavedDeviceRemoved => 'تمت إزالة الجهاز المحفوظ';

  @override
  String get uiRemoveDeviceFailed => 'تعذّرت إزالة الجهاز. حاول مرة أخرى.';

  @override
  String uiSentToPeer(String p0) {
    return 'أُرسل إلى $p0';
  }

  @override
  String uiReceivedFromPeer(String p0) {
    return 'تم الاستلام من $p0';
  }

  @override
  String get uiDismissPreview => 'إغلاق المعاينة';

  @override
  String get uiCategoryMusicAudio => 'الموسيقى والصوت';

  @override
  String get uiCategoryDocuments => 'المستندات';

  @override
  String get uiCategoryArchives => 'الأرشيفات';

  @override
  String get uiTransferWasCancelled => 'تم إلغاء النقل.';

  @override
  String get uiTransferFailedToComplete => 'تعذّر إكمال النقل.';

  @override
  String get uiInvalidQrCode => 'رمز QR غير صالح';

  @override
  String get uiFileSendFailed => 'فشل إرسال الملف';

  @override
  String get uiNoNotificationsYet => 'لا توجد إشعارات بعد';

  @override
  String get uiNoNotificationsBody => 'ستظهر تحديثات النقل وطلبات الصداقة هنا.';

  @override
  String uiAlertSettingOn(String p0) {
    return '$p0: مفعّل';
  }

  @override
  String uiAlertSettingOff(String p0) {
    return '$p0: متوقف';
  }

  @override
  String get uiGreetingAnonymous => 'مرحبًا';

  @override
  String uiGreetingNamed(String p0) {
    return 'مرحبًا، $p0';
  }

  @override
  String get uiKeychainError =>
      'تعذّر على Zap الوصول إلى سلسلة المفاتيح الآمنة. ثبّت أحدث إصدار لنظام Mac ووافق على وصول سلسلة مفاتيح macOS إذا طُلب منك.';

  @override
  String get uiDesktopUpdateTitle => 'تحديثات التطبيق';

  @override
  String get uiDesktopUpdatePreference => 'تفضيل التحديث';

  @override
  String get uiDesktopUpdateManual => 'التحقق اليدوي فقط';

  @override
  String get uiDesktopUpdateNotify => 'أبلغني عند بدء التشغيل';

  @override
  String get uiDesktopUpdateAutomatic => 'التثبيت تلقائيًا عند بدء التشغيل';

  @override
  String get uiDesktopUpdateCheck => 'التحقق من التحديثات';

  @override
  String get uiDesktopUpdateInstall => 'التثبيت وإعادة التشغيل';

  @override
  String get uiDesktopUpdateCancel => 'إلغاء التحديث المعلّق';

  @override
  String get uiDesktopUpdateDescription =>
      'يتكرر التحقق كل 6 ساعات أثناء تشغيل Zap. تنتظر التحديثات انتهاء عمليات النقل الجارية.';

  @override
  String get uiDesktopUpdateManualDescription =>
      'لا يتحقق Zap إلا عندما تختار التحقق من التحديثات. ينتظر التثبيت انتهاء عمليات النقل الجارية.';

  @override
  String get uiDesktopUpdateUnconfigured =>
      'التحديثات غير متاحة في هذا الإصدار. ثبّت إصدارًا رسميًا.';

  @override
  String get uiDesktopUpdateAvailableTitle => 'يتوفر تحديث لـ Zap';

  @override
  String uiDesktopUpdateAvailableBody(String p0) {
    return 'Zap $p0 جاهز. افتح الإعدادات ← تحديثات التطبيق للتثبيت.';
  }

  @override
  String get uiDesktopUpdateIdle => 'تحقق عندما تكون مستعدًا.';

  @override
  String get uiDesktopUpdateChecking => 'جارٍ التحقق من التحديثات…';

  @override
  String get uiDesktopUpdateCurrent => 'لديك أحدث إصدار.';

  @override
  String uiDesktopUpdateVersionAvailable(String p0) {
    return 'الإصدار $p0 متاح.';
  }

  @override
  String uiDesktopUpdateDownloading(String p0) {
    return 'جارٍ تنزيل التحديث… $p0%';
  }

  @override
  String get uiDesktopUpdateWaiting =>
      'تم تنزيل التحديث. ننتظر انتهاء عمليات النقل قبل إعادة التشغيل.';

  @override
  String get uiDesktopUpdateInstalling => 'جارٍ تثبيت التحديث. سيُعاد فتح Zap…';

  @override
  String get uiDesktopUpdateReadOnly =>
      'انقل Zap إلى مجلد تطبيقات قابل للكتابة، ثم حاول التحديث مرة أخرى.';

  @override
  String get uiDesktopUpdateFailed =>
      'تعذّر إكمال التحديث. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get uiChecklistGetStarted => 'لنبدأ الإعداد!';

  @override
  String get uiThemeMatchDevice => 'مثل الجهاز';

  @override
  String get uiThemeMatchDeviceHint => 'فاتح أو داكن حسب جهازك';

  @override
  String get uiLanguageMatchDevice => 'لغة الجهاز';

  @override
  String get uiRiskyFilesWarning =>
      'يمكن لبعض الملفات تشغيل تعليمات برمجية على جهازك (مثل .apk أو .exe). اقبلها فقط إذا كنت تثق بالمرسِل.';

  @override
  String uiTransferFromSender(String p0) {
    return 'من $p0';
  }

  @override
  String uiAlwaysAcceptFrom(String p0) {
    return 'القبول دائمًا من $p0';
  }

  @override
  String get uiSomeone => 'شخص ما';

  @override
  String get uiThisFriend => 'هذا الصديق';

  @override
  String get uiDeclineFailed => 'تعذّر رفض الطلب';

  @override
  String get uiShareUsageDataTitle => 'مشاركة بيانات الاستخدام؟';

  @override
  String get uiShareUsageDataBody =>
      'تساعدنا تقارير الأعطال المجهولة وإحصاءات الاستخدام على إصلاح الأخطاء. لا يتم تضمين ملفاتك أبدًا. يمكنك تغيير هذا في أي وقت من الإعدادات.';

  @override
  String get uiNotNow => 'ليس الآن';

  @override
  String get uiAllow => 'السماح';

  @override
  String get uiOpenWithDefaultApp => 'فتح بالتطبيق الافتراضي';

  @override
  String get uiSendWithAnotherApp => 'إرسال عبر تطبيق آخر';

  @override
  String get uiSendRequest => 'إرسال الطلب';

  @override
  String get uiResendMessageCopied =>
      'تم نسخ الرسالة. الصقها وأرسلها إلى المرسِل.';

  @override
  String get uiCopyResendRequest => 'نسخ طلب إعادة الإرسال';

  @override
  String uiResendRequestNamed(String p0, String p1) {
    return '$p0، \"$p1\" لم يصل كاملًا إلى جهازي. هل يمكنك إرساله مرة أخرى؟ يواصل Zap من حيث توقف.';
  }

  @override
  String uiResendRequestUnnamed(String p0) {
    return '\"$p0\" لم يصل كاملًا إلى جهازي. هل يمكنك إرساله مرة أخرى؟ يواصل Zap من حيث توقف.';
  }

  @override
  String uiAskNameToSendAgain(String p0) {
    return 'اطلب من $p0 إرساله مرة أخرى.';
  }

  @override
  String get uiConnectionDroppedBeforeFinish =>
      'انقطع الاتصال قبل اكتمال هذا الملف.';

  @override
  String get uiStalled => 'متوقف';

  @override
  String get uiCalculating => 'جارٍ الحساب…';

  @override
  String get uiBulkRemovedOne => 'تمت إزالة 1 من السجل';

  @override
  String uiBulkRemovedOther(String p0) {
    return 'تمت إزالة $p0 من السجل';
  }

  @override
  String uiBulkRemovedFailed(String p0, String p1) {
    return 'تمت إزالة $p0، وفشلت $p1';
  }

  @override
  String get uiBulkSkippedOne => 'تم تخطي 1: الملف لم يعد على هذا الجهاز';

  @override
  String uiBulkSkippedOther(String p0) {
    return 'تم تخطي $p0: الملفات لم تعد على هذا الجهاز';
  }

  @override
  String get uiSearchHistory => 'البحث في السجل';

  @override
  String get uiSharedStat => 'تمت مشاركتها';

  @override
  String get uiFileKindImage => 'صورة';

  @override
  String get uiFileKindVideo => 'فيديو';

  @override
  String get uiFileKindDocument => 'مستند';

  @override
  String get uiFileKindArchive => 'أرشيف';

  @override
  String get uiFileKindFile => 'ملف';

  @override
  String get uiSelect => 'تحديد';

  @override
  String get uiReview => 'مراجعة';

  @override
  String get uiWaitingForYourDecision => 'بانتظار قرارك';

  @override
  String get uiLocalConnectionUnavailableDetail =>
      'الاتصال المحلي غير متاح. اختر جهازًا قريبًا على الشبكة نفسها أو استخدم الإنترنت.';

  @override
  String get uiCouldNotSignOut => 'تعذّر تسجيل الخروج. حاول مرة أخرى.';

  @override
  String get uiAddFriendCodeOnlyId =>
      'يحتوي هذا الرمز على معرّف فقط. اطلب منهم مشاركة @المعرّف الخاص بهم ثم ابحث عنه هنا.';

  @override
  String get uiAddFriendScanMismatch =>
      'هذا الشخص لا يطابق الرمز الممسوح. لم يتم إرسال أي طلب.';

  @override
  String uiAddPersonTitle(String p0) {
    return 'إضافة $p0؟';
  }

  @override
  String get uiAddPersonBody =>
      'سيرسل Zap إليهم طلب صداقة. تأكد من أنه الشخص المقصود.';

  @override
  String get uiFriendCodeScanHint =>
      'هذا رمز صديق. استخدم «ابحث عن الناس» لإضافة الأصدقاء.';

  @override
  String get uiTorchOff => 'إيقاف المصباح';

  @override
  String get uiTorchOn => 'تشغيل المصباح';

  @override
  String get uiShareConnectionLink => 'مشاركة رابط الاتصال';

  @override
  String get uiQrConnectLabel => 'رمز QR للاتصال بهذا الجهاز';

  @override
  String uiInternetLimitBanner(String p0) {
    return 'أكبر من $p0: أرسل عبر Wi-Fi أو إلى جهاز قريب، وإلا سيفشل الإرسال عبر الإنترنت.';
  }

  @override
  String uiStorageNoSpace(String p0) {
    return 'لا توجد مساحة كافية في $p0: اختر مجلدًا آخر.';
  }

  @override
  String uiStorageCannotSave(String p0) {
    return 'تعذّر الحفظ في $p0: اختر مجلدًا آخر.';
  }

  @override
  String get uiYou => 'أنت';

  @override
  String get uiAdd => 'إضافة';

  @override
  String get uiYourEmail => 'بريدك الإلكتروني';

  @override
  String get uiAboutLegalese => '© 2026 مؤلفو Zap';

  @override
  String get uiDeleteConfirmPhrase => 'حذف';

  @override
  String uiTypePhrase(String p0) {
    return 'اكتب $p0';
  }

  @override
  String uiDeleteAccountConfirmBody(String p0) {
    return 'يؤدي هذا إلى حذف حسابك وملفك الشخصي ونقل البيانات الوصفية بشكل دائم. اكتب $p0 لفتح الإجراء النهائي.';
  }
}
