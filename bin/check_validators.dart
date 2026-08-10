import 'package:ponto_criadorweb/utils/validators.dart';

void main() {
  final tests = {
    '52998224725': true,
    '12345678909': true,
    '11111111111': false,
    '52998224724': false,
    'abc': false,
  };

  for (final entry in tests.entries) {
    final result = isValidCpf(entry.key);
    print('${entry.key} -> $result (expected ${entry.value})');
  }
}
