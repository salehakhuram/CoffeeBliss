import 'order_data.dart';

// Sales numbers for the admin. Cancelled orders are not counted.
class SalesSummary {
  int orderCount = 0;
  double totalSales = 0;
  double todaySales = 0;
  Map<String, int> itemsSold = {}; // item name and how many were sold

  SalesSummary(List<OrderData> orders) {
    String today = DateTime.now().toString().substring(0, 10);
    for (final order in orders) {
      if (order.status == OrderStatus.cancelled) continue;
      if (order.paymentStatus == PaymentStatus.rejected) continue;
      orderCount++;
      totalSales += order.total;
      if (order.dateText.startsWith(today)) todaySales += order.total;
      for (final item in order.items) {
        itemsSold[item.name] = (itemsSold[item.name] ?? 0) + item.quantity;
      }
    }
  }

  // The 5 items that sold the most
  List<MapEntry<String, int>> get topItems {
    final list = itemsSold.entries.toList();
    list.sort((a, b) => b.value.compareTo(a.value));
    return list.take(5).toList();
  }
}
