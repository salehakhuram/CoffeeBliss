import 'package:material_ui/material_ui.dart';

import '../models/order_data.dart';
import '../screens/bank_transfer_screen.dart';
import '../screens/card_payment_screen.dart';

class PaymentResult {
  final String status;
  final String reference; // for example the bank and last digits of a card
  final String screenshot; // only for a bank transfer

  PaymentResult(this.status, {this.reference = '', this.screenshot = ''});
}

// Strategy pattern: every payment method has its own class,
// and the checkout screen uses all of them in the same way.
abstract class PaymentStrategy {
  String get name;

  // Returns null if the customer goes back without paying.
  Future<PaymentResult?> pay(BuildContext context, double amount);
}

class CashOnDelivery extends PaymentStrategy {
  @override
  String get name => 'Cash on Delivery';

  @override
  Future<PaymentResult?> pay(BuildContext context, double amount) async {
    return PaymentResult('Pay on delivery');
  }
}

class BankTransfer extends PaymentStrategy {
  @override
  String get name => 'Bank Transfer';

  @override
  Future<PaymentResult?> pay(BuildContext context, double amount) async {
    // The screen returns the screenshot of the payment
    String? screenshot = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => BankTransferScreen(amount: amount),
      ),
    );
    if (screenshot == null) return null;
    return PaymentResult(PaymentStatus.waiting, screenshot: screenshot);
  }
}

class CardPayment extends PaymentStrategy {
  @override
  String get name => 'Card';

  @override
  Future<PaymentResult?> pay(BuildContext context, double amount) async {
    // The screen returns only the bank and the last 4 digits
    String? card = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => CardPaymentScreen(amount: amount),
      ),
    );
    if (card == null) return null;
    return PaymentResult(PaymentStatus.notCharged, reference: card);
  }
}

// Factory pattern: gives the right class for the selected name.
class PaymentFactory {
  static final List<PaymentStrategy> all = [
    CashOnDelivery(),
    BankTransfer(),
    CardPayment(),
  ];

  static PaymentStrategy create(String name) {
    return all.firstWhere((method) => method.name == name);
  }
}
