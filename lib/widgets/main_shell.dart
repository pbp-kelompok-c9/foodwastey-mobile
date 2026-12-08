import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../modules/auth/screens/profile_screen.dart';
import '../modules/event_management/screens/event_management_screen.dart';
import '../modules/food_waste_reporting/screens/report_list_screen.dart';
import '../screens/home_screen.dart';

/// Satu tab di bottom navigation bar.
class NavTab {
  const NavTab({
    required this.label,
    required this.icon,
    required this.builder,
  });

  final String label;
  final IconData icon;
  final WidgetBuilder builder;
}

/// Kerangka utama aplikasi: halaman tiap modul + bottom navigation bar.
///
/// Untuk menambah atau mengganti halaman tab, ubah daftar [tabs] di bawah.
/// Halaman tab dibuat saat pertama kali dibuka lalu disimpan (state tidak hilang
/// ketika berpindah tab).
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  static final tabs = <NavTab>[
    NavTab(
      label: 'Beranda',
      icon: Icons.home_outlined,
      builder: (_) => const HomeScreen(),
    ),
    NavTab(
      label: 'Acara',
      icon: Icons.map_outlined,
      builder: (_) => const EventManagementScreen(),
    ),
    NavTab(
      label: 'Laporan',
      icon: Icons.assignment_outlined,
      builder: (_) => const ReportListScreen(),
    ),
    // Ganti dengan halaman modul Discovery & Dashboard setelah branch-nya di-merge.
    NavTab(
      label: 'Dashboard',
      icon: Icons.bar_chart,
      builder: (_) => const _DashboardPlaceholder(),
    ),
    NavTab(
      label: 'Profil',
      icon: Icons.account_circle_outlined,
      builder: (_) => const ProfileScreen(),
    ),
  ];

  /// Pindah ke tab [index] dari halaman mana pun di dalam shell (mis. dari drawer).
  static void goTo(BuildContext context, int index) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    context.findAncestorStateOfType<_MainShellState>()?._select(index);
  }

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  final _visited = <int>{0};

  void _select(int index) => setState(() {
    _index = index;
    _visited.add(index);
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Tombol kembali Android di tab lain kembali ke Beranda dulu.
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _select(0);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: [
            for (var i = 0; i < MainShell.tabs.length; i++)
              _visited.contains(i)
                  ? MainShell.tabs[i].builder(context)
                  : const SizedBox.shrink(),
          ],
        ),
        bottomNavigationBar: AppBottomNavBar(
          tabs: MainShell.tabs,
          currentIndex: _index,
          onSelected: _select,
        ),
      ),
    );
  }
}

/// Bottom navigation bar hijau sesuai desain Figma: tab aktif diberi kotak terang
/// yang membungkus ikon dan labelnya.
class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.tabs,
    required this.currentIndex,
    required this.onSelected,
  });

  final List<NavTab> tabs;
  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.accentDark,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,
          child: Row(
            children: [
              for (var i = 0; i < tabs.length; i++)
                Expanded(
                  child: _NavItem(
                    tab: tabs[i],
                    selected: i == currentIndex,
                    onTap: () => onSelected(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final NavTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const color = AppColors.inkDarker;
    return Semantics(
      selected: selected,
      button: true,
      label: tab.label,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Material(
          color: selected ? AppColors.accentLightActive : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onTap,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(tab.icon, size: 30, color: color),
                const SizedBox(height: 2),
                Text(
                  tab.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardPlaceholder extends StatelessWidget {
  const _DashboardPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: const Center(child: Text('Modul Discovery & Dashboard')),
    );
  }
}
