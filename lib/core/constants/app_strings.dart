// Single source of truth for Arabic UI text.
// Rules: name after meaning, one term per concept, no duplicate values or aliases,
// reuse before adding, and delete any string with no reader (update every call site).
class AppStrings {
  const AppStrings._();

  // App
  static const String appName = 'سَـنَـا';
  static const String pageNotFound = 'تعذّر فتح الصفحة';
  static const String appIconSwitchError = 'تعذّر تغيير أيقونة التطبيق';

  // Navigation
  static const String homeTab = 'الرئيسية';
  static const String settingsTab = 'الإعدادات';
  static const String previous = 'السابق';
  static const String next = 'التالي';
  static const String back = 'رجوع';
  static const String copy = 'نسخ';
  static const String loading = 'جارٍ التحميل';

  // Quran
  static const String quranInitError = 'تعذّر تجهيز المصحف';
  static const String quranStartReading = 'ابدأ القراءة';
  static const String quranReadingTitle = 'قراءة القرآن';
  static const String quranIndex = 'الفهرس';
  static const String quranBookmarks = 'الفواصل';
  static const String quranAudio = 'صوت';
  static const String quranTafsir = 'تفسير';
  static const String quranTasmeeEnabled = 'التسميع مفعّل';
  static const String quranTasmeeDisabled = 'التسميع معطّل';
  static const String quranTasmee = 'التسميع';
  static const String quranAutoScrollEnabled = 'التمرير مفعّل';
  static const String quranAutoScrollDisabled = 'التمرير معطّل';
  static const String quranFonts = 'الخطوط';
  static const String quranHelpTitle = 'إرشادات القراءة';
  static const String quranHelpStepLongPress =
      'اضغط مطوّلًا على أي آية لعرض خيارات الصوت والتفسير والنسخ والفواصل.';
  static const String quranHelpStepTasmee =
      'فعّل «التسميع» لإخفاء الكلمات تدريجيًا واختبار حفظك أثناء التلاوة.';
  static const String quranHelpStepAutoScroll =
      'فعّل «التمرير» لتحريك الصفحة لأعلى بهدوء أثناء القراءة.';
  static const String quranHelpSampleAyahOne = 'قُلْ هُوَ اللَّهُ أَحَدٌ';
  static const String quranHelpSampleAyahTwo = 'اللَّهُ الصَّمَدُ';
  static const String quranHelpSampleAyahThree = 'لَمْ يَلِدْ وَلَمْ يُولَدْ';
  static const String quranHelpSampleAyahFour =
      'وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ';
  static const String azkarHelpTitle = 'إرشادات الأذكار والتسبيح';
  static const String azkarHelpStepCreate =
      'اختر ذكرًا جاهزًا أو اضغط «إنشاء سبحة» لإضافة سبحة مخصصة بالعدد الذي تريده.';
  static const String azkarHelpStepCounter =
      'اضغط على العداد للتسبيح، ويمكنك نسخ الذكر أو تعديله أو حذفه أو إنقاص العداد وإعادة ضبطه.';
  static const String azkarHelpStepHapticAndVolume =
      'فعّل «اهتزاز العداد» و«العد بأزرار الصوت» من خيارات الأذكار للاهتزاز عند كل تسبيحة والعد بأزرار الصوت دون لمس الشاشة.';
  static const String azkarHelpStepOpenCustomAzkar =
      'من أيقونة الخيارات بجانب «الأذكار» اختر «إدارة الأذكار» ثم اضغط «إنشاء قسم» لإضافة قسم جديد.';
  static const String azkarHelpStepCustomAzkarForm =
      'أدخل اسم القسم ثم اضغط «إضافة ذكر» لكتابة الذكر وتحديد عدد التكرار وحفظه.';
  static const String azkarHelpStepCustomAzkarReorder =
      'اضغط مطوّلًا على أي ذكر واسحبه لأعلى أو لأسفل لإعادة ترتيب الأذكار.';
  static const String azkarHelpSampleTasbeeh = 'سبحان الله وبحمده';
  static const String azkarHelpSampleTarget = '33';
  static const String azkarHelpSampleCategoryName = 'أذكار الصباح';
  static const String azkarHelpSampleZikrOne = 'أصبحنا وأصبح الملك لله';
  static const String azkarHelpSampleZikrTwo = 'اللهم بك أصبحنا وبك أمسينا';
  static const String microphonePermissionTitle = 'نحتاج إلى إذن الميكروفون';
  static const String microphonePermissionStep =
      'اسمح باستخدام الميكروفون لتشغيل وضع التسميع وتقييم التلاوة.';
  static const String microphoneAllow = 'السماح بالميكروفون';
  static const String microphoneDeniedTitle = 'تم رفض إذن الميكروفون';
  static const String microphoneDeniedSearch =
      'ابحث عن «الميكروفون» واضغط عليه.';
  static const String microphonePermissionError =
      'تعذّر التحقق من إذن الميكروفون أو طلبه';
  static const String microphoneSettingsError =
      'تعذّر فتح إعدادات إذن الميكروفون';
  static const String generalAppearance = 'المظهر العام';
  static const String themeSystem = 'نظام';
  static const String themeLight = 'فاتح';
  static const String themeDark = 'داكن';

