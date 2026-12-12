// ignore_for_file: prefer_single_quotes
import 'package:sana/features/maktaba/data/constants/maktaba_abudawud_sections.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_bukhari_sections.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_ibnmajah_sections.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_malik_sections.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_muslim_sections.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_nasai_sections.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_nawawi_qudsi_sections.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_tirmidhi_sections.dart';

/// Hadith section titles by collection, each collection in its own file.
const maktabaHadithSections = <String, Map<int, String>>{
  'ara-bukhari': maktabaBukhariSections,
  'ara-muslim': maktabaMuslimSections,
  'ara-abudawud': maktabaAbuDawudSections,
  'ara-tirmidhi': maktabaTirmidhiSections,
  'ara-nasai': maktabaNasaiSections,
  'ara-ibnmajah': maktabaIbnMajahSections,
  'ara-malik': maktabaMalikSections,
  'ara-nawawi': maktabaNawawiSections,
  'ara-qudsi': maktabaQudsiSections,
};
