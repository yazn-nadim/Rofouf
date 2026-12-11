import 'package:final_project/welcome.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const RufoofApp());
}

class RufoofApp extends StatelessWidget {
  const RufoofApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'رفوف',
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const Welcome(),
    );
  }
}