  // Azkar & Tasbeeh
  static const String azkarTitle = 'الأذكار';
  static const String azkarLoadError = 'تعذّر تحميل الأذكار';
  static const String azkarSaveError = 'تعذّر حفظ القسم';
  static const String azkarDeleteError = 'تعذّر حذف القسم';
  static const String azkarEmpty = 'لا توجد أذكار في هذا القسم';
  static const String azkarCategoriesEmptyTitle = 'أضف أول قسم';
  static const String azkarCategoriesEmptyMessage =
      'أنشئ قسمك الأول وابدأ العدّ.';
  static const String azkarExitDialogTitle = 'الخروج من القراءة';
  static const String azkarExitDialogMessage =
      'هل تريد الخروج؟ ستفقد تقدمك الحالي في الأذكار.';
  static const String azkarCompletedMessage =
      'لقد أتممت جميع الأذكار بنجاح، جعلها الله في ميزان حسناتك';

  // Azkar sharing
  static const String zikrCopyError = 'تعذّر نسخ الذكر';
  static const String tasbeehCopyError = 'تعذّر نسخ السبحة';
  static const String zikrVirtue = 'فضل الذكر';
  static const String zikrVirtueHint = 'اكتب فضل الذكر $optionalFieldMark';
  static String readAzkarCount(int completed, int total) =>
      'قرأت $completed من $total';

  // Custom Azkar
  static const String customZikr = 'ذكر مخصص';
  static const String customAzkar = 'الأذكار المخصصة';
  static const String noCustomAzkarYet = 'لا توجد أذكار مخصصة بعد';
  static const String addCustomAzkar = 'إنشاء قسم';
  static const String manageCustomAzkar = 'إدارة الأذكار';
  static const String editAzkar = 'تعديل الأذكار';
  static const String azkarOptions = 'خيارات الأذكار';
  static const String restoreOriginal = 'استعادة الأصل';
  static const String unsavedChangesDialogTitle = 'تغييرات غير محفوظة';
  static const String unsavedChangesDialogMessage =
      'هل تريد الخروج دون حفظ التعديلات؟';
  static const String unsavedChangesConfirm = 'خروج';
  static const String unsavedChangesCancel = 'البقاء';
  static const String azkarName = 'اسم قسم الأذكار';
  static const String azkarNameHint = 'مثال: أذكار الصباح';
  static const String azkarNameRequired = 'اسم القسم مطلوب';
  static const String addZikr = 'إضافة ذكر';
  static const String reorderZikrHint = 'اضغط مطوّلًا لإعادة الترتيب';
  static const String editZikr = 'تعديل الذكر';
  static const String deleteZikr = 'حذف الذكر';
  static const String deleteCustomAzkarDialogTitle = 'حذف القسم';
  static const String deleteCustomAzkarDialogMessage =
      'هل تريد حذف هذا القسم نهائيًا؟';
  static const String deleteItemDialogMessage =
      'هل تريد حذف هذا الذكر من القائمة؟';
  static const String delete = 'حذف';
  static const String cancel = 'إلغاء';
  static const String close = 'إغلاق';
  static const String save = 'حفظ';
  static const String zikrText = 'نص الذكر';
  static const String zikrTextHint = 'اكتب نص الذكر';
  static const String zikrTextRequired = 'نص الذكر مطلوب';
  static const String targetCount = 'العدد المستهدف';
  static const String targetCountHint = 'مثال: 33';
  static const String targetCountRequired = 'العدد المستهدف مطلوب';
  static const String targetCountGreaterThanZero =
      'العدد يجب أن يكون أكبر من صفر';
  static const String azkarSavedSuccess = 'تم حفظ القسم بنجاح';
  static const String customAzkarDeletedSuccess = 'تم حذف القسم بنجاح';
  static const String resetCounter = 'تصفير العداد';
  static const String decrementOne = 'إنقاص واحد';
  static const String editTargetCount = 'تعديل الهدف';
  static const String restoreCategoryDialogTitle = 'استعادة القسم';
  static const String restoreCategoryDialogMessage =
      'هل تريد استعادة المحتوى الأصلي وحذف التعديلات؟';
  static String azkarCountLabel(int count) => 'عدد الأذكار: $count';

