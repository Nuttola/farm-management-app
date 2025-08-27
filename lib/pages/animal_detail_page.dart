// lib/pages/animal_detail_page.dart

import 'package:flutter/material.dart';
import '../models.dart';
import 'add_animal_page.dart';
import 'add_weight_log_page.dart';
import 'add_health_event_page.dart';
import 'add_cost_event_page.dart';

class AnimalDetailPage extends StatefulWidget {
  final Animal animal;

  const AnimalDetailPage({super.key, required this.animal});

  @override
  State<AnimalDetailPage> createState() => _AnimalDetailPageState();
}

class _AnimalDetailPageState extends State<AnimalDetailPage> {
  late Animal _animal;

  @override
  void initState() {
    super.initState();
    _animal = widget.animal;
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ],
      ),
    );
  }

  void _navigateToAddWeightLog() async {
    final newLog = await Navigator.push<WeightLog>(
      context,
      MaterialPageRoute(builder: (context) => const AddWeightLogPage()),
    );

    if (newLog != null) {
      setState(() {
        final updatedWeightHistory = List<WeightLog>.from(_animal.weightHistory)
          ..add(newLog);
        _animal = _animal.copyWith(weightHistory: updatedWeightHistory);
      });
    }
  }

  void _navigateToAddHealthEvent() async {
    final newEvent = await Navigator.push<HealthEvent>(
      context,
      MaterialPageRoute(builder: (context) => const AddHealthEventPage()),
    );

    if (newEvent != null) {
      setState(() {
        final updatedHealthHistory = List<HealthEvent>.from(
          _animal.healthHistory,
        )..add(newEvent);
        _animal = _animal.copyWith(healthHistory: updatedHealthHistory);
      });
    }
  }

  void _navigateToAddCostEvent() async {
    final newEvent = await Navigator.push<CostEvent>(
      context,
      MaterialPageRoute(builder: (context) => const AddCostEventPage()),
    );

    if (newEvent != null) {
      setState(() {
        final updatedCostHistory = List<CostEvent>.from(_animal.costHistory)
          ..add(newEvent);
        _animal = _animal.copyWith(costHistory: updatedCostHistory);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context, _animal);
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_animal.name),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddAnimalPage(animalToEdit: _animal),
                  ),
                );
                if (result != null && result is Animal) {
                  setState(() {
                    _animal = result;
                  });
                }
              },
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _navigateToAddWeightLog,
                  icon: const Icon(Icons.monitor_weight),
                  label: const Text('ชั่งน้ำหนัก'),
                ),
                ElevatedButton.icon(
                  onPressed: _navigateToAddHealthEvent,
                  icon: const Icon(Icons.medical_services),
                  label: const Text('บันทึกสุขภาพ'),
                ),
                ElevatedButton.icon(
                  onPressed: _navigateToAddCostEvent,
                  icon: const Icon(Icons.attach_money),
                  label: const Text('บันทึกต้นทุน'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ข้อมูลทั่วไป',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(),
                    _buildDetailRow('หมายเลขประจำตัว', _animal.id),
                    _buildDetailRow('ชนิด', _animal.species),
                    _buildDetailRow('สายพันธุ์', _animal.breed),
                    _buildDetailRow(
                      'วันเกิด',
                      _animal.birthDate.toLocal().toString().split(' ')[0],
                    ),
                    _buildDetailRow('อายุ', '${_animal.ageInDays} วัน'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ข้อมูลสายเลือด',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(),
                    _buildDetailRow('รหัสพ่อพันธุ์', _animal.sireId ?? 'N/A'),
                    _buildDetailRow('รหัสแม่พันธุ์', _animal.damId ?? 'N/A'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ข้อมูลประสิทธิภาพ',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(),
                    _buildDetailRow(
                      'น้ำหนักแรกเกิด',
                      '${_animal.birthWeight.toStringAsFixed(2)} kg',
                    ),
                    _buildDetailRow(
                      'น้ำหนักล่าสุด',
                      '${_animal.currentWeight.toStringAsFixed(2)} kg',
                    ),
                    _buildDetailRow(
                      'ADG',
                      '${_animal.averageDailyGain.toStringAsFixed(3)} kg/วัน',
                    ),
                    _buildDetailRow(
                      'ต้นทุนสะสม',
                      '฿${_animal.accumulatedCost.toStringAsFixed(2)}',
                    ),
                    _buildDetailRow(
                      'คะแนนความคุ้มค่า',
                      _animal.profitabilityScore.toStringAsFixed(2),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_animal.weightHistory.isNotEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ประวัติการชั่งน้ำหนัก',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Divider(),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _animal.weightHistory.length,
                        itemBuilder: (context, index) {
                          final log = _animal.weightHistory[index];
                          return ListTile(
                            title: Text(
                              'วันที่: ${log.date.toLocal().toString().split(' ')[0]}',
                            ),
                            trailing: Text(
                              '${log.weight.toStringAsFixed(2)} kg',
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            if (_animal.healthHistory.isNotEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ประวัติสุขภาพ',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Divider(),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _animal.healthHistory.length,
                        itemBuilder: (context, index) {
                          final event = _animal.healthHistory[index];
                          return ListTile(
                            title: Text(
                              '${event.eventType}: ${event.description}',
                            ),
                            subtitle: Text(
                              'วันที่: ${event.date.toLocal().toString().split(' ')[0]}',
                            ),
                            trailing: Text('฿${event.cost.toStringAsFixed(2)}'),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            if (_animal.costHistory.isNotEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ประวัติค่าใช้จ่ายอื่นๆ',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Divider(),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _animal.costHistory.length,
                        itemBuilder: (context, index) {
                          final event = _animal.costHistory[index];
                          return ListTile(
                            title: Text(
                              '${event.category}: ${event.description}',
                            ),
                            subtitle: Text(
                              'วันที่: ${event.date.toLocal().toString().split(' ')[0]}',
                            ),
                            trailing: Text(
                              '฿${event.amount.toStringAsFixed(2)}',
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
