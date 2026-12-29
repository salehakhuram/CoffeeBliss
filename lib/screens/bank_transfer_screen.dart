import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../models/shop_details.dart';
import '../repositories/shop_repository.dart';
import '../services/photo_picker.dart';
import '../widgets/common_widgets.dart';

// The customer sends the money with their bank app,
// adds a screenshot of it here, and the admin checks it.
class BankTransferScreen extends StatefulWidget {
  final double amount;

  const BankTransferScreen({super.key, required this.amount});

  @override
  State<BankTransferScreen> createState() => _BankTransferScreenState();
}

class _BankTransferScreenState extends State<BankTransferScreen> {
  final detailsStream = ShopRepository().watchDetails();
  String? screenshot;

  void addScreenshot() async {
    String? photo = await pickPhoto(maxSize: 1000);
    if (photo != null && mounted) setState(() => screenshot = photo);
  }

  void confirmTransfer() {
    if (screenshot == null) {
      showToast('Please add the screenshot of your payment');
      return;
    }
    Navigator.pop(context, screenshot);
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Bank Transfer',
      children: [LiveData(stream: detailsStream, builder: buildSteps)],
    );
  }

  Widget buildSteps(ShopDetails details) {
    if (details.bankNumber.isEmpty) {
      return const Text(
        'Bank transfer is not ready yet. Please go back and choose another way to pay.',
        textAlign: TextAlign.center,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('1. Send the money to this account:'),
        const SizedBox(height: 8),
        InfoCard(
          child: Column(
            children: [
              InfoRow('Bank', details.bankName),
              InfoRow('Name', details.bankTitle),
              InfoRow('Account', details.bankNumber),
              InfoRow('Amount', money(widget.amount), bold: true),
            ],
          ),
        ),
        const Text('2. Add a screenshot of the payment:'),
        const SizedBox(height: 8),
        if (screenshot != null)
          Image.memory(
            base64Decode(screenshot!),
            height: 300,
            gaplessPlayback: true,
          ),
        TextButton.icon(
          onPressed: addScreenshot,
          icon: const Icon(Icons.add_photo_alternate),
          label: Text(
            screenshot == null ? 'Add Screenshot' : 'Change Screenshot',
          ),
        ),
        const SizedBox(height: 8),
        AppButton(text: 'I Have Paid', onPressed: confirmTransfer),
      ],
    );
  }
}
