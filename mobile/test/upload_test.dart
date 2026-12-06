import 'package:artapp/upload/upload_form.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parseCm takes a comma or a dot and rejects empty, zero and text', () {
    expect(parseCm('35,5'), 35.5);
    expect(parseCm(' 40.2 '), 40.2);
    expect(parseCm(''), isNull);
    expect(parseCm('0'), isNull);
    expect(parseCm('abc'), isNull);
  });

  test('formatCm rounds to one decimal with a Polish comma', () {
    expect(formatCm(50.04, 'pl'), '50');
    expect(formatCm(50.04 * 1.4286, 'pl'), '71,5');
    expect(formatCm(35 / 0.7, 'pl'), '50');
  });
}
