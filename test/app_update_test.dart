import 'dart:convert';

import 'package:beepgo_driver/utils/app_update.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:package_info_plus/package_info_plus.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => PackageInfo.setMockInitialValues(
      appName: 'BeepGo', packageName: 'net.beepgo.driver', version: '1.1.0', buildNumber: '1', buildSignature: ''));

  Future<String?> check(Object? body, {int status = 200}) =>
      requiredUpdateUrl(client: MockClient((_) async => http.Response(jsonEncode(body), status)));

  test('versions are compared number by number', () {
    expect(isOlderVersion('1.9.0', '1.10.0'), isTrue);
    expect(isOlderVersion('1.1.0+9', '2'), isTrue);
    expect(isOlderVersion('2.0.0', '2.0'), isFalse);
    expect(isOlderVersion('2.1.0', '2.0.9'), isFalse);
  });

  test('an older version gets the download link', () async {
    expect(await check({'min_version': '2.0.0', 'download_url': 'https://beepgo.test/app'}), 'https://beepgo.test/app');
    expect(await check({'min_version': '1.1.0', 'download_url': 'https://beepgo.test/app'}), isNull);
  });

  test('nothing set, a bad link or a server problem never blocks the app', () async {
    expect(await check({'min_version': null, 'download_url': null}), isNull);
    expect(await check({'min_version': '2.0.0', 'download_url': 'http://beepgo.test/app'}), isNull);
    expect(await check({'min_version': '2.0.0', 'download_url': 'https://beepgo.test/app'}, status: 500), isNull);
    expect(await requiredUpdateUrl(client: MockClient((_) async => throw Exception('offline'))), isNull);
  });
}
