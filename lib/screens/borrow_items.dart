import 'package:final_project/core/app_colors.dart';
import 'package:final_project/models/book.dart';
import 'package:final_project/models/orders.dart';
import 'package:final_project/widgets/book_cover_thumbnail.dart';
import 'package:flutter/material.dart';

class BorrowItem {
  final Book book;
  int count;
  DateTime returnDate;
  BorrowItem({required this.book, this.count = 1, required this.returnDate});
}

List<OrderData> allOrders = [];

const String shamCashRofouf = '9224 5249 5932 9802';



OrderData _createNewOrder()
{
  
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

OrderData order=_createNewOrder();
            
void addOrder(OrderData order) {
  allOrders.add(order);
}





List<OrderData> getAllOrders() => allOrders;
final List<BorrowItem> borrowingCart = [];

void addBookToBorrowCart(Book book) {
  final index = borrowingCart.indexWhere((item) => identical(item.book, book));
  if (index >= 0) {
    if (borrowingCart[index].count < book.quantity) {
      borrowingCart[index].count++;
    }
  } else if (book.quantity > 0) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    borrowingCart.add(BorrowItem(book: book, count: 1, returnDate: today));
    order.booksWithOrderDate[book.title] = today;//=====
  }
}

class BorrowItems extends StatefulWidget {
  final Book? selectedBook;
  final bool fromCart;
  const BorrowItems({super.key, this.selectedBook, this.fromCart = false});

  @override
  State<BorrowItems> createState() => _BorrowItemsState();
}

class _BorrowItemsState extends State<BorrowItems> {
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _streetController = TextEditingController();

  String _paymentMethod = 'cash';
  String? _shamCashName;// ============ 
  String? _shamCashReceipt; //===========
  late List<BorrowItem> _items;

