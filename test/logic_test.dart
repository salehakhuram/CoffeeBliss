import 'package:coffeeshopp_/input_checks.dart';
import 'package:coffeeshopp_/models/coupon.dart';
import 'package:coffeeshopp_/models/order_totals.dart';
import 'package:coffeeshopp_/payment/payment_strategy.dart';
import 'package:coffeeshopp_/services/default_menu.dart';
import 'package:coffeeshopp_/widgets/common_widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('order total has 5% tax and the delivery charge', () {
    expect(OrderTotals.calculate(100).total, 255);
  });

  test('coupon works from its minimum, but not on the delivery', () {
    const coupon = Coupon(code: 'A20', id: 'A20-1', percent: 20, minimum: 2000);
    expect(OrderTotals.calculate(1999, coupon: coupon).discount, 0);
    expect(OrderTotals.calculate(2000, coupon: coupon).total, 1830);
  });

  test('money is shown in rupees', () {
    expect(money(450), 'Rs 450');
    expect(money(1250), 'Rs 1,250');
    expect(money(1250000), 'Rs 1,250,000');
  });

  test('emails, names and phones are checked', () {
    expect(checkEmail('a@b.com'), null);
    for (final bad in ['', 'a@b', 'a.com', 'a b@c.com', 'a@b.com x']) {
      expect(checkEmail(bad), isNotNull, reason: bad);
    }
    expect(checkName('Sara Khan'), null);
    expect(checkName('سارہ خان'), null);
    expect(checkName('Sara123'), isNotNull);
    expect(checkPhone('0300-1234567'), null);
    expect(checkPhone('hello12345'), isNotNull);
    expect(optional(checkPhone)(''), null);
  });

  test('a new password needs all the rules', () {
    expect(checkNewPassword('Coffee@123'), null);
    expect(checkNewPassword('Coffee_1'), null);
    expect(checkNewPassword('Cof@12'), 'Password needs 8 characters');
    expect(checkNewPassword('coffee@123'), 'Password needs 1 capital letter');
    expect(checkNewPassword('Coffee@abc'), 'Password needs 1 number');
    expect(checkNewPassword('Coffee123'), contains('1 special character'));
    expect(checkNewPassword('Coffee 123'), contains('1 special character'));
  });

  test('prices, cards and bank accounts are checked', () {
    expect(readPrice('Rs 1,250'), 1250);
    expect(checkPrice('450'), null);
    for (final bad in ['', '0', '-5', '4.50', 'abc', '299', '1001']) {
      expect(checkPrice(bad), isNotNull, reason: bad);
    }
    expect(checkPrice('300'), null);
    expect(checkPrice('1000'), null);
    for (final item in defaultMenu) {
      expect(checkPrice('${item.price.round()}'), null, reason: item.name);
    }
    for (final deal in topDeals) {
      expect(checkPrice('${deal.price.round()}'), null, reason: deal.name);
    }
    expect(checkCouponCode('discount20'), null);
    expect(checkCouponCode('a/b c'), isNotNull);
    for (final bad in ['', '0', '91', '5.5']) {
      expect(checkPercent(bad), isNotNull, reason: bad);
    }
    expect(checkMinimum('0'), null);
    expect(checkMinimum('-1'), isNotNull);
    expect(checkCardNumber('4242424242424242'), null);
    expect(checkCardNumber('4242'), isNotNull);
    expect(checkCardNumber('5555555555554444'), null);
    expect(checkCardNumber('4242424242424241'), isNotNull); // one wrong digit
    expect(checkCardNumber('1234567812345678'), isNotNull);
    expect(checkCardNumber('0000000000000000'), isNotNull);
    expect(checkBankName('Meezan Bank'), null);
    expect(checkBankName('123'), isNotNull);
    expect(checkBankName(''), isNotNull);
    expect(checkExpiry('12/99'), null);
    expect(checkExpiry('01/20'), 'This card is expired');
    expect(checkExpiry('13/99'), isNotNull);
    final now = DateTime.now();
    String thisMonth =
        '${'${now.month}'.padLeft(2, '0')}/${'${now.year}'.substring(2)}';
    expect(checkExpiry(thisMonth), null);
    expect(checkBankNumber('PK36 SCBL 0000 0011 2345 6702'), null);
    expect(checkBankNumber('123'), isNotNull);
  });

  test('factory gives the right payment class', () {
    expect(PaymentFactory.create('Bank Transfer'), isA<BankTransfer>());
  });
}
