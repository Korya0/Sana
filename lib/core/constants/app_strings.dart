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
      'فعّل «التمرير التلقائي» لتحريك الصفحة لأعلى بهدوء أثناء القراءة.';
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
  static const String microphoneDeniedStep3 =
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
  static String zikrCopyText({
    required String categoryTitle,
    required String zikrText,
    String? description,
  }) {
    final trimmedDescription = description?.trim();
    final sections = [
      '«$categoryTitle»',
      '«$zikrText»',
      if (trimmedDescription != null && trimmedDescription.isNotEmpty)
        '«$zikrVirtue: $trimmedDescription»',
    ];
    return sections.join('\n\n');
  }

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

  static String weekdayLabel(int weekday) => switch (weekday) {
    1 => dayMonday,
    2 => dayTuesday,
    3 => dayWednesday,
    4 => dayThursday,
    5 => dayFriday,
    6 => daySaturday,
    7 => daySunday,
    _ => dayMonday,
  };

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
  static const String permissionDeniedStep1 = 'اضغط «فتح الإعدادات» أولًا.';
  static const String permissionDeniedStep2 =
      'اختر «الأذونات» من صفحة التطبيق.';
  static const String permissionDeniedStep4 =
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
  static const String notificationDeniedStep3 =
      'ابحث عن «الإشعارات» واضغط عليه.';
  static const String exactAlarmAction = 'فتح إعدادات التنبيهات الدقيقة';

  // Clipboard
  static const String clipboardCopyError = 'تعذّر نسخ النص';

  // States
  static const String errorWidgetTitle = 'عذرًا، حدث خطأ';
  static const String tryAgain = 'حاول مرة أخرى';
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

  // Dhikr repeat
  static const String dhikrRepeatTitle = 'الصلاة على النبي';
  static const String dhikrRepeatHomeHint = 'تذكير متكرر بصوت تختاره';
  static const String dhikrRepeatSlotsTitle = 'الأماكن المستخدمة';
  static String dhikrRepeatSlotsUsed(int used, int total) =>
      '$used من $total للتطبيق كله';
  static String dhikrRepeatSlotsRing(int used) => '$used';
  static const String dhikrRepeatSoundSection = 'الصوت';
  static String dhikrRepeatSoundCount(int count) => '$count أصوات';
  static String dhikrRepeatSoundLabel(int number) => 'الصوت $number';
  static String dhikrRepeatSoundDuration(double seconds) =>
      '${seconds.toStringAsFixed(1)} ث';
  static const String dhikrRepeatPreview = 'تجربة الصوت';
  static const String dhikrRepeatPreviewStop = 'إيقاف التجربة';
  static const String dhikrRepeatIntervalSection = 'الفاصل';
  static const String dhikrRepeatIntervalQuestion = 'كل كم دقيقة يصلك التذكير';
  static String dhikrRepeatIntervalValue(int minutes) => '$minutes دقيقة';
  static String dhikrRepeatIntervalEvery(int minutes) => 'كل $minutes دقيقة';
  static const String dhikrRepeatIntervalDecrease = 'تقليل الفاصل';
  static const String dhikrRepeatIntervalIncrease = 'زيادة الفاصل';
  static const String dhikrRepeatIntervalHint =
      'من 15 إلى 120 دقيقة بخطوة 5 دقائق. الحفظ تلقائي.';
  static const String dhikrRepeatWindowSection = 'فترة التفعيل';
  static const String dhikrRepeatWindowHint =
      'تتوقف السلسلة عند نهاية الفترة وتعود مع بدايتها.';
  static const String dhikrRepeatWindowAllDay = 'طوال اليوم';
  static const String dhikrRepeatWindowTenToTen = 'من 10 صباحًا إلى 10 مساءً';
  static const String dhikrRepeatWindowCustom = 'تحديد وقت مخصص';
  static const String dhikrRepeatNextLabel = 'مفعّل · التالي';
  static String dhikrRepeatNextAt(String time) => 'مفعّل · التالي $time';
  static const String dhikrRepeatDisabledHint = 'موقوف · فعّل التذكير ليصلك';
  static const String dhikrRepeatSaved = 'تم حفظ التغييرات';
  static String dhikrRepeatPausedUntil(String time) =>
      'مفعّل · متوقف ويعود $time';
  static String dhikrRepeatCustomSummary(String start, String end) =>
      '$start إلى $end';
  static const String dhikrRepeatManageReminders = 'إدارة التذكيرات';
  static const String dhikrRepeatLimitBody =
      'أوقف تذكيرًا آخر لتوفير مكان. خمسة أماكن محفوظة للأذان.';
  static const String dhikrRepeatNotificationTitle = 'الصلاة على النبي';
  static const String dhikrRepeatNotificationBody = 'تذكير الصلاة على النبي';
  static const String dhikrRepeatConfirmTitle = 'تم حفظ التذكير';
  static String dhikrRepeatConfirmBody(
    String sound,
    String interval,
    String window,
  ) => '$sound · $interval · $window';
  static const String dhikrRepeatChannelName = 'تكرار الذكر';
  static const String dhikrRepeatLoadError = 'تعذّر تحميل التذكير';
  static const String dhikrRepeatSaveError = 'تعذّر حفظ التذكير';
  static const String dhikrRepeatPreviewError = 'تعذّر تشغيل الصوت';
  static const String dhikrRepeatToggleLabel = 'تشغيل تذكير الصلاة على النبي';
  static const String dhikrRepeatOpen = 'فتح';
  static const String dhikrRepeatPermissionNotificationAsk =
      'إذن الإشعارات مطلوب';
  static const String dhikrRepeatPermissionNotificationDenied =
      'إذن الإشعارات غير ممنوح';
  static const String dhikrRepeatPermissionNotificationBody =
      'بدون الإذن لن يصلك تذكير';
  static const String dhikrRepeatPermissionExactBody =
      'بدونه قد يتأخر التذكير دقائق';
  static const String dhikrRepeatPermissionBatteryBody =
      'بعض الهواتف توقف التذكيرات المتكررة';
  static const String dhikrRepeatInfoTitle = 'عن التذكير';
  static const String dhikrRepeatInfoBody1 =
      'تذكير متكرر بالصلاة على النبي يعمل والتطبيق مغلق.';
  static const String dhikrRepeatInfoBody2 =
      'تختار الصوت من ثلاثة أصوات، والفاصل بين 15 و120 دقيقة.';
  static const String dhikrRepeatInfoBody3 =
      'الحفظ تلقائي، والسلسلة تتوقف عند نهاية الفترة وتعود مع بدايتها.';
  static const String dhikrRepeatStartTime = 'من';
  static const String dhikrRepeatEndTime = 'إلى';

  // Help
  static const String helpGuide = 'الإرشادات';
  static const String helpGotIt = 'فهمت';
}
