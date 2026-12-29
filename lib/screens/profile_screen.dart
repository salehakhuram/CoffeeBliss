import 'package:material_ui/material_ui.dart';

import '../input_checks.dart';
import '../managers/session_manager.dart';
import '../models/app_user.dart';
import '../repositories/user_repository.dart';
import '../services/error_messages.dart';
import '../widgets/common_widgets.dart';

// Profile of the customer or the admin who is logged in
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AppUser user = SessionManager.instance.user!;

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final oldPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmController = TextEditingController();
  final newAdminController = TextEditingController();

  @override
  void initState() {
    super.initState();
    nameController.text = user.name;
    phoneController.text = user.phone;
    addressController.text = user.address;
  }

  void saveDetails() async {
    String name = nameController.text.trim();
    // The phone and the address can stay empty here
    String? problem =
        checkName(name) ??
        optional(checkPhone)(phoneController.text) ??
        optional(checkAddress)(addressController.text);
    if (problem != null) {
      showToast(problem);
      return;
    }
    bool done = await tryOnline(() async {
      await UserRepository().updateDetails(
        user.id,
        name: name,
        phone: phoneController.text.trim(),
        address: addressController.text.trim(),
      );
      await SessionManager.instance.refresh();
    });
    if (done) showToast('Profile saved');
  }

  String? checkSamePassword(String text) {
    return text == newPasswordController.text ? null : 'Passwords do not match';
  }

  String? findPasswordProblem() {
    if (oldPasswordController.text.isEmpty) {
      return 'Please enter your current password';
    }
    if (oldPasswordController.text == newPasswordController.text) {
      return 'The new password must be different';
    }
    return checkNewPassword(newPasswordController.text) ??
        checkSamePassword(confirmController.text);
  }

  void changePassword() async {
    String? problem = findPasswordProblem();
    if (problem != null) {
      showToast(problem, long: true);
      return;
    }
    bool done = await tryOnline(
      () => UserRepository().changePassword(
        oldPasswordController.text,
        newPasswordController.text,
      ),
    );
    if (done && mounted) {
      oldPasswordController.clear();
      newPasswordController.clear();
      confirmController.clear();
      showToast('Password changed');
    }
  }

  // The person must sign up as a customer first
  void addAdmin() async {
    String email = newAdminController.text.trim().toLowerCase();
    String? problem = checkEmail(email);
    if (problem != null) {
      showToast(problem);
      return;
    }
    if (!await confirm(context, 'Make $email an admin?', 'Yes')) return;
    await tryOnline(() async {
      bool found = await UserRepository().makeAdmin(email);
      showToast(found ? '$email is an admin now' : 'No account has this email');
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: user.isAdmin ? 'Admin Profile' : 'My Profile',
      children: [
        InfoRow('Email', user.email),
        const SizedBox(height: 12),
        LabeledField(
          label: 'Name',
          controller: nameController,
          check: checkName,
          maxLength: 50,
        ),
        LabeledField(
          label: 'Phone',
          controller: phoneController,
          check: optional(checkPhone),
          maxLength: 16,
          keyboardType: TextInputType.phone,
        ),
        LabeledField(
          label: 'Address',
          controller: addressController,
          check: optional(checkAddress),
          maxLength: 150,
        ),
        AppButton(text: 'Save Profile', onPressed: saveDetails),
        const SizedBox(height: 28),
        LabeledField(
          label: 'Current Password',
          controller: oldPasswordController,
          isPassword: true,
        ),
        LabeledField(
          label: 'New Password',
          controller: newPasswordController,
          isPassword: true,
          check: checkNewPassword,
        ),
        LabeledField(
          label: 'Confirm New Password',
          controller: confirmController,
          isPassword: true,
          check: checkSamePassword,
        ),
        AppButton(text: 'Change Password', onPressed: changePassword),
        if (user.isAdmin) ...[
          const SizedBox(height: 28),
          LabeledField(
            label: 'Add another admin',
            hint: 'Email of their account',
            controller: newAdminController,
            check: checkEmail,
            keyboardType: TextInputType.emailAddress,
          ),
          AppButton(text: 'Make Admin', onPressed: addAdmin),
        ],
      ],
    );
  }
}
