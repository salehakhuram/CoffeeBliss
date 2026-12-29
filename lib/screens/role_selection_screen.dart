import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';
import '../widgets/common_widgets.dart';
import 'login_screen.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Image.asset('assets/images/logo.png', height: 220),
              const SizedBox(height: 32),
              Text(
                'Who are you?',
                style: slantedFont.copyWith(
                  color: brown,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: AppButton(
                  text: 'Customer',
                  height: 60,
                  bold: true,
                  onPressed: () {
                    openScreen(context, const LoginScreen(isAdmin: false));
                  },
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: AppButton(
                  text: 'Admin',
                  height: 60,
                  bold: true,
                  onPressed: () {
                    openScreen(context, const LoginScreen(isAdmin: true));
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
