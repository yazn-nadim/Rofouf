import 'package:final_project/core/app_colors.dart';
import 'package:final_project/models/orders.dart';
import 'package:flutter/material.dart';

class MyOrders extends StatefulWidget {
  const MyOrders({super.key});

  @override
  State<MyOrders> createState() => _MyOrdersState();
}


String formatOrderDate(DateTime date) {
  final year = date.year.toString();
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year/$month/$day';
}

void showOrderDetailsDialog(BuildContext context, OrderData order) {
  final paymentText = order.isPaid ? 'مدفوع' : 'غير مدفوع';
  final priceText = '${order.totalOrderPrice.toInt()} ل.س';

  showDialog(
    context: context,
    builder: (dialogContext) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'تفاصيل الطلب ${order.orderId}',
          style: const TextStyle(
            color: AppColors.navy,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _detailRow('المدينة:', order.orderCity),
            const SizedBox(height: 8),
            _detailRow('العنوان:', '${order.orderCity} - ${order.orderStreet}'),
            const SizedBox(height: 8),
            _detailRow('ثمن الطلب:', priceText),
            const SizedBox(height: 8),
            _detailRow('حالة الدفع:', paymentText),
            if (order.orderDetails.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              _detailRow('التفاصيل:', order.orderDetails),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(
              'إغلاق',
              style: TextStyle(
                color: AppColors.navy,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}



Widget _detailRow(String label, String value) {
  return RichText(
    text: TextSpan(
      style: const TextStyle(fontSize: 14, color: AppColors.navy),
      children: [
        TextSpan(
          text: '$label ',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        TextSpan(
          text: value,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      ],
    ),
  );
}

Widget createCard(BuildContext context, OrderData order) {
  final entries = order.booksWithOrderDate.entries.toList();

  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: AppColors.border),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'طلب: ${order.orderId}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  formatOrderDate(order.orderDate),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              child: Text(
                order.status,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ListView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: entries.length,
          itemBuilder: (_, i) {
            final item = entries[i];
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      item.key,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.navy,
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'الارجاع: ${formatOrderDate(item.value)}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const Divider(color: AppColors.border, height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Text(
                order.isPaid ? 'مدفوع' : 'غير مدفوع',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: order.isPaid ? AppColors.success : AppColors.danger,
                ),
              ),
            ),
            TextButton(
              onPressed: () => showOrderDetailsDialog(context, order),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.rust,
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'تفاصيل الطلب <',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

Widget buildOrderList(OrderStatus state) {
  final List<OrderData> filterList = [];

  switch (state) {
    case OrderStatus.delivered:
      for (final order in orders) {
        if (order.status == 'مستلمة') {
          filterList.add(order);
        }
      }
      break;
    case OrderStatus.preparing:
      for (final order in orders) {
        if (order.status == 'قيد التحضير') {
          filterList.add(order);
        }
      }
      break;
    case OrderStatus.shipped:
      for (final order in orders) {
        if (order.status == 'تم الارسال' || order.status == 'تم الإرسال') {
          filterList.add(order);
        }
      }
      break;
    case OrderStatus.all:
      filterList.addAll(orders);
      break;
  }

  if (filterList.isEmpty) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              child: const Icon(
                Icons.receipt_long_outlined,
                size: 38,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'لا توجد طلبات حالياً',
              style: TextStyle(
                color:AppColors.textMuted,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  return ListView.builder(
    padding: const EdgeInsets.only(top: 8, bottom: 24),
    itemCount: filterList.length,
    itemBuilder: (context, i) => createCard(context, filterList[i]),
  );
}

class _MyOrdersState extends State<MyOrders> {
  @override
  void initState() {
    super.initState();
    createMyOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: DefaultTabController(
        length: 4,
        child: Scaffold(
          backgroundColor: AppColors.cream,
          appBar: AppBar(
            backgroundColor: AppColors.cream,
            centerTitle: false,
            elevation: 0,
            iconTheme: const IconThemeData(color: AppColors.navy),
            title: const Text(
              'طلباتي',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.navy,
              ),
            ),
            bottom: const TabBar(
              indicatorColor: AppColors.navy,
              labelColor: AppColors.navy,
              unselectedLabelColor: AppColors.textMuted,
              tabs: [
                Tab(child: Text('الكل')),
                Tab(child: Text('قيد التحضير')),
                Tab(child: Text('تم الارسال')),
                Tab(child: Text('مستلمة')),
              ],
            ),
          ),
          body: SafeArea(
            top: false,
            child: TabBarView(
              children: [
                buildOrderList(OrderStatus.all),
                buildOrderList(OrderStatus.preparing),
                buildOrderList(OrderStatus.shipped),
                buildOrderList(OrderStatus.delivered),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
