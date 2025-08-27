// lib/pages/add_weight_log_page.dart

import 'package:flutter/material.dart';
import '../models.dart';

class AddWeightLogPage extends StatefulWidget {
  const AddWeightLogPage({super.key});

  @override
  State<AddWeightLogPage> createState() => _AddWeightLogPageState();
}

class _AddWeightLogPageState extends State<AddWeightLogPage> {
  final _formKey = GlobalKey<FormState>();
  final _weightController = TextEditingController();
  DateTime _selectedDate = DateTime.now();

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _saveForm() {
    if (_formKey.currentState!.validate()) {
      final newLog = WeightLog(
        date: _selectedDate,
        weight: double.parse(_weightController.text),
      );
      Navigator.pop(context, newLog);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('บันทึกน้ำหนัก')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: <Widget>[
            Row(
              children: [
                Expanded(
                  child: Text(
                    'วันที่ชั่ง: ${_selectedDate.toLocal().toString().split(' ')[0]}',
                  ),
                ),
                ElevatedButton(
                  onPressed: () => _selectDate(context),
                  child: const Text('เลือกวันที่'),
                ),
              ],
            ),
            TextFormField(
              controller: _weightController,
              decoration: const InputDecoration(labelText: 'น้ำหนัก (kg)'),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'กรุณาใส่น้ำหนัก';
                }
                if (double.tryParse(value) == null) {
                  return 'กรุณาใส่ตัวเลขที่ถูกต้อง';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton(onPressed: _saveForm, child: const Text('บันทึก')),
          ],
        ),
      ),
    );
  }
}
