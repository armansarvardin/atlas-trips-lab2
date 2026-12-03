import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/json_fields.dart';
import 'country.dart';

class CountryCache {
  CountryCache({this.directory = getApplicationDocumentsDirectory});
  final Future<Directory> Function() directory;
  Future<File> _file(String key) async {
    final name = base64Url.encode(utf8.encode(key));
    return File('${(await directory()).path}/countries-$name.json');
  }

  Future<void> save(String key, List<Country> items) async {
    final file = await _file(key);
    final tmp =
        await File('${file.path}.${DateTime.now().microsecondsSinceEpoch}.tmp')
            .writeAsString(
              jsonEncode(items.map((c) => c.toJson()).toList()),
              flush: true,
            );
    await tmp.rename(file.path);
  }

  Future<List<Country>?> load(String key) async {
    try {
      final file = await _file(key);
      return rows(
        jsonDecode(await file.readAsString()),
        'countries',
        Country.fromJson,
      );
    } on FileSystemException {
      return null;
    } on FormatException {
      return null;
    } on BadResponseException {
      return null;
    }
  }
}
