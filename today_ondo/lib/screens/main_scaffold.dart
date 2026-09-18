import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'calendar_screen.dart';
import 'home_screen.dart';

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _tabIndex = 0;
  int _calendarTick = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: IndexedStack(
        index: _tabIndex,
        children: [const HomeScreen(), CalendarScreen(refreshTick: _calendarTick)],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        onTap: (i) => setState(() {
          if (i == 1) _calendarTick++;
          _tabIndex = i;
        }),
        backgroundColor: AppTheme.background,
        selectedItemColor: AppTheme.textPrimary,
        unselectedItemColor: AppTheme.textSecondary,
        elevation: 0,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.today_outlined),
            label: '오늘',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_outlined),
            label: '캘린더',
          ),
        ],
      ),
    );
  }
}
