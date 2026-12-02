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

  // Maktaba
  static const String maktabaHeader = 'المكتبة';
  static const String maktabaFullTitle = 'المكتبة الإسلامية';
  static const String maktabaSearch = 'بحث';
  static const String maktabaSettings = 'إعدادات المكتبة';
  static const String maktabaHomeIntro =
      'تصفّح آلاف الكتب الإسلامية. اقرأ عبر الإنترنت مباشرة، أو حمّل النصوص لقراءتها دون إنترنت.';
  static const String maktabaLoadError = 'تعذّر تحميل المكتبة';
  static const String maktabaBooksLoadError = 'تعذّر تحميل الكتب';
  static String maktabaTotalBooks(int count) => '$count كتابًا';
  static String maktabaBooksCount(int count) => '$count كتاب';
  static String maktabaCategorySemantics(String title, int count) =>
      '$title، $count كتاب';

  static const String maktabaCategoryTafsir = 'التفسير وعلوم القرآن';
  static const String maktabaCategoryHadith = 'الحديث';
  static const String maktabaCategoryFiqh = 'الفقه وأصوله';
  static const String maktabaCategoryAqeedah = 'العقيدة والملل';
  static const String maktabaCategorySeerah = 'السيرة النبوية';
  static const String maktabaCategoryTarajim = 'التراجم والطبقات';
  static const String maktabaCategoryHistory = 'التاريخ';
  static const String maktabaCategoryLanguage = 'اللغة والنحو والمعاجم';
  static const String maktabaCategoryAdab = 'الأدب والشعر';
  static const String maktabaCategoryAkhlaq = 'الأخلاق والتصوف';
  static const String maktabaCategoryTurath = 'تراث عام';

  static const String maktabaSearchHint = 'ابحث بعنوان الكتاب أو المؤلف';
  static const String maktabaSearchIntro =
      'ابحث في آلاف الكتب بالعنوان أو المؤلف.';
  static String maktabaSearchResults(int count) => '$count نتيجة';
  static const String maktabaNoBooks = 'لا توجد كتب مطابقة';
  static const String maktabaNoResults = 'لا توجد نتائج';
  static const String maktabaNoContent = 'لا يوجد محتوى';
  static const String maktabaSort = 'ترتيب';
  static const String maktabaSortByTitle = 'حسب الاسم';
  static const String maktabaSortByDeath = 'حسب وفاة المؤلف';
  static String maktabaAuthorDeath(int year) => 'ت $yearهـ';
  static String maktabaSizeKb(int kb) => '$kb ك.ب';
  static String maktabaSizeMb(String value) => '$value ميجا';

  static const String maktabaLargeBookTitle = 'كتاب كبير';
  static String maktabaLargeBookMessage(String title, String size) =>
      'حجم «$title» حوالي $size. التحميل أول مرة قد يستغرق وقتًا، ثم يُحفظ على جهازك. هل تريد المتابعة؟';
  static const String maktabaTafsirDownloadTitle = 'تحميل التفسير كاملًا';
  static String maktabaTafsirDownloadMessage(String title) =>
      'سيُحمَّل تفسير «$title» كاملًا (كل السور) مرة واحدة. قد يستغرق وقتًا في المرة الأولى ثم يعمل دون إنترنت. هل تريد المتابعة؟';
  static const String maktabaDownload = 'تحميل';
  static const String maktabaBookDetails = 'تفاصيل الكتاب';
  static const String maktabaRead = 'قراءة';
  static const String maktabaDeleteDownload = 'حذف التحميل';
  static const String maktabaDeleteDownloadTitle = 'حذف النص المحمّل؟';
  static String maktabaDeleteDownloadMessage(String title) =>
      'سيُحذف نص «$title» من جهازك، ويمكنك تحميله مجددًا في أي وقت. هل تريد المتابعة؟';
  static const String maktabaSavedOnDevice = 'محفوظ على جهازك';
  static const String maktabaNotSaved = 'غير محمّل — يُقرأ عبر الإنترنت';
  static const String maktabaDownloading = 'جارٍ التحميل…';
  static const String maktabaInfo = 'عن الكتاب';
  static String maktabaInfoAuthor(String author) => 'المؤلف: $author';
  static String maktabaInfoSource(String source) => 'المصدر: $source';
  static String maktabaInfoLicense(String license) => 'الترخيص: $license';
  static String maktabaInfoDeath(int year) => 'سنة الوفاة: $yearهـ';
  static String maktabaInfoSize(String size) => 'الحجم: $size';
  static String maktabaInfoCategory(String category) => 'التصنيف: $category';
  static const String maktabaDone = 'حسنًا';
  static const String maktabaLoadingBook =
      'جارٍ جلب نص الكتاب. قد يستغرق لحظات حسب سرعة الإنترنت.';
  static const String maktabaSections = 'الأقسام';
  static const String maktabaContinueReading = 'متابعة القراءة';
  static const String maktabaMyBooks = 'كتبي';
  static const String maktabaMyBooksSubtitle =
      'كل الكتب التي حمّلتها على جهازك، جاهزة للقراءة دون إنترنت.';
  static const String maktabaMyBooksIntro =
      'الكتب المحمّلة تُحفظ على جهازك وتظهر هنا.';
  static const String maktabaMyBooksEmpty = 'لم تحمّل أي كتاب بعد';
  static const String maktabaMyBooksEmptyHint =
      'افتح أي كتاب واختر «تحميل» ليظهر هنا.';
  static const String maktabaMyBooksLoadError = 'تعذّر تحميل كتبك';
  static const String maktabaSectionAll = 'الكتاب كله';
  static const String maktabaReaderSearch = 'بحث في الكتاب';
  static const String maktabaReaderSearchHint = 'ابحث في الكتاب';
  static const String maktabaCloseSearch = 'إغلاق البحث';
  static const String maktabaDownloadError =
      'تعذّر التحميل. تأكد من الاتصال بالإنترنت ثم حاول مجددًا.';

  static const String maktabaTafsirBooks = 'كتب التفسير';
  static const String maktabaTafsirAyahByAyah = 'تفاسير آية بآية';
  static const String maktabaTafsirNoText =
      'لا يوجد تفسير لهذه الآية في هذا المصدر.';
  static String maktabaSurahTitle(String name) => 'سورة $name';
  static String maktabaAyahNumber(int number) => 'الآية $number';
  static String maktabaSurahAyahs(int count) => '$count آية';

  static const String maktabaDownloadedTitle = 'النصوص المحمّلة على الجهاز';
  static String maktabaCacheSize(String value) => '$value ميجا';
  static const String maktabaCalculating = '…';
  static const String maktabaClear = 'مسح';
  static const String maktabaClearCacheTitle = 'مسح النصوص المحمّلة';
  static const String maktabaClearCacheMessage =
      'هل تريد حذف النصوص المحمّلة؟ ستُعاد عند فتح الكتاب مرة أخرى.';
  static const String maktabaCacheCleared = 'تم مسح النصوص المحمّلة';
  static const String maktabaClearCacheError = 'تعذّر مسح النصوص المحمّلة';
  static const String maktabaUseJsDelivr = 'استخدام jsDelivr بدل GitHub';
  static const String maktabaUseJsDelivrSubtitle =
      'فعّله إذا كان التحميل من GitHub بطيئًا أو يفشل.';
  static const String maktabaHideShia = 'إخفاء الكتب الموسومة شيعية';
  static const String maktabaHideShiaSubtitle = 'حسب تصنيف OpenITI نفسه.';
  static const String maktabaSourcesNote =
      'يُحمَّل المحتوى عند أول استخدام، ثم يعمل دون إنترنت.\n\n'
      'المصادر: fawazahmed0 (الحديث والقرآن)، spa5k (التفاسير)، OpenITI (آلاف الكتب، ترخيص غير تجاري).';
  static const String maktabaSettingsLoadError = 'تعذّر تحميل إعدادات المكتبة';
  static const String maktabaSettingsSaveError = 'تعذّر حفظ إعدادات المكتبة';
  static const String maktabaFontSizeSubtitle =
      'يُطبَّق على نص الكتب والحديث في القارئ.';
  static const String maktabaFontSizePreview = 'الحمد لله رب العالمين';
  static const String maktabaSortOriginal = 'الترتيب الأصلي';
  static const String maktabaSectionsSheetTitle = 'أقسام الكتاب';
  static const String maktabaSectionsSheetSubtitle =
      'اختر قسمًا لعرض أحاديثه، أو اعرض الكتاب كله.';
  static String maktabaSectionHadiths(int count) => '$count حديث';
  static const String maktabaReaderEmpty = 'لا توجد نتائج داخل الكتاب';
  static const String maktabaBookTextNote =
      'النص من مصدر مفتوح، وقد يحتوي على اختلافات إملائية أو ترقيم من النسخة الأصلية.';
  static const String maktabaAyahByAyah = 'تفسير آية بآية';
  static const String maktabaNoSections = 'لا توجد أقسام لهذا الكتاب';
  static String maktabaOpenBookTitle(String title) => 'فتح «$title»';
  static String maktabaHadithNumber(String reference) => 'حديث $reference';
  static const String maktabaTafsirLabel = 'التفسير';
  static const String maktabaChooseSurah = 'اختر سورة لقراءة تفسيرها آية بآية.';
  static const String maktabaLoading = 'جارٍ تحميل المكتبة…';
  static const String maktabaLoadingBooks = 'جارٍ تحميل الكتب…';
  static const String maktabaLoadingTafsir = 'جارٍ تحميل التفسير…';
  static const String maktabaSearching = 'جارٍ البحث…';
  static const String maktabaLoadingSettings = 'جارٍ تحميل الإعدادات…';
}
