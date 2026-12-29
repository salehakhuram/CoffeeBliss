import 'package:material_ui/material_ui.dart';

import '../input_checks.dart';
import '../managers/cart_manager.dart';
import '../managers/session_manager.dart';
import '../models/app_user.dart';
import '../models/cart_item.dart';
import '../models/coupon.dart';
import '../models/order_data.dart';
import '../models/order_totals.dart';
import '../payment/payment_strategy.dart';
import '../repositories/coupon_repository.dart';
import '../repositories/order_repository.dart';
import '../services/email_service.dart';
import '../services/error_messages.dart';
import '../widgets/common_widgets.dart';
import 'order_confirmation_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final AppUser user = SessionManager.instance.user!;
  final List<CartItem> items = List.of(CartManager.instance.items);
  final double subtotal = CartManager.instance.total;

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final couponController = TextEditingController();

  String paymentMethod = PaymentFactory.all.first.name;
  Coupon? coupon; // the coupon that is used now
  bool isBusy = false;

  OrderTotals get totals {
    return OrderTotals.calculate(subtotal, coupon: coupon);
  }

  @override
  void initState() {
    super.initState();
    nameController.text = user.name;
    phoneController.text = user.phone;
    addressController.text = user.address;
  }

  void applyCoupon() async {
    FocusScope.of(context).unfocus();
    setState(() => coupon = null);
    String code = couponController.text.trim().toUpperCase();
    if (code.isEmpty) {
      showToast('Please enter the coupon code');
      return;
    }
    if (checkCouponCode(code) != null) {
      showToast('This coupon is not valid');
      return;
    }

    setState(() => isBusy = true);
    Coupon? found;
    await tryOnline(() async {
      found = await CouponRepository().find(user.id, code);
    });
    if (!mounted) return;
    setState(() => isBusy = false);
    if (found == null) return; // the customer has seen the message
    if (subtotal < found!.minimum) {
      showToast(
        'This coupon is for orders of ${money(found!.minimum)} or more',
      );
      return;
    }
    setState(() => coupon = found);
    showToast('Coupon applied');
  }

  String? findProblem() {
    if (items.length > OrderRepository.maxItems) {
      return 'One order can have ${OrderRepository.maxItems} different items';
    }
    return checkName(nameController.text) ??
        checkPhone(phoneController.text) ??
        checkAddress(addressController.text);
  }

  void confirmOrder() async {
    String? problem = findProblem();
    if (problem != null) {
      showToast(problem);
      return;
    }

    setState(() => isBusy = true);
    // Before paying, make sure that the prices did not change
    bool isRight = false;
    bool checked = await tryOnline(() async {
      // The admin can delete a coupon while the customer is on this screen
      final code = coupon?.code;
      if (code != null) {
        coupon = null;
        coupon = await CouponRepository().find(user.id, code);
      }
      isRight = await OrderRepository().checkPrices(user.id, items);
    });
    if (!mounted) return;
    if (!checked) {
      setState(() => isBusy = false);
      return;
    }
    if (!isRight) {
      showToast('Some prices have changed. Please check your cart', long: true);
      Navigator.pop(context);
      return;
    }

    // The factory gives the payment class, and pay() works for all of them
    final payment = PaymentFactory.create(paymentMethod);
    final result = await payment.pay(context, totals.total);
    if (result == null) {
      if (mounted) setState(() => isBusy = false);
      return; // the customer went back
    }

    final order = OrderData(
      code: 'ORD${DateTime.now().millisecondsSinceEpoch}',
      userId: user.id,
      customerName: nameController.text.trim(),
      phone: phoneController.text.trim(),
      email: user.email,
      address: addressController.text.trim(),
      paymentMethod: payment.name,
      paymentStatus: result.status,
      paymentReference: result.reference,
      paymentScreenshot: result.screenshot,
      subtotal: totals.subtotal,
      tax: totals.tax,
      discount: totals.discount,
      delivery: totals.delivery,
      coupon: coupon?.code ?? '',
      total: totals.total,
      createdAt: DateTime.now(),
      items: items,
    );

    bool done = await tryOnline(
      () => OrderRepository().placeOrder(order, coupon: coupon),
    );
    if (done) sendOrderEmail(order, 'Thank you! We got your order.');
    if (!mounted) return;
    setState(() => isBusy = false);
    if (done) {
      // Close the cart and the checkout, so the order is not sent twice
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => OrderConfirmationScreen(order: order),
        ),
        (route) => route.isFirst,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Checkout',
      children: [
        LabeledField(
          label: 'Full Name',
          controller: nameController,
          check: checkName,
          maxLength: 50,
        ),
        LabeledField(
          label: 'Phone Number',
          hint: '03001234567',
          controller: phoneController,
          check: checkPhone,
          maxLength: 16,
          keyboardType: TextInputType.phone,
        ),
        LabeledField(
          label: 'Delivery Address',
          hint: 'House, street, city',
          controller: addressController,
          check: checkAddress,
          maxLength: 150,
          keyboardType: TextInputType.streetAddress,
        ),
        const Text('Payment Method'),
        DropdownButton<String>(
          value: paymentMethod,
          isExpanded: true,
          items: [
            for (final method in PaymentFactory.all)
              DropdownMenuItem(value: method.name, child: Text(method.name)),
          ],
          onChanged: (value) => setState(() => paymentMethod = value!),
        ),
        const SizedBox(height: 16),
        LabeledField(label: 'Coupon Code', controller: couponController),
        AppButton(text: 'Apply Coupon', onPressed: isBusy ? null : applyCoupon),
        const SizedBox(height: 16),
        InfoCard(
          child: Column(
            children: [
              InfoRow('Subtotal', money(totals.subtotal)),
              InfoRow('Tax (5%)', money(totals.tax)),
              if (totals.discount > 0)
                InfoRow('Discount', '-${money(totals.discount)}'),
              InfoRow('Delivery charges', money(totals.delivery)),
              InfoRow('Total', money(totals.total), bold: true),
            ],
          ),
        ),
        AppButton(
          text: isBusy ? 'Please wait...' : 'Confirm Order',
          height: 60,
          bold: true,
          onPressed: isBusy ? null : confirmOrder,
        ),
      ],
    );
  }
}
