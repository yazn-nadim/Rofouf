import 'package:final_project/screens/borrow_items.dart';

enum OrderStatus { preparing, shipped, delivered, all }

List<OrderData> orders = [];

class OrderData {
   String orderId;
   DateTime orderDate;
   Map<String, DateTime> booksWithOrderDate;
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
    required this.booksWithOrderDate,
    required this.isPaid,
    required this.orderDetails,
    required this.status,
    required this.returnDate,
    required this.totalOrderPrice,
    required this.orderCity,
    required this.orderStreet,
  });

  
static OrderData getNewOrder() {
  OrderData order = OrderData(
    orderId: '',
    orderDate: DateTime.now(),
    booksWithOrderDate: {},
    isPaid: false,
    orderDetails: '',
    status: 'قيد التحضير',
    returnDate: DateTime.now(),
    totalOrderPrice: 0.0,
    orderCity: '',
    orderStreet: '',
  );

  return order;
}

static void addOrder(OrderData order) {
  orders.add(order);
}
}




