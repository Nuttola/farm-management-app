// lib/pages/add_animal_page.dart

import 'package:flutter/material.dart';
import '../models.dart';

class AddAnimalPage extends StatefulWidget {
  final Animal? animalToEdit;
  const AddAnimalPage({super.key, this.animalToEdit});

  @override
  State<AddAnimalPage> createState() => _AddAnimalPageState();
}

class _AddAnimalPageState extends State<AddAnimalPage> {
  final _formKey = GlobalKey<FormState>();
  final _idController = TextEditingController();
  final _nameController = TextEditingController();
  final _breedController = TextEditingController();
  final _sireIdController = TextEditingController();
  final _damIdController = TextEditingController();
  final _birthWeightController = TextEditingController();
  final _costController = TextEditingController();

  String _selectedSpecies = 'โค';
  DateTime _selectedBirthDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    if (widget.animalToEdit != null) {
      final animal = widget.animalToEdit!;
      _idController.text = animal.id;
      _nameController.text = animal.name;
      _breedController.text = animal.breed;
      _sireIdController.text = animal.sireId ?? '';
      _damIdController.text = animal.damId ?? '';
      _birthWeightController.text = animal.birthWeight.toString();
      _costController.text = animal.initialCost.toString();
      _selectedSpecies = animal.species;
      _selectedBirthDate = animal.birthDate;
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedBirthDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedBirthDate) {
      setState(() {
        _selectedBirthDate = picked;
      });
    }
  }

  void _saveForm() {
    if (_formKey.currentState!.validate()) {
      final newAnimal = Animal(
        id: _idController.text,
        name: _nameController.text,
        species: _selectedSpecies,
        breed: _breedController.text,
        birthDate: _selectedBirthDate,
        birthWeight: double.tryParse(_birthWeightController.text) ?? 0.0,
        sireId: _sireIdController.text.isNotEmpty
            ? _sireIdController.text
            : null,
        damId: _damIdController.text.isNotEmpty ? _damIdController.text : null,
        initialCost: double.tryParse(_costController.text) ?? 0.0,
        weightHistory: widget.animalToEdit?.weightHistory ?? [],
        healthHistory: widget.animalToEdit?.healthHistory ?? [],
        costHistory: widget.animalToEdit?.costHistory ?? [],
      );
      Navigator.pop(context, newAnimal);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.animalToEdit == null
              ? 'บันทึกข้อมูลสัตว์ใหม่'
              : 'แก้ไขข้อมูลสัตว์',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: <Widget>[
            TextFormField(
              controller: _idController,
              readOnly: widget.animalToEdit != null,
              decoration: const InputDecoration(
                labelText: 'หมายเลขประจำตัว (ID)',
              ),
              validator: (value) {
                if (value == null || value.isEmpty)
                  return 'กรุณาใส่หมายเลขประจำตัว';
                return null;
              },
            ),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'ชื่อสัตว์'),
              validator: (value) {
                if (value == null || value.isEmpty) return 'กรุณาใส่ชื่อสัตว์';
                return null;
              },
            ),
            DropdownButtonFormField<String>(
              value: _selectedSpecies,
              decoration: const InputDecoration(labelText: 'ชนิดสัตว์'),
              items: <String>['โค', 'แพะ', 'แกะ'].map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _selectedSpecies = newValue!;
                });
              },
            ),
            TextFormField(
              controller: _breedController,
              decoration: const InputDecoration(labelText: 'สายพันธุ์'),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'วันเกิด: ${_selectedBirthDate.toLocal().toString().split(' ')[0]}',
                  ),
                ),
                ElevatedButton(
                  onPressed: () => _selectDate(context),
                  child: const Text('เลือกวันที่'),
                ),
              ],
            ),
            TextFormField(
              controller: _birthWeightController,
              decoration: const InputDecoration(
                labelText: 'น้ำหนักแรกเกิด (kg)',
              ),
              keyboardType: TextInputType.number,
            ),
            TextFormField(
              controller: _sireIdController,
              decoration: const InputDecoration(
                labelText: 'รหัสพ่อพันธุ์ (ถ้ามี)',
              ),
            ),
            TextFormField(
              controller: _damIdController,
              decoration: const InputDecoration(
                labelText: 'รหัสแม่พันธุ์ (ถ้ามี)',
              ),
            ),
            TextFormField(
              controller: _costController,
              decoration: const InputDecoration(labelText: 'ต้นทุนเริ่มต้น'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saveForm,
              child: const Text('บันทึกข้อมูล'),
            ),
          ],
        ),
      ),
    );
  }
}
