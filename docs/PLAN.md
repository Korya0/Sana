# PLAN

## Screenshots
- [ ] بعد كل التعديلات وقبل الميرج: جرد كل حالات الكود الحالي (Light + Dark) + سكرين شوت لكل حالة.

## Integration Tests
- [ ] بعد المراجعة: جدول Integration Test لكل ميزة وإعادة `integration_test/`.

## Logging
- [ ] في كل ميزة نعدلها: التأكد إن الأخطاء والمسارات المهمة كلها بتعدي على `AppLogger` (مفيش `print`/`debugPrint` مباشر، ومفيش أخطاء بتتبلع بصمت) — عشان لما `AppLogger` يتربط بخدمة crash reporting يشتغل لكل الميزات مرة واحدة من غير إعادة شغل كل ميزة.
  - الخدمة لسه مش متحددة (Firebase / Sentry): الربط يبقى خلف واجهة صغيرة (sink) جوه `AppLogger`، والطباعة في debug تفضل منفصلة عن الإرسال.
  - `error` (و`warning` لو حبيت) بس اللي يتبعت للخدمة — مش `debug`/`info`.
  - الـ stack trace يتبعت مع الـ error دايمًا.
  - الأخطاء غير المتوقعة (`FlutterError.onError` و`PlatformDispatcher.onError`) كمان تتوجه للخدمة، مش `AppLogger` بس.

> الجرد بيتحدث كل ما الكود يتغير.
