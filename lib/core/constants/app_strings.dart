class AppStrings {
  const AppStrings._();

  // App
  static const String appName = 'سَـنَـا';
  static const String pageNotFound = 'تعذّر فتح الصفحة';

  // Navigation
  static const String homeTab = 'الرئيسية';
  static const String adhkarTab = 'الأذكار';
  static const String settingsTab = 'الإعدادات';

  // Quran
  static const String quranInitError = 'تعذّر تجهيز المصحف';
  static const String quranStartReading = 'ابدأ قراءة';
  static const String quranReadingTitle = 'قراءة القرآن';
  static const String islamicToolsSection = 'الأدوات الإسلامية';
  static const String quranIndex = 'الفهرس';
  static const String quranSearch = 'البحث';
  static const String quranBookmarks = 'الفواصل';
  static const String quranAudio = 'صوت';
  static const String quranTafsir = 'تفسير';
  static const String quranCopy = 'نسخ';
  static const String quranTasmeeEnabled = 'تسميع مفعل';
  static const String quranTasmeeDisabled = 'تسميع معطل';
  static const String quranAutoScrollEnabled = 'التمرير مفعل';
  static const String quranAutoScrollDisabled = 'التمرير معطل';
  static const String quranFonts = 'الخطوط';
  static const String microphonePermissionTitle = 'نحتاج إلى إذن الميكروفون';
  static const String microphonePermissionStep =
      'اسمح باستخدام الميكروفون لتشغيل وضع التسميع وتقييم التلاوة.';
  static const String microphoneAllow = 'السماح بالميكروفون';
  static const String microphoneDeniedTitle = 'تم رفض إذن الميكروفون';
  static const String microphoneDeniedStep1 = 'اضغط «فتح الإعدادات» أولًا.';
  static const String microphoneDeniedStep2 =
      'اختر «الأذونات» من صفحة التطبيق.';
  static const String microphoneDeniedStep3 =
      'ابحث عن «الميكروفون» واضغط عليه.';
  static const String microphoneDeniedStep4 =
      'اختر «السماح» ثم ارجع إلى التطبيق.';
  static const String microphoneOpenSettings = 'فتح إعدادات الميكروفون';
  static const String microphonePermissionError =
      'تعذّر التحقق من إذن الميكروفون أو طلبه';
  static const String microphoneSettingsError =
      'تعذّر فتح إعدادات إذن الميكروفون';
  static const String generalAppearance = 'المظهر العام';
  static const String themeSystem = 'نظام';
  static const String themeLight = 'فاتح';
  static const String themeDark = 'داكن';

  // Azkar & Tasbeeh
  static const String azkarHeader = 'الأذكار';
  static const String azkarLoadError = 'تعذّر تحميل الأذكار';
  static const String azkarSaveError = 'تعذّر حفظ الأذكار';
  static const String azkarDeleteError = 'تعذّر حذف الأذكار';
  static const String azkarEmpty = 'لا توجد أذكار في هذا القسم';
  static const String azkarCategoriesEmpty = 'لا توجد أقسام';
  static const String azkarExitDialogTitle = 'تنبيه';
  static const String azkarExitDialogMessage =
      'هل تريد الخروج؟ ستفقد تقدمك الحالي في الأذكار';
  static const String azkarCompletedMessage =
      'لقد أتممت جميع الأذكار بنجاح، جعلها الله في ميزان حسناتك';
  static const String azkarHomeOptions = 'خيارات';
  static const String loading = 'جارٍ التحميل...';
  static const String back = 'رجوع';

  // Azkar sharing
  static const String copyZikrText = 'نسخ النص';
  static const String zikrCopyError = 'تعذّر نسخ الذكر';
  static const String zikrVirtue = 'فضل الذكر';
  static const String zikrVirtueHint = 'اكتب فضل الذكر (اختياري)';
  static String zikrCopyText({
    required String categoryTitle,
    required String zikrText,
    String? description,
  }) {
    final trimmedDescription = description?.trim();
    final sections = [
      '« $categoryTitle »',
      '« $zikrText »',
      if (trimmedDescription != null && trimmedDescription.isNotEmpty)
        '« $zikrVirtue: $trimmedDescription »',
    ];
    return sections.join('\n\n');
  }

  // Custom Azkar
  static const String customZikr = 'ذكر مخصص';
  static const String customAzkar = 'الأذكار المخصصة';
  static const String noCustomAzkarYet = 'لا توجد أذكار مخصصة بعد';
  static const String addCustomAzkar = 'إنشاء أذكار';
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
  static const String reorderZikrHint = 'اضغط مطولاً لإعادة الترتيب';
  static const String editZikr = 'تعديل الذكر';
  static const String deleteZikr = 'حذف الذكر';
  static const String deleteCustomAzkarDialogTitle = 'حذف الأذكار';
  static const String deleteCustomAzkarDialogMessage =
      'هل تريد حذف هذه الأذكار نهائيًا؟';
  static const String deleteItemDialogTitle = 'حذف الذكر';
  static const String deleteItemDialogMessage =
      'هل تريد حذف هذا الذكر من القائمة؟';
  static const String delete = 'حذف';
  static const String cancel = 'إلغاء';
  static const String close = 'إغلاق';
  static const String save = 'حفظ';
  static const String zikrText = 'نص الذكر';
  static const String zikrTextHint = 'اكتب نص الذكر هنا';
  static const String zikrTextRequired = 'نص الذكر مطلوب';
  static const String targetCount = 'العدد المستهدف';
  static const String targetCountHint = 'مثال: 33';
  static const String targetCountRequired = 'العدد المستهدف مطلوب';
  static const String targetCountGreaterThanZero =
      'العدد يجب أن يكون أكبر من صفر';
  static const String azkarSavedSuccess = 'تم حفظ الأذكار بنجاح';
  static const String customAzkarDeletedSuccess = 'تم حذف الأذكار بنجاح';
  static const String resetCounter = 'تصفير العداد';
  static const String decrementOne = 'ناقص واحد';
  static const String editTargetCount = 'تعديل الهدف';
  static const String restoreCategoryDialogTitle = 'استعادة الأذكار';
  static const String restoreCategoryDialogMessage =
      'هل تريد استعادة الأذكار الأصلية وحذف التعديلات؟';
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
  static const String azkarTasbeehSettingsTitle = 'إعدادات القراءة';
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
  static const String chooseOrAddCustomTasbeeh = 'السبحة المخصصة';
  static const String tasbeehPresetIstighfar = 'أستغفر الله';
  static const String tasbeehPresetAlhamdulillah = 'الحمد للّه';
  static const String tasbeehPresetSubhanAllah = 'سبحان الله';
  static const String allTasbeeh = 'كل السبح';
  static const String tasbeehListTitle = 'قائمة السبح';
  static const String chooseTasbeeh = 'اضغط لاختيار السبحة';
  static const String continueCounting = 'متابعة التسبيح';
  static const String addTasbeeh = 'إنشاء سبحة';
  static const String editTasbeeh = 'تعديل السبحة';
  static const String deleteTasbeeh = 'حذف السبحة';
  static const String deleteTasbeehDialogTitle = 'حذف السبحة';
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
  static String counterValue(int value) => '$value';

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
  static const String completedRepetitions = 'تم الانتهاء من التكرار';
  static const String tapToCount = 'انقر للعد واحتساب التكرار';
  static String zikrLabel(String text) => 'ذكر: $text';
  static String tasbeehSelectorSemantics(String text) =>
      '$chooseTasbeeh: $text';
  static String remainingCountOfTotal(int remaining, int total) =>
      'متبقي $remaining من $total';

  // Notifications
  static const String notificationChannelName = 'التنبيهات';
  static const String notificationChannelDescription = 'تذكيرات التطبيق';
  static const String notificationPermissionTitle = 'نحتاج إلى إذن الإشعارات';
  static const String notificationPermissionStep =
      'اضغط «السماح» عند ظهور الطلب';
  static const String notificationAllow = 'السماح بالإشعارات';
  static const String exactAlarmTitle = 'السماح بالتنبيهات الدقيقة';
  static const String exactAlarmMessage =
      'افتح «الأذونات» ثم اسمح للتطبيق بضبط المنبهات والتذكيرات.';
  static const String batteryOptimizationTitle =
      'لضمان وصول التنبيهات في وقتها';
  static const String batteryOptimizationStep =
      'اختر «عدم تحسين البطارية» ثم ارجع إلى التطبيق.';
  static const String batteryOptimizationAction = 'فتح إعدادات البطارية';
  static const String notificationPermissionError = 'تعذّر طلب إذن الإشعارات';
  static const String notificationScheduleError = 'تعذّر جدولة التنبيه';
  static const String notificationDeniedTitle = 'تم رفض إذن الإشعارات';
  static const String notificationDeniedStep1 = 'اضغط «فتح الإعدادات» أولًا.';
  static const String notificationDeniedStep2 =
      'اختر «الأذونات» من صفحة التطبيق.';
  static const String notificationDeniedStep3 =
      'ابحث عن «الإشعارات» واضغط عليه.';
  static const String notificationDeniedStep4 =
      'اختر «السماح» ثم ارجع إلى التطبيق.';
  static const String notificationOpenSettings = 'فتح إعدادات الإشعارات';
  static const String exactAlarmAction = 'فتح إعدادات التنبيهات الدقيقة';

  // States
  static const String errorWidgetTitle = 'عذرًا، حدث خطأ';
  static const String tryAgain = 'حاول مرة أخرى';
  static const String emptyTitle = 'لا يوجد محتوى';

  // Qibla
  static const String qiblaHeader = 'القبلة';
  static const String qiblaPermissionTitle = 'نحتاج إلى موقعك الحالي';
  static const String qiblaPermissionStep1 = 'اضغط زر «السماح بالوصول للموقع»';
  static const String qiblaPermissionStep2 =
      'اختر «السماح أثناء استخدام التطبيق»';
  static const String qiblaAllow = 'السماح بالوصول للموقع';
  static const String qiblaDeniedTitle = 'تم رفض إذن الموقع';
  static const String qiblaDeniedStep1 = 'اضغط على زر «فتح الإعدادات» أولًا.';
  static const String qiblaDeniedStep2 = 'اختر «الأذونات» من صفحة التطبيق.';
  static const String qiblaDeniedStep3 = 'ابحث عن «الموقع» واضغط عليه.';
  static const String qiblaDeniedStep4 = 'اختر «السماح» ثم ارجع إلى التطبيق.';
  static const String qiblaOpenSettings = 'فتح الإعدادات';
  static const String qiblaFailedTitle = 'تعذّر تحديد موقعك';
  static const String qiblaFailedStep1 =
      'اسحب شريط الإشعارات، فعّل «الموقع»، ثم ارجع إلى التطبيق.';
  static const String qiblaFailedStep2 =
      'أو اضغط «فتح إعدادات الموقع»، فعّل خدمة الموقع، ثم ارجع. سيُعاد حساب الاتجاه تلقائيًا.';
  static const String qiblaOpenLocationSettings = 'فتح إعدادات الموقع';
  static const String qiblaUnsupportedTitle = 'جهازك لا يدعم البوصلة';
  static const String qiblaUnsupportedMessage =
      'جهازك لا يدعم حساس البوصلة، لذا لا يمكن استخدام هذه الميزة.';
  static const String qiblaFacing = 'أنت تواجه القبلة';
  static const String qiblaHoldInDirection =
      'ثبّت هاتفك في هذا الاتجاه ولا تحرّكه كثيرًا حتى تستقر البوصلة.';
  static const String qiblaTurnRight = 'استدر نحو اليمين';
  static const String qiblaTurnLeft = 'استدر نحو اليسار';
  static const String qiblaLowAccuracy = 'دقة البوصلة منخفضة';
  static const String qiblaPlaceFlat = 'ضع الهاتف على سطح مستوٍ';
  static const String qiblaFlatSurfaceGuidance =
      'ضع الهاتف على سطح مستوٍ وأبعده عن المعادن لتكون القراءة دقيقة.';
  static String qiblaRemainingDegrees(int degrees) =>
      'متبقي $degrees° تقريبًا. واصل الدوران ببطء حتى تواجه القبلة.';

  // Zakat
  static const String zakatLoadError = 'تعذّر تحميل بيانات الزكاة';
  static const String zakatSaveError = 'تعذّر حفظ بيانات الزكاة';
  static const String zakatPriceFetchError = 'تعذّر تحديث أسعار المعادن';
  static const String zakatTitle = 'الزكاة';
  static const String zakatHomeSubtitle = 'احسب زكاة مالك ومحاصيلك';
  static const String zakatOpenCalculator = 'احسب زكاتك';
  static const String zakatTotalLabel = 'زكاتك المستحقة';
  static const String zakatTotalTapHint = 'اضغط للتفصيل';
  static const String zakatCurrency = 'ج.م';
  static const String zakatGrams = 'جرام';
  static const String zakatKg = 'كجم';
  static const String zakatAdd = 'اضغط للملء';
  static const String zakatCopyTotal = 'نسخ الرقم';
  static String zakatCopySuccess(String amount) => 'تم نسخ الرقم: $amount';
  static const String zakatCopyError = 'تعذّر نسخ الرقم';
  static const String zakatClearTitle = 'تفريغ الحقول';
  static const String zakatClearMessage =
      'هل تريد تفريغ جميع الحقول؟ ستبقى أسعار المعادن المحفوظة.';
  static const String zakatClearConfirm = 'تفريغ';
  static const String zakatClearCancel = 'إلغاء';
  static const String zakatPricesTitle = 'أسعار الجرام اليوم';
  static const String zakatPricesHint = 'أسعار الجرام اليوم · تقديرية';
  static const String zakatPricesUpdating = 'جارٍ التحديث...';
  static const String zakatPricesUpdatedToday = 'محدَّث اليوم';
  static String zakatPricesUpdatedAt(String date) => 'آخر تحديث: $date';
  static const String zakatPricesManual = 'سعر يدوي';
  static String zakatPricesManualAt(String date) => 'سعر يدوي · $date';
  static const String zakatPricesMissing = 'أدخل السعر يدويًا';
  static const String zakatPricesFetchFailed = 'تعذّر تحديث الأسعار';
  static const String zakatPricesEstimateNotice =
      'الأسعار تقديرية وقد تختلف عن سعر الصائغ. يمكنك تعديلها يدويًا.';
  static const String zakatEdit = 'تعديل';
  static const String zakatEditPrices = 'تعديل الأسعار';
  static const String zakatPriceGold24 = 'ذهب 24';
  static const String zakatPriceGold21 = 'ذهب 21';
  static const String zakatPriceGold18 = 'ذهب 18';
  static const String zakatPriceSilver = 'فضة';
  static const String zakatPricePerGram = 'ج.م/جرام';
  static const String zakatPriceGoldMissing = 'سعر هذا العيار غير مُدخل';
  static const String zakatPriceSilverMissing = 'سعر الفضة غير مُدخل';
  static const String zakatNisabTitle = 'النصاب';
  static const String zakatNisabGold = 'ذهب';
  static const String zakatNisabSilver = 'فضة';
  static const String zakatNisabGoldBasis = '85 جرام ذهب عيار 21';
  static const String zakatNisabSilverBasis = '595 جرام فضة';
  static const String zakatNisabMissing = 'أدخل أسعار المعادن لتحديد النصاب';
  static const String zakatNisabInfo = 'الفرق بين نصاب الذهب والفضة';
  static const String zakatWealthSection = 'زكاة المال';
  static const String zakatCropsSection = 'الزروع والثمار';
  static const String zakatItemsSection = 'أنواع الزكاة';
  static const String zakatCash = 'النقود والودائع';
  static const String zakatGold = 'الذهب';
  static const String zakatSilver = 'الفضة';
  static const String zakatTradeGoods = 'عروض التجارة';
  static const String zakatDebtsOwedToMe = 'ديون لك';
  static const String zakatDebtsIOwe = 'ديون عليك';
  static const String zakatDebts = 'ديون لك وعليك';
  static const String zakatCrops = 'الزروع والثمار';
  static const String zakatJewelry = 'حلي زينة معتادة';
  static const String zakatJewelryHint =
      'حلي الزينة المعتادة غير محسوبة افتراضيًا، لأن جمهور الفقهاء ومنهم دار الإفتاء المصرية لا يوجبون فيها زكاة.';
  static const String zakatIncludeJewelry = 'احسب حلي الزينة ضمن الزكاة';
  static const String zakatGoldWeight = 'وزن الذهب';
  static const String zakatSilverWeight = 'وزن الفضة';
  static const String zakatKarat = 'العيار';
  static String zakatGoldEstimate(String amount) => 'القيمة التقديرية: $amount';
  static String zakatSilverEstimate(String amount) =>
      'القيمة التقديرية: $amount';
  static const String zakatJewelryNotCounted = 'غير محسوب';
  static const String zakatCropWeight = 'وزن المحصول';
  static const String zakatCropIrrigation = 'طريقة الري';
  static const String zakatIrrigationRain = 'ماء المطر أو الأنهار (10٪)';
  static const String zakatIrrigationPaid = 'آلات وري مُكلِف (5٪)';
  static const String zakatCropPrice = 'سعر الكيلو (اختياري)';
  static String zakatCropEstimate(String kg, String amount) =>
      'بلغ النصاب · الزكاة: $kg (≈ $amount)';
  static String zakatCropEstimateKg(String kg) => 'بلغ النصاب · الزكاة: $kg';
  static const String zakatCropBelowNisab = 'دون نصاب الزروع';
  static const String zakatStatusMissingPrices =
      'أدخل أسعار الذهب والفضة لتحديد النصاب.';
  static const String zakatStatusBelowNisab =
      'مالك دون النصاب، فلا تجب الزكاة. المبلغ المعروض لمن أراد إخراجها تطوعًا.';
  static const String zakatStatusDue =
      'بلغ مالك النصاب. تجب الزكاة بعد مرور عام هجري كامل.';
  static const String zakatStatusDebtExceeds =
      'ديونك الحالّة تساوي مالك أو تزيد عليه، فلا تجب الزكاة.';
  static const String zakatStatusCropBelowNisab =
      'المحصول دون النصاب، فلا تجب الزكاة. المقدار المعروض تطوعي.';
  static const String zakatStatusCropPriceMissing =
      'أدخل سعر الكيلو لتظهر زكاة الزروع بالجنيه ضمن الإجمالي.';
  static const String zakatStatusCropDue = 'المحصول بلغ النصاب.';
  static const String zakatStatusIdle = 'أدخل أموالك لحساب الزكاة';
  static const String zakatBreakdownTitle = 'تفصيل الزكاة';
  static const String zakatBreakdownAssets = 'الوعاء';
  static const String zakatBreakdownDebts = 'الديون';
  static const String zakatBreakdownNet = 'الوعاء الصافي';
  static const String zakatBreakdownNisab = 'النصاب';
  static const String zakatBreakdownWealthDue = 'زكاة المال (2.5٪)';
  static const String zakatBreakdownCropDue = 'زكاة الزروع';
  static const String zakatBreakdownTotal = 'الإجمالي (مقرَّب للأعلى)';
  static const String zakatInfoCashTitle = 'النقود والودائع';
  static const String zakatInfoCashBody =
      'النقود في يدك أو في البنك، والحسابات الجارية، والودائع، وشهادات الاستثمار، وما ادخرته من راتب أو إيجار.\n\n'
      '• تجب الزكاة إذا بلغ مالك النصاب ومرّ عليه عام هجري كامل، وكان فائضًا عن حاجتك الأساسية وحاجة من تنفق عليهم.\n'
      '• المقدار 2.5٪ (ربع العشر) من صافي مالك.\n'
      '• يجمع التطبيق نقودك مع ذهبك وفضتك وتجارتك لتقدير النصاب.\n\n'
      'المصدر: دار الإفتاء المصرية، «نصاب زكاة المال بالعملة المصرية» و«زكاة عروض التجارة لمستلزمات طب الأسنان».';
  static const String zakatInfoGoldTitle = 'الذهب';
  static const String zakatInfoGoldBody =
      'السبائك والعملات الذهبية، وما اشتريته للادخار أو الاستثمار، وحلي الزينة إن أردت احتسابه.\n\n'
      '• الذهب المدّخر أو المستثمر تجب فيه الزكاة إذا بلغ النصاب (ما يعادل 85 جرامًا عيار 21) ومرّ عليه عام هجري.\n'
      '• حلي المرأة المتخذ للزينة لا زكاة فيه وإن بلغ النصاب، ولو باعت منه عند الحاجة. وهذا ما تفتي به دار الإفتاء، وهو قول جمهور الفقهاء.\n'
      '• الحنفية وبعض العلماء يوجبون الزكاة فيه. ومن أراد الخروج من الخلاف فله ذلك وليس واجبًا، وتجده خيارًا تحت حقل الذهب.\n'
      '• إن اشتريت الذهب أو احتفظت به لمجرد الادخار أو الاستثمار وجبت زكاته.\n'
      '• الألماس واللؤلؤ والأحجار الكريمة لا زكاة فيها، إلا إن كانت للتجارة فتدخل في «عروض التجارة».\n\n'
      'المصدر: دار الإفتاء المصرية، «حكم زكاة الذهب الذي تتخذه المرأة للزينة» و«حكم إخراج الزكاة على ذهب المرأة المستعمل للزينة».';
  static const String zakatInfoSilverTitle = 'الفضة';
  static const String zakatInfoSilverBody =
      'الفضة بالجرام: سبائك أو مدخرات أو فضة للاستثمار.\n\n'
      '• نصاب الفضة 595 جرامًا من الفضة الخالصة. تجب الزكاة إذا بلغتها ومرّ عليها عام هجري.\n'
      '• يضيف التطبيق قيمة فضتك إلى بقية مالك، ثم يقارن المجموع بالنصاب الذي اخترته.\n'
      '• الفضة المخلوطة (كعيار 925) تُحسب بما فيها من فضة خالصة عند الجمهور.\n'
      '• حلي الفضة المتخذ للزينة حكمه حكم حلي الذهب، فلا تُدخله هنا إن كان للزينة.\n\n'
      'المصدر: ما نُشر عن دار الإفتاء المصرية، وفتاوى ابن عثيمين، وبيان مجلس الإمارات للإفتاء الشرعي.';
  static const String zakatInfoTradeTitle = 'عروض التجارة';
  static const String zakatInfoTradeBody =
      'بضائع المحل المعدّة للبيع، والعقار أو الأرض المشتراة بنية إعادة البيع.\n\n'
      '• الزكاة في عروض التجارة محل إجماع الفقهاء إذا بلغت النصاب ومرّ عليها عام هجري، بواقع 2.5٪.\n'
      '• تُقوَّم البضاعة بسعر السوق آخر العام، أي بالسعر الذي تُباع به في ذلك اليوم.\n'
      '• لا زكاة في سكنك الخاص، ولا في أدوات العمل والآلات والأثاث ورفوف العرض، لأنها تُستعمل ولا تُباع.\n\n'
      'المصدر: دار الإفتاء المصرية، «زكاة عروض التجارة لمستلزمات طب الأسنان» و«كيفية حساب الزكاة لشركة تعمل في التطوير العقاري».';
  static const String zakatInfoDebtsOwedTitle = 'ديون لك';
  static const String zakatInfoDebtsOwedBody =
      'أموال أقرضتها لغيرك، أو مستحقات لك عند الناس.\n\n'
      '• الحنفية والحنابلة: الدين المرجو السداد يُزكّى عن السنوات الماضية، ولا يلزمك الإخراج إلا عند قبضه.\n'
      '• دار الإفتاء تأخذ بالرأي الوسط: يزكّي صاحب الدين دينه حين يقبضه لسنة واحدة فقط.\n'
      '• يضيفه التطبيق إلى مالك احتياطًا. إن أردت رأي الدار فاترك الخانة فارغة وزكِّه عند قبضه.\n'
      '• الدين على معسر أو مماطل لا تُدخله هنا، وزكِّه عند قبضه.\n\n'
      'المصدر: دار الإفتاء المصرية، «كيفية حساب زكاة القرض» و«حكم زكاة المال المقترض».';
  static const String zakatInfoDebtsIOweTitle = 'ديون عليك';
  static const String zakatInfoDebtsIOweBody =
      'الأقساط والقروض والديون التي حلّ سدادها الآن.\n\n'
      '• من شروط وجوب الزكاة خلوّ المال من الدين، فتُخصم الديون الحالّة من مالك قبل حساب الزكاة.\n'
      '• إن استغرقت الديون مالك، أو بقي منه أقل من النصاب، فلا زكاة عليك.\n'
      '• اكتب ما حلّ سداده فقط. الأقساط التي لم يحن موعدها فيها خلاف بين الفقهاء، فلم يُدخلها التطبيق.\n\n'
      'المصدر: دار الإفتاء المصرية، «كيفية حساب زكاة القرض» و«مذاهب الفقهاء في خصم الدين عند حساب الزكاة».';
  static const String zakatInfoCropsTitle = 'الزروع والثمار';
  static const String zakatInfoCropsBody =
      'القمح والشعير والتمر والزبيب باتفاق العلماء. وتأخذ دار الإفتاء بمذهب أبي حنيفة: كل ما يُزرع لاستنماء الأرض من حبوب وثمار وخضروات، لا الحطب والحشيش.\n\n'
      '• تجب عند الحصاد، ولا يُشترط مرور عام.\n'
      '• النصاب خمسة أوسق، وتساوي 612 كجم عند دار الإفتاء.\n'
      '• 10٪ فيما سُقي بماء المطر أو النهر أو المصارف بلا تكلفة، و5٪ فيما سُقي بآلة ومنها مضخات الطاقة الشمسية.\n'
      '• لا تُخصم تكاليف الزراعة ولا أجرة الأرض من المحصول قبل الحساب. فقد خُفّفت النسبة إلى 5٪ مراعاةً للكلفة.\n'
      '• زكاة الأرض المستأجرة على المستأجر، والديون لا تمنع زكاة الزروع.\n'
      '• تُخرج من جنس المحصول، ويجوز إخراجها نقدًا بسعر يوم الحصاد.\n\n'
      'المصدر: دار الإفتاء المصرية، «زكاة الزروع والثمار وصورة إخراجها» و«زكاة الأرض المؤجرة على صاحبها أم على مستأجرها» و«مدى مشروعية خصم تكاليف الإنتاج الزراعي من الزكاة» و«مقدار زكاة الزرع المسقي بالطاقة الشمسية».';
  static const String zakatHelpTitle = 'كيف تُحسب الزكاة؟';
  static const String zakatHelpWealthTitle = 'زكاة المال';
  static const String zakatHelpWealthBody =
      'اكتب ما تملكه في كل بند، واترك ما لا تملكه فارغًا. يجمع التطبيق أموالك ويخصم ديونك الحالّة، ثم يحسب 2.5٪ إذا بلغ الناتج النصاب ومرّ عليه عام هجري كامل.';
  static const String zakatHelpCropsTitle = 'زكاة الزروع';
  static const String zakatHelpCropsBody =
      'تُحسب الزروع منفصلة عند الحصاد: 10٪ إن سُقيت بمطر أو نهر، و5٪ إن سُقيت بآلة ذات كلفة. ولا يُشترط عليها الحول.';
  static const String zakatHelpHawlTitle = 'الحول';
  static const String zakatHelpHawlBody =
      'يشترط لزكاة المال مرور عام هجري كامل والمال في ملكك بقدر النصاب. ويجوز التعجيل قبل تمام العام بنية التعجيل.';
  static const String zakatHelpRoundingBody =
      'تُقرَّب الزكاة إلى أعلى جنيه احتياطًا. وللحالات الخاصة راجع جهة إفتاء موثوقة.';
  static const String zakatNisabSheetTitle = 'النصاب: ذهب أم فضة؟';
  static const String zakatNisabSheetGoldSilver =
      'الذهب أغلى من الفضة بكثير، فنصاب الفضة أقل ويدخل تحته عدد أكبر من الناس.';
  static const String zakatNisabSheetViews =
      'تعتمد دار الإفتاء المصرية نصاب الذهب: 85 جرامًا عيار 21. ويرى بعض المعاصرين قياس النقود الورقية بالفضة (595 جرامًا) لأن نصابها أقل. الافتراضي في التطبيق نصاب الذهب، ويمكنك التبديل إلى الفضة.';
  static const String zakatInfoHawl =
      'يشترط مرور عام هجري كامل على زكاة المال وهو في ملكك بقدر النصاب.';
  static const String zakatInfoConsult =
      'للحالات الخاصة راجع جهة إفتاء موثوقة.';
  static const String zakatAmountHint = 'أدخل المبلغ';
  static const String zakatWeightHint = 'أدخل الوزن';
  static const String zakatPriceHint = 'أدخل السعر';
  static const String zakatOptional = 'اختياري';
  static const String zakatInvalidAmount = 'مبلغ غير صحيح';
  static const String zakatInvalidWeight = 'وزن غير صحيح';
  static String zakatPriceFocusHint(String field) => 'أدخل سعر $field';
}
