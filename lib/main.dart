// lib/main.dart

import 'package:flutter/material.dart';
import 'pages/role_selection_page.dart'; // Import หน้าเลือกบทบาท

void main() {
  runApp(const FarmApp());
}

class FarmApp extends StatelessWidget {
  const FarmApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Farm Management',
      theme: ThemeData(
        primarySwatch: Colors.green,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      debugShowCheckedModeBanner: false,
      home: RoleSelectionPage(), // เริ่มต้นที่หน้าเลือกบทบาท
    );
  }
}