  // Azkar reminders
  static const String azkarReminder = 'التذكير';
  static const String azkarReminderTime = 'وقت التذكير';
  static const String azkarReminderSelectTime = 'اختر الوقت';
  static const String azkarReminderDays = 'أيام التكرار';
  static String azkarReminderBody(String category) => 'تذكير $category';
  static const String azkarReminderLimitReached =
      'يمكنك إضافة تذكير لخمسة أقسام كحد أقصى';
  static const String azkarReminderLoadError = 'تعذّر تحميل التذكيرات';
  static const String azkarReminderSaveError = 'تعذّر حفظ التذكير';
  static const String azkarReminderDeleteError = 'تعذّر حذف التذكير';
  static const String azkarReminderCategoryDeleteError =
      'تعذّر حذف تذكيرات القسم';

  // Reading settings
  static const String readingSettingsTitle = 'إعدادات القراءة';
  static const String fontSize = 'حجم الخط';
  static const String fontSmall = 'صغير';
  static const String fontLarge = 'كبير';
  static const String saveSettingsError = 'تعذّر حفظ إعدادات القراءة';
  static const String loadSettingsError = 'تعذّر تحميل إعدادات القراءة';
  static const String hapticFeedback = 'اهتزاز العداد';
  static const String volumeButtonCount = 'العد بأزرار الصوت';
  static const String volumeButtonCountUnsupported =
      'متاح على أجهزة Android فقط';

  // Tasbeeh
  static const String tasbeehTitle = 'السبحة';
  static const String tasbeehPresetIstighfar = 'أستغفر الله';
  static const String tasbeehPresetAlhamdulillah = 'الحمد للّه';
  static const String tasbeehPresetSubhanAllah = 'سبحان الله';
  static const String tasbeehListTitle = 'قائمة السبح';
  static const String continueCounting = 'متابعة التسبيح';
  static const String addTasbeeh = 'إنشاء سبحة';
  static const String tasbeehChange = 'تغيير';
  static const String tasbeehHint = 'اختر ذكر';
  static const String editTasbeeh = 'تعديل السبحة';
  static const String deleteTasbeeh = 'حذف السبحة';
  static const String deleteTasbeehDialogMessage =
      'هل تريد حذف هذه السبحة نهائيًا؟';
  static const String tasbeehName = 'نص السبحة';
  static const String tasbeehNameHint = 'مثال: سبحان الله';
  static const String tasbeehNameRequired = 'نص السبحة مطلوب';
  static const String tasbeehTargetHint = 'اتركه فارغًا للعد الحر';
  static String tasbeehTargetMaxError(int max) => 'الحد الأقصى للعدد هو $max';
  static const String tasbeehEmpty = 'لا توجد سبح محفوظة';
  static const String tasbeehLoadError = 'تعذّر تحميل السبح';
  static const String tasbeehSaveError = 'تعذّر حفظ السبحة';
  static const String tasbeehDeleteError = 'تعذّر حذف السبحة';

  // Counters
  // (Counters format Western digits directly; no helper wrapper.)

  // Weekdays
  static const String daySaturday = 'السبت';
  static const String daySunday = 'الأحد';
  static const String dayMonday = 'الاثنين';
  static const String dayTuesday = 'الثلاثاء';
  static const String dayWednesday = 'الأربعاء';
  static const String dayThursday = 'الخميس';
  static const String dayFriday = 'الجمعة';

  // Fields
  static const String requiredField = 'حقل مطلوب';
  static String tooShortText(int min) =>
      'النص قصير جدًا، الحد الأدنى $min أحرف';
  static const String arabicLettersRequired = 'اكتب حروفًا عربية صحيحة';
  static const String categoryNameDuplicate = 'يوجد قسم بهذا الاسم';
  static const String tasbeehTextDuplicate = 'يوجد سبحة بنفس النص';
  static const String requiredFieldMark = '*';
  static const String optionalFieldMark = '(اختياري)';
  static String charCounter(int currentLength, int maxLength) =>
      '$currentLength / $maxLength';

