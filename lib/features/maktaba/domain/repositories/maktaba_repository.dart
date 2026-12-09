import 'package:sana/features/maktaba/domain/repositories/maktaba_book_content_repository.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_book_repository.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_settings_cache_repository.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_source_repository.dart';

export 'package:sana/features/maktaba/domain/repositories/maktaba_book_content_repository.dart';
export 'package:sana/features/maktaba/domain/repositories/maktaba_book_repository.dart';
export 'package:sana/features/maktaba/domain/repositories/maktaba_settings_cache_repository.dart';
export 'package:sana/features/maktaba/domain/repositories/maktaba_source_repository.dart';

abstract class MaktabaRepository
    implements
        MaktabaBookRepository,
        MaktabaBookContentRepository,
        MaktabaSourceRepository,
        MaktabaSettingsCacheRepository {}
