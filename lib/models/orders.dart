enum OrderStatus { preparing, shipped, delivered, all }

List<OrderData> orders = [];

DateTime startOfToday() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

String formatDate(DateTime date) {
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '${date.year}/$m/$d';
}

class OrderBookItem {
  final String bookId;
  final String title;
  final int count;
  final DateTime returnDate;

  OrderBookItem({
    required this.bookId,
    required this.title,
    required this.count,
    required this.returnDate,
  });
}

class OrderData {
  String orderId;
  DateTime orderDate;
  List<OrderBookItem> items;
  DateTime returnDate;
  bool isPaid;
  String orderDetails;
  String status;
  double totalOrderPrice;
  String orderCity;
  String orderStreet;

  OrderData({
    required this.orderId,
    required this.orderDate,
    required this.items,
    required this.isPaid,
    required this.orderDetails,
    required this.status,
    required this.returnDate,
    required this.totalOrderPrice,
    required this.orderCity,
    required this.orderStreet,
  });

  static OrderData getNewOrder() {
    final today = startOfToday();
    return OrderData(
      orderId: '',
      orderDate: today,
      items: const [],
      isPaid: false,
      orderDetails: '',
      status: 'قيد التحضير',
      returnDate: today,
      totalOrderPrice: 0.0,
      orderCity: '',
      orderStreet: '',
    );
  }

  static void addOrder(OrderData order) {
    orders.add(order);
  }
}
