// lib/pages/manager_dashboard_page.dart

import 'package:flutter/material.dart';
import '../models.dart';
import '../data_source.dart'; // Import ฐานข้อมูลจำลอง
import 'add_animal_page.dart';
import 'animal_detail_page.dart';
import 'task_image_viewer_page.dart'; // Import หน้าดูรูป

class ManagerDashboardPage extends StatefulWidget {
  ManagerDashboardPage({super.key});

  @override
  State<ManagerDashboardPage> createState() => _ManagerDashboardPageState();
}

class _ManagerDashboardPageState extends State<ManagerDashboardPage> {
  // ดึงข้อมูลจากฐานข้อมูลจำลอง
  final List<Animal> animalList = FarmDataRepository().animalList;
  final List<FarmTask> taskList = FarmDataRepository().taskList;

  bool _showForSaleOnly = false;

  Widget _buildSummaryCard(String title, String value, IconData icon) {
    return Card(
      elevation: 2.0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 32, color: Colors.green),
            const SizedBox(height: 8),
            Text(title, style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  // --- อัปเดต Widget แสดงรายการงาน ---
  Widget _buildTodayTasks() {
    final today = DateTime.now();
    final todaysTasks = taskList
        .where(
          (task) =>
              task.dueDate.year == today.year &&
              task.dueDate.month == today.month &&
              task.dueDate.day == today.day,
        )
        .toList();

    if (todaysTasks.isEmpty) return const SizedBox.shrink();

    return Card(
      elevation: 4,
      margin: const EdgeInsets.all(8.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'สถานะงานวันนี้',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: todaysTasks.length,
              itemBuilder: (context, index) {
                final task = todaysTasks[index];
                return ListTile(
                  title: Text(task.title),
                  subtitle: Text('สถานะ: ${task.status.name}'),
                  leading: task.completionImageUrl != null
                      ? GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => TaskImageViewerPage(
                                imageUrl: task.completionImageUrl!,
                              ),
                            ),
                          ),
                          child: Image.network(
                            task.completionImageUrl!,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                          ),
                        )
                      : null,
                  trailing: task.status == TaskStatus.submitted
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.check_circle,
                                color: Colors.green,
                              ),
                              onPressed: () => setState(
                                () => task.status = TaskStatus.approved,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.cancel, color: Colors.red),
                              onPressed: () => setState(
                                () => task.status = TaskStatus.rejected,
                              ),
                            ),
                          ],
                        )
                      : null,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _navigateAndUpsertAnimal({Animal? animal}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddAnimalPage(animalToEdit: animal),
      ),
    );

    if (result != null && result is Animal) {
      setState(() {
        if (animal != null) {
          final index = animalList.indexWhere((a) => a.id == animal.id);
          if (index != -1) {
            animalList[index] = result;
          }
        } else {
          animalList.add(result);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalAnimals = animalList.length;
    final totalCost = animalList.fold<double>(
      0,
      (sum, item) => sum + item.accumulatedCost,
    );
    final averageCost = totalAnimals > 0 ? totalCost / totalAnimals : 0.0;

    List<Animal> displayedAnimals;
    if (_showForSaleOnly) {
      displayedAnimals = animalList
          .where((animal) => animal.species == 'โค' && animal.ageInDays > 800)
          .toList();
    } else {
      displayedAnimals = List.from(animalList);
    }
    displayedAnimals.sort(
      (a, b) => b.profitabilityScore.compareTo(a.profitabilityScore),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('แดชบอร์ดผู้จัดการ')),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 2,
              children: [
                _buildSummaryCard(
                  'จำนวนสัตว์ทั้งหมด',
                  '$totalAnimals ตัว',
                  Icons.pets,
                ),
                _buildSummaryCard(
                  'ต้นทุนเฉลี่ย',
                  '฿${averageCost.toStringAsFixed(2)}',
                  Icons.attach_money,
                ),
              ],
            ),
          ),

          _buildTodayTasks(),

          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 8.0, 8.0, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _showForSaleOnly
                      ? 'รายงานสรุปสำหรับขาย'
                      : 'รายละเอียดฝูงสัตว์',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                    const Text('พร้อมขาย'),
                    Switch(
                      value: _showForSaleOnly,
                      onChanged: (value) {
                        setState(() {
                          _showForSaleOnly = value;
                        });
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: displayedAnimals.length,
            itemBuilder: (context, index) {
              final animal = displayedAnimals[index];
              return Card(
                margin: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 4.0,
                ),
                child: ListTile(
                  leading: CircleAvatar(child: Text('${index + 1}')),
                  title: Text('${animal.name} (ID: ${animal.id})'),
                  subtitle: Text(
                    'ADG: ${animal.averageDailyGain.toStringAsFixed(2)} kg/วัน | พ่อ: ${animal.sireId ?? 'N/A'}',
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '฿${animal.accumulatedCost.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      Text(
                        'Score: ${animal.profitabilityScore.toStringAsFixed(2)}',
                        style: TextStyle(fontSize: 12, color: Colors.blueGrey),
                      ),
                    ],
                  ),
                  onTap: () async {
                    final updatedAnimal = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AnimalDetailPage(animal: animal),
                      ),
                    );
                    if (updatedAnimal != null && updatedAnimal is Animal) {
                      setState(() {
                        final index = animalList.indexWhere(
                          (a) => a.id == updatedAnimal.id,
                        );
                        if (index != -1) {
                          animalList[index] = updatedAnimal;
                        }
                      });
                    }
                  },
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateAndUpsertAnimal(),
        tooltip: 'เพิ่มข้อมูลสัตว์',
        child: const Icon(Icons.add),
      ),
    );
  }
}
