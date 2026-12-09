import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/utils/delayed_loading_mixin.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/hadith_section_entity.dart';
import 'package:sana/features/maktaba/domain/entities/parsed_book_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/find_maktaba_book_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_book_content_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_hadith_section_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_hadith_sections_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/save_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_cached_content.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_hadith_load.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_load.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_openiti_load.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_position.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_selection.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_state.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_settled_emit.dart';

class MaktabaReaderCubit extends Cubit<MaktabaReaderState>
    with
        DelayedLoadingMixin<MaktabaReaderState>,
        MaktabaSettledEmitMixin<MaktabaReaderState>,
        MaktabaReaderLoadMixin,
        MaktabaReaderCachedContentMixin,
        MaktabaReaderOpenitiLoadMixin,
        MaktabaReaderHadithLoadMixin,
        MaktabaReaderSelectionMixin,
        MaktabaReaderPositionMixin {
  // Creates cubit
  MaktabaReaderCubit(
    this.findBookUseCase,
    this.getBookContentUseCase,
    this.getHadithSectionsUseCase,
    this.getHadithSectionUseCase,
    this.getReadingPositionUseCase,
    this.saveReadingPositionUseCase,
  ) : super(MaktabaReaderInitial());

  @override
  final FindMaktabaBookUseCase findBookUseCase;
  @override
  final GetMaktabaBookContentUseCase getBookContentUseCase;
  @override
  final GetMaktabaHadithSectionsUseCase getHadithSectionsUseCase;
  @override
  final GetMaktabaHadithSectionUseCase getHadithSectionUseCase;
  @override
  final GetMaktabaReadingPositionUseCase getReadingPositionUseCase;
  @override
  final SaveMaktabaReadingPositionUseCase saveReadingPositionUseCase;

  @override
  String? bookId;
  @override
  BookEntity? book;
  @override
  ParsedBookEntity? content;
  @override
  List<HadithSectionEntity> sections = const [];
  @override
  String? section;
  @override
  String query = '';
  @override
  int? hadithSection;
}
