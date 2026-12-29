import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';
import '../services/default_menu.dart';
import '../services/error_messages.dart';

// Lets us show a message from any place in the app (used in main.dart)
final messengerKey = GlobalKey<ScaffoldMessengerState>();

// Small message at the bottom of the screen
void showToast(String message, {bool long = false}) {
  messengerKey.currentState
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: brown,
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: long ? 4 : 2),
      ),
    );
}

// Opens a new screen on top of the current one
void openScreen(BuildContext context, Widget screen) {
  Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
}

// Opens a new screen and closes the current one
void replaceScreen(BuildContext context, Widget screen) {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (context) => screen),
  );
}

// Back arrow with the word "Back"
class BackRow extends StatelessWidget {
  final VoidCallback onTap;
  final Color color;
  final double fontSize;
  final bool bold;

  const BackRow({
    super.key,
    required this.onTap,
    this.color = brown,
    this.fontSize = 18,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.arrow_back_ios, size: 24, color: color),
              const SizedBox(width: 4),
              Text(
                'Back',
                style: TextStyle(
                  color: color,
                  fontSize: fontSize,
                  fontWeight: bold ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Rounded button with white text, used on every screen
class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final Color color;
  final double height;
  final bool bold;

  const AppButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.color = brown,
    this.height = 48,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          disabledBackgroundColor: color,
          disabledForegroundColor: Colors.white54,
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: height >= 60 ? 18 : null,
            fontWeight: bold ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

// White text box with a border.
// Password boxes also get an eye button to show or hide the text.
class BoxTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final bool isPassword;
  final TextInputType? keyboardType;
  final int? maxLength;
  final Color borderColor;
  final double radius;
  final Color textColor;
  final Color hintColor;
  final IconData? icon;
  final String? errorText;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;

  const BoxTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.isPassword = false,
    this.keyboardType,
    this.maxLength,
    this.borderColor = brown,
    this.radius = 16,
    this.textColor = Colors.black,
    this.hintColor = Colors.grey,
    this.icon,
    this.errorText,
    this.onSubmitted,
    this.onChanged,
  });

  @override
  State<BoxTextField> createState() => _BoxTextFieldState();
}

class _BoxTextFieldState extends State<BoxTextField> {
  bool isHidden = true;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(widget.radius),
      borderSide: BorderSide(color: widget.borderColor),
    );

    return TextField(
      controller: widget.controller,
      obscureText: widget.isPassword && isHidden,
      // The keyboard must not change or remember a password
      autocorrect: !widget.isPassword,
      enableSuggestions: !widget.isPassword,
      keyboardType: widget.keyboardType,
      maxLength: widget.maxLength,
      onSubmitted: widget.onSubmitted,
      onChanged: widget.onChanged,
      style: TextStyle(color: widget.textColor),
      decoration: InputDecoration(
        hintText: widget.hint,
        hintStyle: TextStyle(color: widget.hintColor),
        errorText: widget.errorText,
        errorMaxLines: 3,
        prefixIcon: widget.icon == null
            ? null
            : Icon(widget.icon, color: brownn),
        suffixIcon: widget.isPassword
            ? IconButton(
                tooltip: isHidden ? 'Show password' : 'Hide password',
                icon: Icon(
                  isHidden ? Icons.visibility_off : Icons.visibility,
                  color: brown,
                ),
                onPressed: () => setState(() => isHidden = !isHidden),
              )
            : null,
        counterText: '',
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.all(12),
        border: border,
        enabledBorder: border,
        focusedBorder: border,
      ),
    );
  }
}

// Opens a new screen and closes all the others (used for login and logout)
void openOnlyScreen(BuildContext context, Widget screen) {
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (context) => screen),
    (route) => false,
  );
}

// 1250 becomes Rs 1,250
String money(double amount) {
  String text = amount.toStringAsFixed(0);
  // Puts a comma before every group of 3 digits
  text = text.replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (match) => ',');
  return 'Rs $text';
}

// Asks a question and returns true if the user presses the button
Future<bool> confirm(
  BuildContext context,
  String question,
  String button,
) async {
  bool? answer = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      content: Text(question),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('No'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(button),
        ),
      ],
    ),
  );
  return answer == true;
}