  // Semantics
  static const String remainingCounterLabel = 'العدد المتبقي للتكرار';
  static const String completed = 'تم الانتهاء';
  static const String tapToCount = 'اضغط للعد واحتساب التكرار';
  static String zikrLabel(String text) => 'ذكر: $text';
  static String remainingCountOfTotal(int remaining, int total) =>
      'متبقي $remaining من $total';

  // Permissions
  static const String openSettings = 'فتح الإعدادات';
  static const String permissionDeniedOpenSettings =
      'اضغط «فتح الإعدادات» أولًا.';
  static const String permissionDeniedPermissions =
      'اختر «الأذونات» من صفحة التطبيق.';
  static const String permissionDeniedAllow =
      'اختر «السماح» ثم ارجع إلى التطبيق.';

  // Notifications
  static const String notificationChannelName = 'التنبيهات';
  static const String notificationChannelDescription = 'تذكيرات التطبيق';
  static const String notificationPermissionTitle = 'نحتاج إلى إذن الإشعارات';
  static const String notificationPermissionStep =
      'اضغط «السماح» عند ظهور الطلب.';
  static const String notificationAllow = 'السماح بالإشعارات';
  static const String exactAlarmTitle = 'السماح بالتنبيهات الدقيقة';
  static const String exactAlarmMessage =
      'اضغط «فتح إعدادات التنبيهات الدقيقة» ثم اسمح للتطبيق بضبط المنبهات والتذكيرات.';
  static const String batteryOptimizationTitle = 'إيقاف تحسين البطارية';
  static const String batteryOptimizationStep =
      'اضغط «فتح إعدادات البطارية» ثم اختر «عدم تحسين البطارية» وارجع إلى التطبيق.';
  static const String batteryOptimizationAction = 'فتح إعدادات البطارية';
  static const String notificationPermissionError = 'تعذّر طلب إذن الإشعارات';
  static const String notificationScheduleError = 'تعذّر جدولة التنبيه';
  static const String notificationLimitReached =
      'تم الوصول إلى الحد الأقصى للتنبيهات';
  static const String notificationBatteryOptimizationError =
      'تعذّر التحقق من إعدادات تحسين البطارية';
  static const String notificationBatteryOptimizationDenied =
      'لم يُمنح استثناء تحسين البطارية';
  static const String notificationDeniedTitle = 'تم رفض إذن الإشعارات';
  static const String notificationDeniedSearch =
      'ابحث عن «الإشعارات» واضغط عليه.';
  static const String exactAlarmAction = 'فتح إعدادات التنبيهات الدقيقة';

  // Clipboard
  static const String clipboardCopyError = 'تعذّر نسخ النص';

  // States
  static const String errorWidgetTitle = 'عذرًا، حدث خطأ';
  static const String tryAgain = 'حاول مرة أخرى';
  static const String startupFailureMessage =
      'تعذّر بدء التطبيق. أعد فتح التطبيق ثم حاول مرة أخرى.';
  static const String emptyTitle = 'لا يوجد محتوى';

  // Location
  static const String locationPermissionDeniedTitle = 'تم رفض إذن الموقع';
  static const String locationUnavailableTitle = 'تعذّر تحديد موقعك';
  static const String locationSettingsError = 'تعذّر فتح إعدادات الموقع';

