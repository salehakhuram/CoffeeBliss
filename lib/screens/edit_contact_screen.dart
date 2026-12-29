import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';
import '../input_checks.dart';
import '../models/shop_details.dart';
import '../repositories/shop_repository.dart';
import '../services/error_messages.dart';
import '../widgets/common_widgets.dart';
import 'maps_screen.dart';

// The admin changes the contact details and the bank account here
class EditContactScreen extends StatefulWidget {
  final ShopDetails details;

  const EditContactScreen({super.key, required this.details});

  @override
  State<EditContactScreen> createState() => _EditContactScreenState();
}

class _EditContactScreenState extends State<EditContactScreen> {
  late final phoneController = TextEditingController(
    text: widget.details.phone,
  );
  late final emailController = TextEditingController(
    text: widget.details.email,
  );
  late final addressController = TextEditingController(
    text: widget.details.address,
  );
  late final hoursController = TextEditingController(
    text: widget.details.hours,
  );
  late final bankNameController = TextEditingController(
    text: widget.details.bankName,
  );
  late final bankTitleController = TextEditingController(
    text: widget.details.bankTitle,
  );
  late final bankNumberController = TextEditingController(
    text: widget.details.bankNumber,
  );
  late LatLng place = LatLng(widget.details.latitude, widget.details.longitude);
  bool isBusy = false;

  void pickPlace() async {
    final newPlace = await Navigator.push<LatLng>(
      context,
      MaterialPageRoute(
        builder: (context) => MapsScreen(place: place, canPick: true),
      ),
    );
    if (newPlace == null || !mounted) return;
    setState(() => place = newPlace);
    showToast('Place selected. Now press Save');
  }

  String? findProblem() {
    String? problem =
        checkPhone(phoneController.text) ??
        checkEmail(emailController.text) ??
        checkAddress(addressController.text);
    if (problem != null) return problem;
    if (hoursController.text.trim().isEmpty) {
      return 'Please enter the opening hours';
    }

    // The bank account can be empty, but it cannot be half filled
    String bank = bankNameController.text.trim();
    String title = bankTitleController.text.trim();
    String number = bankNumberController.text.trim();
    if (bank.isEmpty && title.isEmpty && number.isEmpty) return null;
    if (bank.isEmpty || title.isEmpty || number.isEmpty) {
      return 'Please fill all 3 boxes of the bank account';
    }
    return checkBankNumber(number);
  }

  void save() async {
    String? problem = findProblem();
    if (problem != null) {
      showToast(problem);
      return;
    }

    setState(() => isBusy = true);
    bool done = await tryOnline(
      () => ShopRepository().save(
        ShopDetails(
          phone: phoneController.text.trim(),
          email: emailController.text.trim(),
          address: addressController.text.trim(),
          hours: hoursController.text.trim(),
          latitude: place.latitude,
          longitude: place.longitude,
          bankName: bankNameController.text.trim(),
          bankTitle: bankTitleController.text.trim(),
          bankNumber: bankNumberController.text.trim(),
        ),
      ),
    );
    if (!mounted) return;
    setState(() => isBusy = false);
    if (done) {
      showToast('Details saved');
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Edit Details',
      children: [
        LabeledField(
          label: 'Phone',
          controller: phoneController,
          check: checkPhone,
          maxLength: 16,
          keyboardType: TextInputType.phone,
        ),
        LabeledField(
          label: 'Email',
          controller: emailController,
          check: checkEmail,
          keyboardType: TextInputType.emailAddress,
        ),
        LabeledField(
          label: 'Address',
          controller: addressController,
          check: checkAddress,
          maxLength: 150,
        ),
        LabeledField(label: 'Opening Hours', controller: hoursController),
        AppButton(
          text: 'Pick Place on Map',
          color: brownn,
          onPressed: pickPlace,
        ),
        const SizedBox(height: 24),
        const Text('Bank account for customers who pay by bank transfer:'),
        const SizedBox(height: 12),
        LabeledField(
          label: 'Bank Name',
          hint: 'For example: Meezan Bank, JazzCash',
          controller: bankNameController,
        ),
        LabeledField(label: 'Account Title', controller: bankTitleController),
        LabeledField(
          label: 'Account Number / IBAN',
          controller: bankNumberController,
          check: checkBankNumber,
        ),
        AppButton(
          text: isBusy ? 'Please wait...' : 'Save',
          onPressed: isBusy ? null : save,
        ),
      ],
    );
  }
}
