import 'package:material_ui/material_ui.dart';

import '../managers/session_manager.dart';
import '../repositories/review_repository.dart';
import '../services/error_messages.dart';
import '../widgets/common_widgets.dart';

class FeedbackScreen extends StatefulWidget {
  final String? orderCode; // null for general feedback

  const FeedbackScreen({super.key, this.orderCode});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final commentController = TextEditingController();
  int rating = 0;
  bool isBusy = false;

  void send() async {
    String comment = commentController.text.trim();
    if (rating == 0) {
      showToast('Please choose the stars');
      return;
    }
    if (comment.isEmpty) {
      showToast('Please write your feedback');
      return;
    }

    setState(() => isBusy = true);
    bool done = await tryOnline(
      () => ReviewRepository().add(
        SessionManager.instance.user!,
        rating,
        comment,
        orderCode: widget.orderCode,
      ),
    );
    if (!mounted) return;
    setState(() => isBusy = false);
    if (done) {
      showToast('Thank you for your feedback');
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Feedback',
      children: [
        if (widget.orderCode != null) ...[
          Text('Order ${widget.orderCode}', textAlign: TextAlign.center),
          const SizedBox(height: 12),
        ],
        Center(
          child: StarRow(
            rating: rating,
            size: 44,
            onChanged: (stars) => setState(() => rating = stars),
          ),
        ),
        const SizedBox(height: 20),
        LabeledField(
          label: 'How was your coffee?',
          hint: 'Write your feedback',
          controller: commentController,
          maxLength: 300,
        ),
        AppButton(
          text: isBusy ? 'Please wait...' : 'Send Feedback',
          onPressed: isBusy ? null : send,
        ),
      ],
    );
  }
}
