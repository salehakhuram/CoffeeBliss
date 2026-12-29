import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';
import '../input_checks.dart';
import '../managers/session_manager.dart';
import '../repositories/user_repository.dart';
import '../services/error_messages.dart';
import '../widgets/auth_page.dart';
import '../widgets/common_widgets.dart';
import 'admin_dashboard_screen.dart';
import 'dashboard_screen.dart';
import 'signup_screen.dart';

// Login for customers and for admins
class LoginScreen extends StatefulWidget {
  final bool isAdmin;

  const LoginScreen({super.key, required this.isAdmin});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool isBusy = false;
  String? error;

  void login() async {
    // Closes the keyboard, so the message can be seen
    FocusScope.of(context).unfocus();
    String email = emailController.text.trim().toLowerCase();
    String password = passwordController.text;

    // The rules for a strong password are only for new passwords,
    // so people with an old password can still log in.
    String? problem = checkEmail(email);
    if (password.isEmpty) problem ??= 'Please enter the password';
    if (problem != null) {
      setState(() => error = problem);
      return;
    }

    setState(() {
      isBusy = true;
      error = null;
    });
    try {
      await openAccount(email, password).timeout(const Duration(seconds: 45));
      if (!mounted) return;
      showToast('Login Successful');
      openOnlyScreen(
        context,
        SessionManager.instance.user!.isAdmin
            ? const AdminDashboardScreen()
            : const DashboardScreen(),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isBusy = false;
        error = getErrorMessage(e);
      });
    }
  }

  Future<void> openAccount(String email, String password) async {
    final user = await UserRepository().login(email, password);
    // An admin can use both buttons, a customer only the Customer button
    if (widget.isAdmin && !user.isAdmin) {
      await UserRepository().logout();
      throw 'This is a customer account. Go back and use the Customer button';
    }
    await SessionManager.instance.start(user);
  }

  void forgotPassword() async {
    String email = emailController.text.trim().toLowerCase();
    if (checkEmail(email) != null) {
      setState(() => error = 'First write your email in the box');
      return;
    }
    if (await tryOnline(() => UserRepository().sendPasswordReset(email))) {
      showToast('If this email has an account, we sent it a link', long: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      title: widget.isAdmin ? 'Admin Login' : 'Welcome Back',
      subtitle: widget.isAdmin
          ? 'Manage your coffee shop'
          : 'Your coffee is waiting for you',
      error: error,
      fields: [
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
          isPassword: true,
        ),
      ],
      button: AppButton(
        text: isBusy ? 'Please wait...' : 'Login',
        height: 60,
        bold: true,
        onPressed: isBusy ? null : login,
      ),
      links: [
        TextButton(
          onPressed: forgotPassword,
          child: const Text('Forgot password?', style: TextStyle(color: brown)),
        ),
        if (!widget.isAdmin)
          TextButton(
            onPressed: () => openScreen(context, const SignupScreen()),
            child: const Text(
              "Don't have an account? Sign Up",
              style: TextStyle(color: brown, fontWeight: FontWeight.bold),
            ),
          ),
      ],
    );
  }
}
