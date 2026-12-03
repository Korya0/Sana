import 'package:sana/features/zakat/data/models/zakat_saved_data_model.dart';

/// Local data source for zakat state.
abstract interface class ZakatLocalDataSource {
  // Reads saved data
  Future<ZakatSavedDataModel> read();

  // Writes saved data
  Future<void> write(ZakatSavedDataModel data);
}
