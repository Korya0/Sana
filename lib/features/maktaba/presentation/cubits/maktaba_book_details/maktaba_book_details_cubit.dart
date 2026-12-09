import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/utils/delayed_loading_mixin.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/enums/book_kind.dart';
import 'package:sana/features/maktaba/domain/use_cases/delete_maktaba_book_download_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/download_maktaba_book_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/find_maktaba_book_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_book_content_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/is_maktaba_book_downloaded_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_book_details/maktaba_book_delete_action.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_book_details/maktaba_book_details_load.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_book_details/maktaba_book_details_state.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_book_details/maktaba_book_download_action.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_book_details/maktaba_book_position_refresh.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_settled_emit.dart';

class MaktabaBookDetailsCubit extends Cubit<MaktabaBookDetailsState>
    with
        DelayedLoadingMixin<MaktabaBookDetailsState>,
        MaktabaSettledEmitMixin<MaktabaBookDetailsState>,
        MaktabaBookDetailsLoadMixin,
        MaktabaBookDownloadActionMixin,
        MaktabaBookDeleteActionMixin,
        MaktabaBookPositionRefreshMixin {
  // Creates cubit
  MaktabaBookDetailsCubit(
    this._findBookUseCase,
    this._isDownloadedUseCase,
    this._downloadUseCase,
    this._deleteDownloadUseCase,
    this._getReadingPositionUseCase,
    this._getBookContentUseCase,
  ) : super(MaktabaBookDetailsInitial());

  final FindMaktabaBookUseCase _findBookUseCase;
  final IsMaktabaBookDownloadedUseCase _isDownloadedUseCase;
  final DownloadMaktabaBookUseCase _downloadUseCase;
  final DeleteMaktabaBookDownloadUseCase _deleteDownloadUseCase;
  final GetMaktabaReadingPositionUseCase _getReadingPositionUseCase;
  final GetMaktabaBookContentUseCase _getBookContentUseCase;

  BookEntity? _book;
  String? _bookId;

  @override
  BookEntity? get book => _book;

  @override
  set book(BookEntity? value) => _book = value;

  @override
  String? get bookId => _bookId;

  @override
  set bookId(String? value) => _bookId = value;

  @override
  FindMaktabaBookUseCase get findBookUseCase => _findBookUseCase;

  @override
  IsMaktabaBookDownloadedUseCase get isDownloadedUseCase =>
      _isDownloadedUseCase;

  @override
  DownloadMaktabaBookUseCase get downloadUseCase => _downloadUseCase;

  @override
  DeleteMaktabaBookDownloadUseCase get deleteDownloadUseCase =>
      _deleteDownloadUseCase;

  @override
  GetMaktabaReadingPositionUseCase get getReadingPositionUseCase =>
      _getReadingPositionUseCase;

  // Shows the loaded page and warms a saved book's parsed text.
  @override
  void emitLoaded(
    BookEntity book, {
    required bool isDownloaded,
    required bool hasReadingPosition,
    bool isBusy = false,
    String? actionError,
  }) {
    emitSettled(
      MaktabaBookDetailsLoaded(
        book: book,
        isDownloaded: isDownloaded,
        hasReadingPosition: hasReadingPosition,
        isBusy: isBusy,
        actionError: actionError,
      ),
    );
    if (!isDownloaded || book.kind != BookKind.openiti) return;
    if (_getBookContentUseCase.snapshot(book) != null) return;
    unawaited(_getBookContentUseCase(book));
  }
}
