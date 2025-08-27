// lib/pages/add_health_event_page.dart

import 'package:flutter/material.dart';
import '../models.dart';

class AddHealthEventPage extends StatefulWidget {
  const AddHealthEventPage({super.key});

  @override
  State<AddHealthEventPage> createState() => _AddHealthEventPageState();
}

class _AddHealthEventPageState extends State<AddHealthEventPage> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _costController = TextEditingController();
  String _selectedEventType = 'Treatment';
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
      final newEvent = HealthEvent(
        date: _selectedDate,
        eventType: _selectedEventType,
        description: _descriptionController.text,
        cost: double.tryParse(_costController.text) ?? 0.0,
      );
      Navigator.pop(context, newEvent);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('บันทึกข้อมูลสุขภาพ')),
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
              value: _selectedEventType,
              decoration: const InputDecoration(labelText: 'ประเภท'),
              items: <String>['Treatment', 'Vaccination', 'Deworming', 'Other']
                  .map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  })
                  .toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _selectedEventType = newValue!;
                });
              },
            ),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'รายละเอียด (เช่น ชื่อยา)',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'กรุณาใส่รายละเอียด';
                }
                return null;
              },
            ),
            TextFormField(
              controller: _costController,
              decoration: const InputDecoration(labelText: 'ค่าใช้จ่าย'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 24),
            ElevatedButton(onPressed: _saveForm, child: const Text('บันทึก')),
          ],
        ),
      ),
    );
  }
}
