import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';
import '../widgets/common_widgets.dart';
import 'role_selection_screen.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Image.asset('assets/images/logo.png', height: 260),
              const SizedBox(height: 28),
              Text(
                'Welcome to Coffee Bliss',
                textAlign: TextAlign.center,
                style: slantedFont.copyWith(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: brown,
                ),
              ),
              const SizedBox(height: 36),
              SizedBox(
                width: 180,
                child: AppButton(
                  text: 'Open',
                  height: 60,
                  bold: true,
                  onPressed: () {
                    openScreen(context, const RoleSelectionScreen());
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
