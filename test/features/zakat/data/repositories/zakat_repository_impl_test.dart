import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/zakat/data/data_sources/zakat_local_data_source.dart';
import 'package:sana/features/zakat/data/models/zakat_entries_model.dart';
import 'package:sana/features/zakat/data/models/zakat_saved_data_model.dart';
import 'package:sana/features/zakat/data/repositories/zakat_repository_impl.dart';
import 'package:sana/features/zakat/domain/entities/zakat_saved_data_entity.dart';

void main() {
  group('ZakatRepositoryImpl', () {
    test('load returns saved data on success', () async {
      final local = _FakeLocalDataSource(
        readResult: const ZakatSavedDataModel(
          entries: ZakatEntriesModel(cash: 10),
        ),
      );
      final repository = ZakatRepositoryImpl(local, const _SilentLogger());

      final result = await repository.load();

      final success = result as Success<ZakatSavedDataEntity>;
      expect(success.data.entries.cash, 10);
    });

    test('load maps failure to CacheFailure', () async {
      final repository = ZakatRepositoryImpl(
        _FakeLocalDataSource(throwOnRead: true),
        const _SilentLogger(),
      );

      final result = await repository.load();

      final failure = result as FailureResult<ZakatSavedDataEntity>;
      expect(failure.failure, isA<CacheFailure>());
      expect(failure.failure.message, AppStrings.zakatLoadError);
    });

    test('save writes data and returns success', () async {
      final local = _FakeLocalDataSource();
      final repository = ZakatRepositoryImpl(local, const _SilentLogger());

      final result = await repository.save(
        const ZakatSavedDataEntity(entries: ZakatEntriesModel(cash: 20)),
      );

      expect(result, isA<Success<void>>());
      expect(local.writeCount, 1);
      expect(local.written?.entries.cash, 20);
    });

    test('save maps failure to CacheFailure and writes once', () async {
      final local = _FakeLocalDataSource(throwOnWrite: true);
      final repository = ZakatRepositoryImpl(local, const _SilentLogger());

      final result = await repository.save(
        const ZakatSavedDataEntity(entries: ZakatEntriesModel()),
      );

      final failure = result as FailureResult<void>;
      expect(failure.failure, isA<CacheFailure>());
      expect(failure.failure.message, AppStrings.zakatSaveError);
      expect(local.writeCount, 1);
    });
  });
}

class _FakeLocalDataSource implements ZakatLocalDataSource {
  _FakeLocalDataSource({
    this.readResult = const ZakatSavedDataModel(entries: ZakatEntriesModel()),
    this.throwOnRead = false,
    this.throwOnWrite = false,
  });

  final ZakatSavedDataModel readResult;
  final bool throwOnRead;
  final bool throwOnWrite;
  int writeCount = 0;
  ZakatSavedDataModel? written;

  @override
  Future<ZakatSavedDataModel> read() async {
    if (throwOnRead) throw StateError('read failed');
    return readResult;
  }

  @override
  Future<void> write(ZakatSavedDataModel data) async {
    writeCount++;
    if (throwOnWrite) throw StateError('write failed');
    written = data;
  }
}

class _SilentLogger extends AppLogger {
  const _SilentLogger();

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {}
}
