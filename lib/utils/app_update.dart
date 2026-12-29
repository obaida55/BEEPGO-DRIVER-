import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

import 'package:beepgo_driver/utils/config.dart';

/// The download link when this version is too old to be used, or null when it can be used.
/// Any problem (no internet, server error, bad answer) counts as "can be used". The token lets
/// the server see a trip in progress: a captain is never stopped in the middle of one.
Future<String?> requiredUpdateUrl({String? apiToken, http.Client? client}) async {
  try {
    final uri = Uri.parse('${Config.serverUrl}/api/app-version/driver');
    final headers = {
      'Accept': 'application/json',
      if (apiToken != null && apiToken.isNotEmpty) 'Authorization': 'Bearer $apiToken',
    };
    final resp = await (client != null ? client.get(uri, headers: headers) : http.get(uri, headers: headers))
        .timeout(const Duration(seconds: 3));
    if (resp.statusCode != 200) return null;
    final body = jsonDecode(resp.body);
    if (body is! Map) return null;
    final minVersion = body['min_version']?.toString() ?? '';
    final url = Uri.tryParse(body['download_url']?.toString() ?? '');
    if (minVersion.isEmpty || url == null || url.scheme != 'https') return null;
    final info = await PackageInfo.fromPlatform();
    return isOlderVersion(info.version, minVersion) ? url.toString() : null;
  } catch (_) {
    return null;
  }
}

/// Compares versions number by number: 1.9.0 is older than 1.10.0, and 2.0 equals 2.0.0.
bool isOlderVersion(String current, String minimum) {
  List<int> parts(String v) => v.split('+').first.split('.').map((p) => int.tryParse(p.trim()) ?? 0).toList();
  final a = parts(current);
  final b = parts(minimum);
  for (var i = 0; i < 3; i++) {
    final x = i < a.length ? a[i] : 0;
    final y = i < b.length ? b[i] : 0;
    if (x != y) return x < y;
  }
  return false;
}
