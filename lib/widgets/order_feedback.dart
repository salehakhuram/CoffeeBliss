import 'package:material_ui/material_ui.dart';

import '../repositories/review_repository.dart';
import '../screens/feedback_screen.dart';
import 'common_widgets.dart';

// Feedback of the customer for one order: a button, or the stars after that
class OrderFeedback extends StatefulWidget {
  final String code;

  const OrderFeedback({super.key, required this.code});

  @override
  State<OrderFeedback> createState() => _OrderFeedbackState();
}

class _OrderFeedbackState extends State<OrderFeedback> {
  late final reviewStream = ReviewRepository().watchOrderReview(widget.code);

  @override
  Widget build(BuildContext context) {
    return LiveData(
      stream: reviewStream,
      builder: (review) {
        if (review == null) {
          return Center(
            child: TextButton.icon(
              icon: const Icon(Icons.star, color: Colors.amber),
              label: const Text('Give Feedback'),
              onPressed: () =>
                  openScreen(context, FeedbackScreen(orderCode: widget.code)),
            ),
          );
        }
        return Column(
          children: [
            const Text('Your feedback'),
            StarRow(rating: review.rating),
            Text(review.comment, textAlign: TextAlign.center),
          ],
        );
      },
    );
  }
}
