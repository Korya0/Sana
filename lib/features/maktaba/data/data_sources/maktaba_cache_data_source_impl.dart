import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_constants.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_cache_data_source.dart';

class MaktabaCacheDataSourceImpl implements MaktabaCacheDataSource {
  MaktabaCacheDataSourceImpl({String boxName = MaktabaConstants.cacheBoxName})
    : _boxName = boxName;

  final String _boxName;
  Box<dynamic>? _box;

  Future<Box<dynamic>> _openBox() async =>
      _box ??= await Hive.openBox<dynamic>(_boxName);

  // Stable key between runs, unlike hashCode
  String _key(String url) {
    var first = 0x811c9dc5;
    var second = 0x01000193 ^ url.length;
    for (final code in url.codeUnits) {
      first = ((first ^ code) * 0x01000193) & 0xFFFFFFFF;
      second = ((second + code) * 0x5bd1e995) & 0xFFFFFFFF;
    }
    return '${MaktabaConstants.cacheKeyPrefix}'
        '${first.toRadixString(16).padLeft(8, '0')}'
        '${second.toRadixString(16).padLeft(8, '0')}';
  }

  @override
  Future<String?> readText(String url) async {
    final box = await _openBox();
    final value = box.get(_key(url));
    return value is String ? value : null;
  }

  @override
  Future<void> writeText(String url, String text) async {
    final box = await _openBox();
    await box.put(_key(url), text);
  }

  @override
  Future<bool> hasText(String url) async {
    final box = await _openBox();
    return box.containsKey(_key(url));
  }

  @override
  Future<void> deleteText(String url) async {
    final box = await _openBox();
    await box.delete(_key(url));
  }

  @override
  Future<double> sizeMegabytes() async {
    final box = await _openBox();
    var total = 0;
    for (final value in box.values) {
      if (value is String) total += utf8.encode(value).length;
    }
    return total / (1024 * 1024);
  }

  @override
  Future<void> clear() async {
    final box = await _openBox();
    await box.clear();
  }
}
