import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';
import 'common_widgets.dart';

// Design of the Login and Sign Up screens:
// a brown top with the logo, and a white card with the boxes.
class AuthPage extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? error; // shown in red above the button
  final List<Widget> fields;
  final Widget button;
  final List<Widget> links;

  const AuthPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.error,
    required this.fields,
    required this.button,
    required this.links,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            buildTop(context),
            // Moves the card up, so it covers a part of the brown top
            Transform.translate(
              offset: const Offset(0, -36),
              child: buildCard(),
            ),
            ...links,
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget buildTop(BuildContext context) {
    return BrownTop(
      bottomSpace: 60,
      child: Column(
        children: [
          BackRow(onTap: () => Navigator.pop(context), color: cartBg),
          Image.asset('assets/images/logo.png', height: 130),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: slantedFont.copyWith(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: slantedFont.copyWith(fontSize: 16, color: cartBg),
          ),
        ],
      ),
    );
  }

  Widget buildCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x334E342E),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...fields,
          if (error != null)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFDECEA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                error!,
                style: const TextStyle(color: Color(0xFFB3261E), fontSize: 15),
              ),
            ),
          button,
        ],
      ),
    );
  }
}
