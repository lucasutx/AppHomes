import 'package:flutter_application_1/core/app_formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formata data e horário no padrão brasileiro', () {
    final date = DateTime(2026, 11, 8, 9, 5);

    expect(formatDate(date), '08/11/2026');
    expect(formatTime(date), '09:05');
  });

  test('formata moeda com milhares e centavos', () {
    expect(formatCurrency(1234567.8), r'R$ 1.234.567,80');
  });
}
