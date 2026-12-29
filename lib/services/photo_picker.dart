import 'dart:convert';

import 'package:image_picker/image_picker.dart';

import '../widgets/common_widgets.dart';

// Opens the gallery and returns the photo as text (base64), so it can be
// saved in Firestore. Returns null if no photo was picked.
Future<String?> pickPhoto({required double maxSize}) async {
  XFile? photo = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: maxSize,
    maxHeight: maxSize,
    imageQuality: 60,
  );
  if (photo == null) return null;

  final bytes = await photo.readAsBytes();
  if (bytes.length > 300000) {
    showToast('This picture is too big. Please choose another one');
    return null;
  }
  return base64Encode(bytes);
}