  DateTime get _startday {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void initState() {
    super.initState();
    final today = _startday;
    _items = widget.fromCart ? List<BorrowItem>.from(borrowingCart) : [];

    if (!widget.fromCart &&
        widget.selectedBook != null &&
        widget.selectedBook!.quantity > 0) {
      _items.add(
        BorrowItem(book: widget.selectedBook!, count: 1, returnDate: today),
      );
      order.booksWithOrderDate[widget.selectedBook!.title] = today;
    }

    for (final item in _items) {
      order.booksWithOrderDate.putIfAbsent(item.book.title, () => item.returnDate);
    }
    order.returnDate = _items.isNotEmpty ? _items.first.returnDate : today;
    order.isPaid = false;
  }

  @override
  void dispose() {
    _cityController.dispose();
    _streetController.dispose();
    super.dispose();
  }

  String _displayDate(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '${date.year}/$m/$d';
  }

  void _showSnack(String message, Color bgColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: bgColor,
      ),
    );
  }

  void showShamCashDialog(
    BuildContext context, {
    required String accountNumber,
    required double totalPrice,
    required void Function(String name, String receipt) onConfirm,
  }) {
    final nameController = TextEditingController(text: _shamCashName ?? '');
    final receiptController = TextEditingController(text: _shamCashReceipt ?? '');
    final priceText = '${totalPrice.toInt()} ل.س';

    showDialog(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'الدفع عبر شام كاش',
            style: TextStyle(
              color: AppColors.navy,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('حساب رفوف: $accountNumber'),
              const SizedBox(height: 8),
              Text('المبلغ المطلوب: $priceText'),
              const SizedBox(height: 12),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'الاسم',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: receiptController,
                decoration: const InputDecoration(
                  labelText: 'رقم الوصل',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'إلغاء',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                final name = nameController.text.trim();
                final receipt = receiptController.text.trim();
                if (name.isEmpty || receipt.isEmpty) {
                  _showSnack('يرجى إدخال الاسم ورقم الوصل', AppColors.danger);
                  return;
                }
                Navigator.pop(dialogContext);
                onConfirm(name, receipt);
              },
              child: const Text(
                'تأكيد',
                style: TextStyle(
                  color: AppColors.navy,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    ).whenComplete(() {
      Future.delayed(const Duration(milliseconds: 200), () {
        nameController.dispose();
        receiptController.dispose();
      });
    });
  }

  Future<void> _pickReturnDate(BorrowItem borrowBook) async {
    final firstDate = _startday;
    final safeDate = borrowBook.returnDate.isBefore(firstDate)
        ? firstDate
        : borrowBook.returnDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: safeDate,
      firstDate: firstDate,
      lastDate: firstDate.add(const Duration(days: 14)),
    );
    if (picked != null) {
      setState(() {
        borrowBook.returnDate = picked;
        order.returnDate = picked;
        order.booksWithOrderDate[borrowBook.book.title] = picked;
      });
    }
  }

  int get _totalBooksCount => _items.fold(0, (sum, item) => sum + item.count);

  double get _totalPrice =>
      _items.fold(0.0, (sum, item) => sum + (item.book.price * item.count));

  void _borrowRequest() {
    final city = _cityController.text.trim();
    final street = _streetController.text.trim();
    final now = DateTime.now();

    if (city.isEmpty || street.isEmpty) {
      _showSnack('يرجى ادخال المدينة والشارع', AppColors.danger);
      return;
    }

    for (final item in _items) {
      if (item.book.quantity < item.count) {
        _showSnack(
          'الكمية المتاحة من ${item.book.title} لا تكفي',
          AppColors.danger,
        );
        return;
      }
    }

    if (_paymentMethod == 'transfer' &&
        (order.isPaid != true ||
            (_shamCashName ?? '').isEmpty ||
            (_shamCashReceipt ?? '').isEmpty)) {
      _showSnack('يرجى تأكيد بيانات الدفع عبر شام كاش أولاً', AppColors.danger);
      return;
    }

    for (final item in _items) {
      item.book.quantity -= item.count;
      order.booksWithOrderDate[item.book.title] = item.returnDate;
    }

    final paymentLabel = _paymentMethod == 'transfer'
        ? 'تحويل بنكي - شام كاش ($_shamCashName / $_shamCashReceipt)'
        : 'الدفع عند الاستلام';

    order.orderId = '10${allOrders.length + 1}#';
    order.orderDate = now;
    order.returnDate = _items.isNotEmpty
        ? _items.first.returnDate
        : _startday;
    order.isPaid = _paymentMethod == 'transfer';
    order.totalOrderPrice = _totalPrice;
    order.orderCity = city;
    order.orderStreet = street;
    order.status = 'قيد التحضير';
    order.orderDetails =
        'الكتب: ${_items.map((e) => '${e.book.title} (${e.count})').join('، ')} - الدفع: $paymentLabel';

        addOrder(order);
        order=_createNewOrder();
    
    borrowingCart.clear();
    _showSnack('تم إرسال طلب الاستعارة بنجاح', AppColors.navy);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.navy),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'طلب الاستعارة',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.navy,
            fontSize: 20,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'الكتب المختارة',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 10),
              if (_items.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Text(
                    'لا توجد كتب مختارة حالياً',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                )
              else
                ...List.generate(_items.length, (i) {
                  final item = _items[i];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            BookCoverThumbnail(
                              book: item.book,
                              width: 64,
                              height: 92,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.book.title,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.navy,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.book.author,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'الكمية: ${item.count} نسخة',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.navy,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                final removedBook = _items[i].book;
                                order.booksWithOrderDate.remove(removedBook.title);
                                borrowingCart.removeWhere(
                                  (c) => identical(c.book, removedBook),
                                );
                                setState(() => _items.removeAt(i));
                              },
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                color: AppColors.danger,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => _pickReturnDate(item),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceSoft,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 16,
                                  color: AppColors.textMuted,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'تاريخ الإرجاع: ${_displayDate(item.returnDate)}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.navy,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const Spacer(),
                                const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: AppColors.textMuted,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'معلومات الموقع',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _cityController,
                      decoration: _inputDecoration(
                        'المدينة',
                        Icons.location_city_rounded,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _streetController,
                      decoration: _inputDecoration(
                        'الحي والشارع',
                        Icons.place_outlined,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'معلومات الدفع',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _PaymentOptionTile(
                      title: 'الدفع عند الاستلام',
                      icon: Icons.payments_outlined,
                      selected: _paymentMethod == 'cash',
                      onTap: () => setState(() {
                        _paymentMethod = 'cash';
                        order.isPaid = false;
                      }),
                    ),
                    const SizedBox(height: 10),
                    _PaymentOptionTile(
                      title: 'تحويل بنكي',
                      icon: Icons.account_balance_outlined,
                      selected: _paymentMethod == 'transfer',
                      onTap: () {
                        setState(() => _paymentMethod = 'transfer');
                        showShamCashDialog(
                          context,
                          accountNumber: shamCashRofouf,
                          totalPrice: _totalPrice,
                          onConfirm: (name, receipt) {
                            setState(() {
                              _shamCashName = name;
                              _shamCashReceipt = receipt;
                              order.isPaid = true;
                            });
                          },
                        );
                      },
                    ),
                    if (_paymentMethod == 'transfer') ...[
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: () {
                          showShamCashDialog(
                            context,
                            accountNumber: shamCashRofouf,
                            totalPrice: _totalPrice,
                            onConfirm: (name, receipt) {
                              setState(() {
                                _shamCashName = name;
                                _shamCashReceipt = receipt;
                                order.isPaid = true;
                              });
                            },
                          );
                        },
                        icon: const Icon(Icons.receipt_long_outlined),
                        label: Text(
                          _shamCashReceipt == null
                              ? 'إدخال بيانات الدفع (شام كاش)'
                              : 'تعديل معلومات الدفع', 
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.border.withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.borderStrong),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ملخص الطلب',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'عدد الكتب',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Text(
                          '$_totalBooksCount',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.navy,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ..._items.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${item.book.title} ×${item.count}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              '${(item.book.price * item.count).toInt()} ل.س',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.navy,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(color: AppColors.borderStrong, height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'الإجمالي',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.navy,
                          ),
                        ),
                        Text(
                          '${_totalPrice.toInt()} ل.س',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.navy,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _items.isEmpty ? null : _borrowRequest,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.navy,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'إرسال الطلب',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
      prefixIcon: Icon(icon, color: AppColors.textMuted, size: 20),
      filled: true,
      fillColor: AppColors.surfaceSoft,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.navy),
      ),
    );
  }
}

class _PaymentOptionTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _PaymentOptionTile({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surfaceSoft,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.navy : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              size: 20,
              color: selected ? AppColors.navy : AppColors.textMuted,
            ),
            const SizedBox(width: 10),
            Icon(icon, size: 20, color: AppColors.rust),
            const SizedBox(width: 10),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.navy,
              ),
            ),
          ],
        ),
      ),
    );
  }
}