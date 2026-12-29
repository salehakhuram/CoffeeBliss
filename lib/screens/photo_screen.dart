import 'dart:convert';

import 'package:material_ui/material_ui.dart';

// Shows a payment screenshot on the full screen. Two fingers make it bigger.
class PhotoScreen extends StatelessWidget {
  final String photo; // as text (base64)

  const PhotoScreen({super.key, required this.photo});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Payment Screenshot'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: InteractiveViewer(
        maxScale: 5,
        child: Center(child: Image.memory(base64Decode(photo))),
      ),
    );
  }
}
