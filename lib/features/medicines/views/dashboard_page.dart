
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/medicine_controller.dart';
import 'add_medicine_page.dart';
import 'medicine_search_page.dart';
import 'medicines_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  static const purple = Color(0xFF7561D8);
  static const dark = Color(0xFF29243D);
  static const background = Color(0xFFF8F7FC);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MedicineController>();

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Obx(() {
          final medicines = controller.medicines;
          final history = controller.history;

          return RefreshIndicator(
            color: purple,
            onRefresh: () async {
              await controller.loadMedicines();
              await controller.loadHistory();
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECE8FC),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.medication_rounded,
                        color: purple,
                        size: 27,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'DoseMate',
                            style: TextStyle(
                              color: dark,
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Your medication companion',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        Get.to(() => const MedicineSearchPage());
                      },
                      icon: const Icon(
                        Icons.search_rounded,
                        color: dark,
                        size: 27,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // Welcome banner
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF7561D8),
                        Color(0xFF9B87EC),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Stay on track!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Keep your medicines organized\nand your reminders close.',
                        style: TextStyle(
                          color: Colors.white70,
                          height: 1.5,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Get.to(() => const AddMedicinePage());
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: purple,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 17,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                          icon: const Icon(Icons.add, size: 19),
                          label: const Text(
                            'Add Medicine',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                // Statistics
                const Text(
                  'Your Overview',
                  style: TextStyle(
                    color: dark,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child: _statCard(
                        icon: Icons.medication_outlined,
                        title: 'My Medicines',
                        value: '${medicines.length}',
                        color: purple,
                        backgroundColor: const Color(0xFFECE8FC),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _statCard(
                        icon: Icons.check_circle_outline,
                        title: 'Recorded Doses',
                        value: '${history.length}',
                        color: const Color(0xFF35A875),
                        backgroundColor: const Color(0xFFE5F6ED),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 26),

                // Medicines section
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'My Medicines',
                        style: TextStyle(
                          color: dark,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Get.to(() => const MedicinesPage());
                      },
                      child: const Text(
                        'View All',
                        style: TextStyle(
                          color: purple,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                if (medicines.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.medication_outlined,
                          color: purple,
                          size: 40,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'No medicines yet',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: dark,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Add your first medicine to get started.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 14),
                        TextButton.icon(
                          onPressed: () {
                            Get.to(() => const AddMedicinePage());
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Add Medicine'),
                        ),
                      ],
                    ),
                  )
                else
                  ...medicines.take(3).map((medicine) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 11),
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.025),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFECE8FC),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.medication_rounded,
                              color: purple,
                            ),
                          ),
                          const SizedBox(width: 13),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  medicine.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: dark,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  medicine.dose,
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Icon(
                                Icons.access_time_rounded,
                                color: purple,
                                size: 17,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                medicine.time,
                                style: const TextStyle(
                                  color: dark,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),

                const SizedBox(height: 15),

                // Helpful note
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECE8FC),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.notifications_active_outlined,
                        color: purple,
                        size: 25,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Your reminders help you keep track of your medicine schedule.',
                          style: TextStyle(
                            color: dark,
                            height: 1.4,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _statCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    required Color backgroundColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 15),
          Text(
            value,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: dark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