  // Qibla
  static const String qiblaHeader = 'القبلة';
  static const String qiblaPermissionTitle = 'نحتاج إلى إذن الموقع';
  static const String qiblaPermissionStep1 = 'اضغط «السماح بالموقع».';
  static const String qiblaPermissionStep2 =
      'اختر «السماح أثناء استخدام التطبيق».';
  static const String qiblaAllow = 'السماح بالموقع';
  static const String qiblaDeniedStep3 = 'ابحث عن «الموقع» واضغط عليه.';
  static const String qiblaFailedStep1 =
      'اسحب من أعلى الشاشة، فعّل «الموقع»، ثم ارجع إلى التطبيق.';
  static const String qiblaFailedStep2 =
      'أو اضغط «فتح إعدادات الموقع»، فعّل خدمة الموقع، ثم ارجع. سيُعاد حساب الاتجاه تلقائيًا.';
  static const String qiblaOpenLocationSettings = 'فتح إعدادات الموقع';
  static const String qiblaUnsupportedTitle = 'جهازك لا يدعم البوصلة';
  static const String qiblaUnsupportedMessage =
      'لا يمكن استخدام هذه الميزة على هذا الجهاز.';
  static const String qiblaFacing = 'أنت تواجه القبلة';
  static const String qiblaHoldInDirection = 'ثبّت هاتفك في هذا الاتجاه بهدوء.';
  static const String qiblaTurnRight = 'استدر نحو اليمين';
  static const String qiblaTurnLeft = 'استدر نحو اليسار';
  static const String qiblaTurnGuidance = 'واصل الدوران ببطء حتى تواجه القبلة.';
  static const String qiblaWaitingForHeading = 'بانتظار قراءة البوصلة';
  static const String qiblaWaitingForHeadingGuidance =
      'أمسك الهاتف بحرية وحرّكه بلطف حتى تبدأ البوصلة بالقراءة.';
  static const String qiblaCompassSemantics = 'بوصلة اتجاه القبلة';
  static const String qiblaLowAccuracy = 'دقة البوصلة منخفضة';
  static const String qiblaPlaceFlat = 'ضع الهاتف على سطح مستوٍ';
  static const String qiblaFlatSurfaceGuidance =
      'ضعه مستويًا وأبعده عن المعادن.';
  static String qiblaDegreesLabel(int degrees) => '$degrees°';
  static const String qiblaHelpTitle = 'إرشادات القبلة';
  static const String qiblaHelpStepFlat =
      'ضع الهاتف على سطح مستوٍ بعيدًا عن المعادن.';
  static const String qiblaHelpStepRotate =
      'أبقِ الهاتف مستويًا وأدِره حول نفسه حتى تشير الإبرة إلى الكعبة.';
  static const String qiblaHelpStepFacing =
      'عندما تضيء العلامات تظهر رسالة «$qiblaFacing».';

  // Salawat repeat
  static const String salawatRepeatTitle = 'الصلاة على النبي';
  static const String salawatRepeatEnableTitle = 'تفعيل التذكير';
  static const String salawatRepeatHomeHint = 'تذكير متكرر بصوت تختاره';
  static const String salawatRepeatSoundSection = 'الصوت';
  static String salawatRepeatSoundLabel(int number) => 'الصوت $number';
  static const String salawatRepeatPreview = 'تجربة الصوت';
  static const String salawatRepeatPreviewStop = 'إيقاف التجربة';
  static const String salawatRepeatMinuteUnit = 'دقيقة';
  static String salawatRepeatIntervalValue(int minutes) =>
      '$minutes $salawatRepeatMinuteUnit';
  static String salawatRepeatIntervalEvery(int minutes) =>
      'كل $minutes $salawatRepeatMinuteUnit';
  static const String salawatRepeatIntervalDecrease = 'تقليل الفاصل';
  static const String salawatRepeatIntervalIncrease = 'زيادة الفاصل';
  static const String salawatRepeatIntervalTitle = 'تكرار التنبيه';
  static const String salawatRepeatWindowSection = 'فترة التفعيل';
  static const String salawatRepeatWindowAllDay = 'طوال اليوم';
  static const String salawatRepeatWindowTenToTen = 'من 10 صباحًا إلى 10 مساءً';
  static const String salawatRepeatWindowCustom = 'تحديد وقت مخصص';
  static const String salawatRepeatSaved = 'تم حفظ التغييرات';
  static String salawatRepeatCustomSummary(String start, String end) =>
      '$start إلى $end';
  static const String salawatRepeatNotificationBody = 'تذكير الصلاة على النبي';
  static const String salawatRepeatConfirmTitle = 'تم حفظ التذكير';
  static String salawatRepeatConfirmBody(
    String sound,
    String interval,
    String window,
  ) => '$sound · $interval · $window';
  static const String salawatRepeatLoadError = 'تعذّر تحميل التذكير';
  static const String salawatRepeatPreviewError = 'تعذّر تشغيل الصوت';
  static const String salawatRepeatConfirmError = 'تعذّر إظهار تأكيد الحفظ';
  static const String salawatRepeatToggleLabel = 'تشغيل تذكير الصلاة على النبي';
  static const String salawatRepeatPermissionSheetTitle = 'أذونات التذكير';
  static const String salawatRepeatPermissionSheetBody =
      'ليصلك التذكير والتطبيق مغلق نحتاج الإشعارات والتنبيهات الدقيقة وإيقاف تحسين البطارية.';
  static const String salawatRepeatStartTime = 'من';
  static const String salawatRepeatEndTime = 'إلى';
  static const String salawatRepeatCustomWindowInvalid =
      'وقت البداية ووقت النهاية يجب أن يكونا مختلفين.';

