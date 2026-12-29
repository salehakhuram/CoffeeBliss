import 'package:material_ui/material_ui.dart';

import '../input_checks.dart';
import '../models/coupon.dart';
import '../repositories/coupon_repository.dart';
import '../services/error_messages.dart';
import '../widgets/common_widgets.dart';

// The admin adds and deletes the coupons here
class CouponManagementScreen extends StatefulWidget {
  const CouponManagementScreen({super.key});

  @override
  State<CouponManagementScreen> createState() => _CouponManagementScreenState();
}

class _CouponManagementScreenState extends State<CouponManagementScreen> {
  final couponStream = CouponRepository().watchCoupons();
  final codeController = TextEditingController();
  final percentController = TextEditingController();
  final minimumController = TextEditingController();
  bool isBusy = false;

  void addCoupon() async {
    FocusScope.of(context).unfocus();
    String? problem =
        checkCouponCode(codeController.text) ??
        checkPercent(percentController.text) ??
        checkMinimum(minimumController.text);
    if (problem != null) {
      showToast(problem);
      return;
    }

    final code = codeController.text.trim().toUpperCase();
    final coupon = Coupon(
      code: code,
      id: '$code-${DateTime.now().millisecondsSinceEpoch}',
      percent: int.parse(percentController.text.trim()),
      minimum: readPrice(minimumController.text)!.toDouble(),
    );
    setState(() => isBusy = true);
    bool done = await tryOnline(() => CouponRepository().add(coupon));
    if (!mounted) return;
    setState(() => isBusy = false);
    if (done) {
      showToast('${coupon.code} added');
      codeController.clear();
      percentController.clear();
      minimumController.clear();
    }
  }

  void deleteCoupon(Coupon coupon) async {
    if (!await confirm(context, 'Delete ${coupon.code}?', 'Delete')) return;
    if (await tryOnline(() => CouponRepository().delete(coupon.code))) {
      showToast('${coupon.code} deleted');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Coupons',
      children: [
        LabeledField(
          label: 'Code',
          hint: 'e.g. DISCOUNT20',
          controller: codeController,
          check: checkCouponCode,
          maxLength: 20,
        ),
        LabeledField(
          label: 'Discount (%)',
          hint: 'e.g. 20',
          controller: percentController,
          check: checkPercent,
          maxLength: 2,
          keyboardType: TextInputType.number,
        ),
        LabeledField(
          label: 'Smallest Order (Rs)',
          hint: 'e.g. 2000, or 0 for every order',
          controller: minimumController,
          check: checkMinimum,
          keyboardType: TextInputType.number,
        ),
        AppButton(
          text: isBusy ? 'Please wait...' : 'Add Coupon',
          onPressed: isBusy ? null : addCoupon,
        ),
        const SizedBox(height: 16),
        LiveData(
          stream: couponStream,
          builder: (coupons) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (coupons.isEmpty)
                const Text('No coupons yet', textAlign: TextAlign.center),
              for (final coupon in coupons) buildCoupon(coupon),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildCoupon(Coupon coupon) {
    return InfoCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  coupon.code,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  '${coupon.percent}% off orders of '
                  '${money(coupon.minimum)} or more',
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Delete ${coupon.code}',
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () => deleteCoupon(coupon),
          ),
        ],
      ),
    );
  }
}
