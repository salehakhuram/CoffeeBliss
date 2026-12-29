import 'package:material_ui/material_ui.dart';

import '../input_checks.dart';
import '../widgets/common_widgets.dart';

// No money is taken and the card is not saved.
// Real card payments need a payment company, for example Stripe.
class CardPaymentScreen extends StatefulWidget {
  final double amount;

  const CardPaymentScreen({super.key, required this.amount});

  @override
  State<CardPaymentScreen> createState() => _CardPaymentScreenState();
}

class _CardPaymentScreenState extends State<CardPaymentScreen> {
  final bankController = TextEditingController();
  final cardController = TextEditingController();
  final expiryController = TextEditingController();
  final cvvController = TextEditingController();

  void payNow() {
    String card = cardController.text.trim();
    String? problem =
        checkBankName(bankController.text) ??
        checkCardNumber(card) ??
        checkExpiry(expiryController.text) ??
        checkCvv(cvvController.text);
    if (problem != null) {
      showToast(problem);
      return;
    }
    // Only the bank and the last 4 digits, for example: HBL card 4242
    String bank = bankController.text.trim();
    Navigator.pop(context, '$bank card ${card.substring(12)}');
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Pay ${money(widget.amount)}',
      children: [
        const InfoCard(
          child: Text(
            'This is a university project. No money will be taken, so do not '
            'use a real card. Test card: 4242424242424242',
            style: TextStyle(color: Colors.red),
          ),
        ),
        LabeledField(
          label: 'Bank Name',
          hint: 'HBL, Meezan Bank, UBL',
          controller: bankController,
          check: checkBankName,
          maxLength: 40,
        ),
        LabeledField(
          label: 'Card Number',
          controller: cardController,
          check: checkCardNumber,
          keyboardType: TextInputType.number,
          maxLength: 16,
        ),
        LabeledField(
          label: 'Expiry Date',
          hint: 'MM/YY',
          controller: expiryController,
          check: checkExpiry,
          maxLength: 5,
        ),
        LabeledField(
          label: 'CVV',
          controller: cvvController,
          check: checkCvv,
          isPassword: true,
          keyboardType: TextInputType.number,
          maxLength: 3,
        ),
        AppButton(text: 'Pay Now', onPressed: payNow),
      ],
    );
  }
}
