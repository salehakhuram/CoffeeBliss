import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/order_data.dart';
import '../shop_info.dart';
import '../widgets/common_widgets.dart';

// Sends an email about an order with the free website emailjs.com.
// If the email fails, the order is still saved.
Future<void> sendOrderEmail(OrderData order, String message) async {
  if (ShopInfo.emailServiceId.isEmpty) return; // not set up yet

  try {
    final response = await http.post(
      Uri.parse('https://api.emailjs.com/api/v1.0/email/send'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'service_id': ShopInfo.emailServiceId,
        'template_id': ShopInfo.emailTemplateId,
        'user_id': ShopInfo.emailPublicKey,
        // The email template uses these names, for example {{order_id}}
        'template_params': {
          'to_email': order.email,
          'customer_name': order.customerName,
          'message': message,
          'order_id': order.code,
          'items': [
            for (final item in order.items) '${item.quantity} x ${item.name}',
          ].join(', '),
          'total': money(order.total),
          'payment': order.paymentMethod,
          'address': order.address,
        },
      }),
    );
    debugPrint('Email: ${response.statusCode} ${response.body}');
  } catch (e) {
    debugPrint('Email was not sent: $e');
  }
}
