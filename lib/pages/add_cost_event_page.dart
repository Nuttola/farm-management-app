// lib/pages/add_cost_event_page.dart

import 'package:flutter/material.dart';
import '../models.dart';

class AddCostEventPage extends StatefulWidget {
  const AddCostEventPage({super.key});

  @override
  State<AddCostEventPage> createState() => _AddCostEventPageState();
}

class _AddCostEventPageState extends State<AddCostEventPage> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();
  String _selectedCategory = 'Feed';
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
      final newEvent = CostEvent(
        date: _selectedDate,
        category: _selectedCategory,
        description: _descriptionController.text,
        amount: double.tryParse(_amountController.text) ?? 0.0,
      );
      Navigator.pop(context, newEvent);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('บันทึกต้นทุนอื่นๆ')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: <Widget>[
            Row(
              children: [
                Expanded(
                  child: Text(
                    'วันที่: ${_selectedDate.toLocal().toString().split(' ')[0]}',
                  ),
                ),
                ElevatedButton(
                  onPressed: () => _selectDate(context),
                  child: const Text('เลือกวันที่'),
                ),
              ],
            ),
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: const InputDecoration(labelText: 'หมวดหมู่'),
              items: <String>['Feed', 'Medicine', 'Labor', 'Other'].map((
                String value,
              ) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _selectedCategory = newValue!;
                });
              },
            ),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'รายละเอียด'),
            ),
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(labelText: 'จำนวนเงิน'),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'กรุณาใส่จำนวนเงิน';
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
