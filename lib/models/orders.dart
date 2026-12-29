import 'package:final_project/screens/borrow_items.dart';

enum OrderStatus { preparing, shipped, delivered, all }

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
}

List<OrderData> orders = [];

void createMyOrders() {
  orders.clear();
  for (final order in getAllOrders()) {
    orders.add(order);
    
  }
}
