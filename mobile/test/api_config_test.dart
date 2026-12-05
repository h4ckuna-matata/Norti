import 'package:artapp/core/api.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('dart define overrides dotenv value', () {
    expect(
      resolveApiBaseUrl(
        dartDefine: 'https://override.example',
        dotenvValue: 'https://dotenv.example',
      ),
      'https://override.example',
    );
  });

  test('uses dotenv value when no dart define is provided', () {
    expect(
      resolveApiBaseUrl(dartDefine: '', dotenvValue: 'https://dotenv.example'),
      'https://dotenv.example',
    );
  });

  test('falls back to the emulator address when neither is set', () {
    expect(resolveApiBaseUrl(dartDefine: ''), apiBaseUrl);
  });
}