// Brown top with round corners, used on the login and the dashboard
class BrownTop extends StatelessWidget {
  final Widget child;
  final double bottomSpace;

  const BrownTop({super.key, required this.child, this.bottomSpace = 24});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16, 8, 16, bottomSpace),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3E2723), brownn],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
      ),
      child: SafeArea(bottom: false, child: child),
    );
  }
}

// Page with a back button, a title and scrolling. Most screens use it.
class AppPage extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const AppPage({super.key, required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BackRow(onTap: () => Navigator.pop(context)),
              Text(
                title,
                textAlign: TextAlign.center,
                style: slantedFont.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: brown,
                ),
              ),
              const SizedBox(height: 16),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

// Observer pattern: listens to live data and draws it again when it changes.
// It also shows the loading circle and the error message.
class LiveData<T> extends StatelessWidget {
  final Stream<T> stream;
  final Widget Function(T data) builder;

  const LiveData({super.key, required this.stream, required this.builder});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<T>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text(getErrorMessage(snapshot.error!)));
        }
        // The data itself can be null, so look if it has arrived
        if (!snapshot.hasData &&
            snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        return builder(snapshot.data as T);
      },
    );
  }
}

// Text box with a label above it.
// If a check is given, its message is shown in red while the user writes.
class LabeledField extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final String hint;
  final bool isPassword;
  final TextInputType? keyboardType;
  final int? maxLength;
  final IconData? icon;
  final String? Function(String text)? check;

  const LabeledField({
    super.key,
    required this.label,
    required this.controller,
    this.hint = '',
    this.isPassword = false,
    this.keyboardType,
    this.maxLength,
    this.icon,
    this.check,
  });

  @override
  State<LabeledField> createState() => _LabeledFieldState();
}

class _LabeledFieldState extends State<LabeledField> {
  String? problem;

  void onChanged(String text) {
    // An empty box shows no error until the button is pressed
    setState(() => problem = text.isEmpty ? null : widget.check?.call(text));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.label,
            style: slantedFont.copyWith(color: brown, fontSize: 17),
          ),
          const SizedBox(height: 6),
          BoxTextField(
            controller: widget.controller,
            hint: widget.hint,
            hintColor: hintBrown,
            icon: widget.icon,
            isPassword: widget.isPassword,
            keyboardType: widget.keyboardType,
            maxLength: widget.maxLength,
            errorText: problem,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

// White box with round corners
class InfoCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;

  const InfoCard({super.key, required this.child, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.all(14), child: child),
      ),
    );
  }
}

// One line with a label on the left and a value on the right
class InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;

  const InfoRow(this.label, this.value, {super.key, this.bold = false});

  @override
  Widget build(BuildContext context) {
    TextStyle style = TextStyle(
      fontSize: 15,
      color: Colors.black,
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label  ', style: style),
          Expanded(
            child: Text(value, textAlign: TextAlign.end, style: style),
          ),
        ],
      ),
    );
  }
}

// Row of 5 stars. It can be tapped only if onChanged is given.
class StarRow extends StatelessWidget {
  final int rating;
  final ValueChanged<int>? onChanged;
  final double size;

  const StarRow({
    super.key,
    required this.rating,
    this.onChanged,
    this.size = 20,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int star = 1; star <= 5; star++)
          GestureDetector(
            onTap: onChanged == null ? null : () => onChanged!(star),
            child: Icon(
              star <= rating ? Icons.star : Icons.star_border,
              color: Colors.amber,
              size: size,
            ),
          ),
      ],
    );
  }
}

// Shows a picture of the app, or a photo that the admin picked.
// Photos are saved online as text (base64) inside the menu item.
class ItemImage extends StatelessWidget {
  final String image;
  final double? width;
  final double height;

  const ItemImage(this.image, {super.key, this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    if (image.startsWith('assets/')) {
      return Image.asset(
        image,
        width: width,
        height: height,
        fit: image == defaultImage ? BoxFit.contain : BoxFit.cover,
      );
    }
    return Image.memory(
      base64Decode(image),
      width: width,
      height: height,
      fit: BoxFit.cover,
      gaplessPlayback: true,
    );
  }
}
