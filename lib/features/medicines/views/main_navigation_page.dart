
import 'package:flutter/material.dart';

import 'dashboard_page.dart';
import 'medicines_page.dart';
import 'history_page.dart';

class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int selectedIndex = 0;

  static const Color purple = Color(0xFF7561D8);
  static const Color dark = Color(0xFF29243D);

  final List<Widget> pages = const [
    DashboardPage(),
    MedicinesPage(),
    HistoryPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FC),

      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,

        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },

        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFECE8FC),
        elevation: 0,
        height: 70,

        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,

        destinations: const [
          NavigationDestination(
            icon: Icon(
              Icons.home_outlined,
              color: Colors.grey,
            ),
            selectedIcon: Icon(
              Icons.home_rounded,
              color: purple,
            ),
            label: 'Home',
          ),

          NavigationDestination(
            icon: Icon(
              Icons.medication_outlined,
              color: Colors.grey,
            ),
            selectedIcon: Icon(
              Icons.medication_rounded,
              color: purple,
            ),
            label: 'Medicines',
          ),

          NavigationDestination(
            icon: Icon(
              Icons.history_rounded,
              color: Colors.grey,
            ),
            selectedIcon: Icon(
              Icons.history_rounded,
              color: purple,
            ),
            label: 'History',
          ),
        ],

      ),
    );
  }
}
