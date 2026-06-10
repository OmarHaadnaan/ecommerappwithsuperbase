import 'package:ecommerce/core/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Formatters.price formats currency with two decimals', () {
    expect(Formatters.price(12.5), '\$12.50');
  });

  test('Formatters.orderRef builds a short uppercase reference', () {
    final ref = Formatters.orderRef('1234abcd-5678-90ef-ghij-klmnopqrstuv');
    expect(ref.startsWith('#'), isTrue);
    expect(ref.length, 9);
  });
}
