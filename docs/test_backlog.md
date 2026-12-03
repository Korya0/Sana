# Test Backlog

ملف جانبي لتتبع التعديلات التي تحتاج اختبارات لاحقًا عند استقرار الشغل.

## 2026-12-03 — Zakat

### تغييرات تمت
- حذف زر "تم" من هيدر شيت المساعدة المفتوح من أيقونة `i` في AppBar الزكاة (`ZakatHelpSheet` يستخدم `showDoneAction: false`).
- حذف زر "تحديث" الأسعار من UI في `ZakatSummaryCard` وإزالة الربط الخاص به من `ZakatViewContent` / `ZakatViewActions` / `ZakatView`.
- توحيد زر الهيدر في شيتات الزكاة ليستخدم `AppStrings.save` ("حفظ") بدل `AppStrings.zakatDone` ("تم") داخل `ZakatSheetScaffold`.
- إزالة `AppStrings.zakatDone`, `AppStrings.zakatRefresh`, `AppStrings.zakatRefreshPrices` من `AppStrings` لعدم استخدامها.

### اختبارات متأثرة/مطلوبة مراجعتها لاحقًا
- `test/features/zakat/presentation/widgets/zakat_view_content_test.dart`
  - يستخدم `AppStrings.zakatRefresh` ويتوقع وجود زر التحديث؛ يحتاج تحديث بعد حذف الزر.
- `test/features/zakat/presentation/widgets/zakat_total_card_test.dart`
  - يستخدم `AppStrings.zakatRefresh` ويتوقع سلوك زر التحديث؛ يحتاج تحديث/إزالة حسب السلوك الجديد.
- `test/features/zakat/presentation/widgets/sheets/zakat_item_sheets_test.dart`
  - يستخدم `AppStrings.zakatDone` ويتوقع زر "تم"؛ يحتاج تحديث إلى `AppStrings.save`/السلوك الجديد.
- مراجعة عامة لاختبارات شيتات الزكاة الأخرى التي قد تفترض وجود "تم" بدل "حفظ".
- عند تنفيذ/تأكيد تغيير سياسة التحديث (إزالة on-demand refresh من السبيك)، مراجعة اختبارات cubit/state المتعلقة بـ `refreshPrices` و`isRefreshingPrices` للتأكد من أن التحديث التلقائي ما زال مغطى.

### ملاحظة
- لم يتم تشغيل الاختبارات أثناء هذه التعديلات وفق قاعدة مرحلة التجربة.