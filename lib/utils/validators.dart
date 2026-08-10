bool isValidCpf(String cpf) {
  final onlyDigits = cpf.replaceAll(RegExp(r'[^0-9]'), '');
  if (onlyDigits.length != 11) return false;
  if (RegExp(r'^(\d)\1{10}$').hasMatch(onlyDigits)) return false;

  List<int> numbers = onlyDigits.split('').map(int.parse).toList();

  int _digit(List<int> nums, int factor) {
    int sum = 0;
    for (int i = 0; i < nums.length; i++) {
      sum += nums[i] * (factor - i);
    }
    final mod = sum % 11;
    return (mod < 2) ? 0 : 11 - mod;
  }

  final d1 = _digit(numbers.sublist(0, 9), 10);
  final d2 = _digit(numbers.sublist(0, 9)..add(d1), 11);

  return d1 == numbers[9] && d2 == numbers[10];
}
