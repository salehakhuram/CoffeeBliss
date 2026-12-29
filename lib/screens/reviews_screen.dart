import 'package:material_ui/material_ui.dart';

import '../models/review.dart';
import '../repositories/review_repository.dart';
import '../widgets/common_widgets.dart';

// The admin reads the feedback of the customers here
class ReviewsScreen extends StatefulWidget {
  const ReviewsScreen({super.key});

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  final reviewStream = ReviewRepository().watchReviews();

  String getSummary(List<Review> reviews) {
    if (reviews.isEmpty) return 'No feedback yet';
    int sum = 0;
    for (final review in reviews) {
      sum += review.rating;
    }
    String average = (sum / reviews.length).toStringAsFixed(1);
    return 'Average: $average of 5 (${reviews.length} reviews)';
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Customer Feedback',
      children: [
        LiveData(
          stream: reviewStream,
          builder: (reviews) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(getSummary(reviews), textAlign: TextAlign.center),
              const SizedBox(height: 12),
              for (final review in reviews) buildReview(review),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildReview(Review review) {
    return InfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            review.customerName,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          StarRow(rating: review.rating),
          if (review.order.isNotEmpty) Text('Order ${review.order}'),
          const SizedBox(height: 6),
          Text(review.comment),
          Text(
            review.createdAt.toString().substring(0, 16),
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
