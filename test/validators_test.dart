import 'package:test/test.dart';
import 'package:ponto_criadorweb/utils/validators.dart';

void main() {
  test('Valid CPF examples', () {
    expect(isValidCpf('52998224725'), true);
    expect(isValidCpf('12345678909'), true);
  });

  test('Invalid CPF examples', () {
    expect(isValidCpf('11111111111'), false);
    expect(isValidCpf('52998224724'), false);
    expect(isValidCpf('abc'), false);
  });
}
