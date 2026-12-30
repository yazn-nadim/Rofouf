import 'package:final_project/core/app_colors.dart';
import 'package:flutter/material.dart';

class Book {
  final String id;
  final String title;
  final String author;
  final String category;
  final double price;
  int quantity;
  final String description;
  final Color coverColor;
  bool isFavorite;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.price,
    required this.quantity,
    required this.description,
    this.coverColor = AppColors.navy,
    this.isFavorite = false,
  });

  bool get isAvailable => quantity > 0;
  String get status => isAvailable ? 'متاح' : 'غير متاح';

  void decreaseQuantity(int amount) {
    if (amount <= 0) return;
    quantity -= amount;
    if (quantity < 0) quantity = 0;
  }
}

final List<Book> books = [
  Book(
    id: '1',
    title: 'ظلال الورق',
    author: 'سلمى الحربي',
    category: 'روايات',
    price: 25,
    quantity: 4,
    description:
        'رواية هادئة تتبع قصة فتاة ورثت مكتبة قديمة في حي عتيق، وتكتشف بين صفحاتها رسائل منسية تكشف أسرار عائلتها.',
    coverColor: AppColors.navy,
  ),
  Book(
    id: '2',
    title: 'ديوان دمشقي',
    author: 'نزار قباني',
    category: 'شعر',
    price: 25,
    quantity: 4,
    description: 'مجموعة مختارة من القصائد الشعرية التي تمزج الحنين و الذاكرة بروح المكان',
    coverColor: AppColors.coverBrown,
  ),
  Book(
    id: '3',
    title: 'مدينة الحروف',
    author: 'أحمد المنصور',
    category: 'روايات',
    price: 30,
    quantity: 1,
    description: 'عمل سردي يستكشف تحولات مدينة قديمة عبر حكايات سكانها ودفاترهم اليومية.',
    coverColor: AppColors.coverTerracotta,
  ),
  Book(
    id: '4',
    title: 'رحلة إلى الشمال',
    author: 'ليلى الخطيب',
    category: 'روايات',
    price: 28,
    quantity: 4,
    description: 'رحلة إنسانية بين المدن والطرقات تبحث فيها الشخصية عن ذاتها وما تركته خلفها.',
    coverColor: AppColors.coverSteelBlue,
  ),
  Book(
    id: '5',
    title: 'أساسيات البرمجة',
    author: 'خالد العمر',
    category: 'علوم',
    price: 40,
    quantity: 5,
    description:
        'مدخل عملي ومنظم لفهم المفاهيم الأساسية للبرمجة وهيكلة الخوارزميات.',
    coverColor: AppColors.coverSlateBlue,
  ),
  Book(
    id: '6',
    title: 'تاريخ الأندلس',
    author: 'يوسف النجار',
    category: 'تاريخ',
    price: 35,
    quantity: 0,
    description: 'قراءة تاريخية في الحضارة والعمارة والآداب في الأندلس عبر عصورها المختلفة.',
    coverColor: AppColors.coverForestGreen,
  ),
];

List<Book> getFavoriteBooks() => books.where((b) => b.isFavorite).toList();