  // Maktaba
  static const String maktabaTitle = 'المكتبة الإسلامية';
  static const String maktabaContinue = 'أكمل';
  static const String maktabaIndex = 'فهرس';
  static const String maktabaBookmarks = 'فواصل';
  static const String maktabaMyBooks = 'كتبي';
  static const String maktabaAllBooks = 'الكل';
  static const String maktabaSearchHint = 'ابحث بعنوان الكتاب أو المؤلف';
  static const String maktabaLoadError = 'تعذّر تحميل المكتبة';
  static const String maktabaBooksLoadError = 'تعذّر تحميل الكتب';
  static const String maktabaOffline = 'لا يوجد اتصال بالإنترنت';
  static const String maktabaNoBooks = 'لا توجد كتب في هذا التصنيف';
  static const String maktabaNoStartedBooks = 'لم تبدأ قراءة أي كتاب بعد';
  static const String maktabaReaderEmpty = 'لا يوجد نص في هذا الموضع';
  static const String maktabaDetails = 'التفاصيل';
  static const String maktabaBookmark = 'فاصل';
  static const String maktabaBookmarkSaved = 'فاصل محفوظ';
  static const String maktabaCollapse = 'طي';
  static const String maktabaContinueReading = 'أكمل قراءة';
  static const String maktabaSectionsTitle = 'أقسام الكتاب';
  // Heading prefix that opens a section in the contents tree
  static const String maktabaContentsSectionPrefix = 'كتاب';
  static const String maktabaContentsLooseTitle = 'مقدمة الكتاب';
  static const String maktabaNoSections = 'لا توجد أقسام لهذا الكتاب';
  static const String maktabaEndOfBook = 'تمّ الكتاب';
  static const String maktabaBackToBooks = 'العودة إلى الفهرس';
  static const String maktabaFontPreview = 'الحمد لله رب العالمين';
  static const String maktabaBookmarksEmpty = 'لم تحفظ فاصلًا بعد';
  static const String maktabaBookmarksHint =
      'اضغط «فاصل» في القارئ لحفظ صفحتك.';
  static const String maktabaRemoveStartedDialogTitle =
      'إزالة من متابعة القراءة؟';
  static const String maktabaRemove = 'إزالة';
  static const String maktabaBookmarkAdded = 'حُفظ الفاصل';
  static const String maktabaBookmarkRemoved = 'أُلغي الفاصل';
  static const String maktabaBookmarkSaveError = 'تعذّر حفظ الفاصل';
  static const String maktabaFontSizeSaveError = 'تعذّر حفظ حجم الخط';
  static String maktabaRemoveStartedMessage(String title) =>
      'ستُزال «$title» من القائمة، ويبقى موضع القراءة محفوظًا.';
  static String maktabaAuthorDeath(int year) => 'ت $yearهـ';
  static String maktabaChaptersCount(int count) => '$count باب';
  static String maktabaOpenBook(String title) => 'فتح «$title»';
  static String maktabaBookProgress(int percent) => 'أُنجز $percent٪';
  static String maktabaBookmarkPage(int page) => 'صفحة $page';
  static String maktabaFontSizeValue(int size) => '$size';
  static String maktabaInfoSource(String source) => 'المصدر: $source';
  static String maktabaInfoLicense(String license) => 'الترخيص: $license';

  // Maktaba categories
  static const String maktabaCategoryHadith = 'حديث';
  static const String maktabaCategoryFiqh = 'فقه';
  static const String maktabaCategoryAqeedah = 'عقيدة';
  static const String maktabaCategorySeerah = 'سيرة';
  static const String maktabaCategoryTarajim = 'تراجم';
  static const String maktabaCategoryHistory = 'تاريخ';
  static const String maktabaCategoryLanguage = 'لغة';
  static const String maktabaCategoryAdab = 'أدب';
  static const String maktabaCategoryAkhlaq = 'أخلاق';
  static const String maktabaCategoryTurath = 'تراث';

  // Help
  static const String helpGuide = 'الإرشادات';
  static const String helpGotIt = 'فهمت';
}
