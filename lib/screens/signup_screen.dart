import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';
import '../input_checks.dart';
import '../repositories/user_repository.dart';
import '../services/error_messages.dart';
import '../widgets/auth_page.dart';
import '../widgets/common_widgets.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();
  bool isBusy = false;
  String? error;

  // Returns the problem, or null if everything is fine
  String? findProblem() {
    return checkName(nameController.text) ??
        checkEmail(emailController.text) ??
        checkNewPassword(passwordController.text) ??
        checkSamePassword(confirmController.text);
  }

  String? checkSamePassword(String text) {
    return text == passwordController.text ? null : 'Passwords do not match';
  }

  void signUp() async {
    // Closes the keyboard, so the message can be seen
    FocusScope.of(context).unfocus();
    String? problem = findProblem();
    if (problem != null) {
      setState(() => error = problem);
      return;
    }

    setState(() {
      isBusy = true;
      error = null;
    });
    try {
      await createAccount();
      if (!mounted) return;
      showToast('Account created. Please log in');
      Navigator.pop(context); // back to the login screen
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isBusy = false;
        error = getErrorMessage(e);
      });
    }
  }

  Future<void> createAccount() async {
    try {
      await UserRepository()
          .signUp(
            nameController.text.trim(),
            emailController.text.trim().toLowerCase(),
            passwordController.text,
          )
          .timeout(const Duration(seconds: 45));
    } finally {
      // Firebase logs in a new user by itself, but we want a real login
      await UserRepository().logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      title: 'Create Account',
      subtitle: 'Join us for a fresh cup',
      error: error,
      fields: [
        LabeledField(
          label: 'Full Name',
          hint: 'Name',
          icon: Icons.person_outline,
          controller: nameController,
          check: checkName,
          maxLength: 50,
          keyboardType: TextInputType.name,
        ),
        LabeledField(
          label: 'Enter Email',
          hint: 'Email',
          icon: Icons.mail_outline,
          controller: emailController,
          check: checkEmail,
          keyboardType: TextInputType.emailAddress,
        ),
        LabeledField(
          label: 'Enter Password',
          hint: 'Password',
          icon: Icons.lock_outline,
          controller: passwordController,
          check: checkNewPassword,
          isPassword: true,
        ),
        LabeledField(
          label: 'Confirm Password',
          hint: 'Confirm Password',
          icon: Icons.lock_outline,
          controller: confirmController,
          check: checkSamePassword,
          isPassword: true,
        ),
      ],
      button: AppButton(
        text: isBusy ? 'Please wait...' : 'Sign Up',
        height: 60,
        bold: true,
        onPressed: isBusy ? null : signUp,
      ),
      links: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'Already have an account? Login',
            style: TextStyle(color: brown, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
