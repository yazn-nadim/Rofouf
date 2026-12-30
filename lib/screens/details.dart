import 'package:final_project/core/app_colors.dart';
import 'package:final_project/models/book.dart';
import 'package:final_project/screens/borrow_items.dart';
import 'package:final_project/widgets/book_cover_thumbnail.dart';
import 'package:flutter/material.dart';

class Details extends StatefulWidget {
  final Book book;
  const Details({super.key, required this.book});

  @override
  State<Details> createState() => _DetailsState();
}

class _DetailsState extends State<Details> {
  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final canBorrow = book.isAvailable;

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
          'تفاصيل الكتاب',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.navy,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              book.isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: book.isFavorite ? AppColors.rust : AppColors.navy,
            ),
            onPressed: () => setState(() => book.isFavorite = !book.isFavorite),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 36,
                          horizontal: 20,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Center(
                          child: BookCoverThumbnail(
                            book: book,
                            width: 140,
                            height: 200,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        book.category,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        book.title,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        book.author,
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: _information(
                              'السعر',
                              '${book.price.toInt()} ل.س',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _information(
                              'الكمية المتاحة',
                              '${book.quantity} نسخ',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _information(
                              'الحالة',
                              book.status,
                              textColor: canBorrow
                                  ? AppColors.success
                                  : AppColors.danger,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'نبذة عن الكتاب',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: AppColors.navy,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              book.description,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                height: 1.6,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: canBorrow
                      ? () {
                          addBookToBorrowCart(book);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'تمت إضافة الكتاب إلى سلة الاستعارة',
                              ),
                              backgroundColor: AppColors.navy,
                            ),
                          );
                        }
                      : null,
                  icon: const Icon(Icons.add_shopping_cart_rounded, size: 22),
                  label: Text(
                    canBorrow ? 'أضف إلى السلة' : 'غير متوفر حاليا',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.navy,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _information(String title, String value, {Color? textColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: textColor ?? AppColors.navy,
            ),
          ),
        ],
      ),
    );
  }
}
