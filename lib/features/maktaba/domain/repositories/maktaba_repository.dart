import 'package:sana/features/maktaba/domain/repositories/maktaba_book_content_repository.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_book_repository.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_bookmark_repository.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_settings_repository.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_source_repository.dart';

/// The library repository is split across data/repositories mixins by concern
/// (index, search, recent, content, position, hadith, settings, bookmarks);
/// this interface is the single boundary the domain sees.
abstract class MaktabaRepository
    implements
        MaktabaBookRepository,
        MaktabaBookContentRepository,
        MaktabaSourceRepository,
        MaktabaSettingsRepository,
        MaktabaBookmarkRepository {}
