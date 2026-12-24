import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../services/leak_alert_controller.dart';
import '../alerts/alerts_screen.dart';
import '../blueprint/blueprint_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../sensors/sensors_screen.dart';
import '../settings/settings_screen.dart';
import '../valve/valve_screen.dart';

class MainShell extends StatelessWidget {
  const MainShell({
    super.key,
    required this.controller,
  });

  final LeakAlertController controller;

  @override
  Widget build(BuildContext context) {
    final isExpanded = Responsive.isExpanded(context);
    final isMedium = Responsive.isMedium(context);
    final useRail = isExpanded || isMedium;
    final selectedIndex = controller.selectedTabIndex;
    final alertBadge = controller.activeAlertCount;

    final pages = [
      DashboardScreen(controller: controller),
      BlueprintScreen(controller: controller),
      SensorsScreen(controller: controller),
      ValveScreen(controller: controller),
      AlertsScreen(controller: controller),
      SettingsScreen(controller: controller),
    ];

    final content = SafeArea(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: KeyedSubtree(
          key: ValueKey<int>(selectedIndex),
          child: pages[selectedIndex],
        ),
      ),
    );

    if (useRail) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: selectedIndex,
              onDestinationSelected: controller.selectTab,
              extended: isExpanded,
              minExtendedWidth: 215,
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            LeakAlertColors.deepOcean,
                            LeakAlertColors.royalBlue,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.water_drop_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    if (isExpanded) ...[
                      const SizedBox(width: 10),
                      Text(
                        'LeakAlert',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
              destinations: [
                const NavigationRailDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard_rounded),
                  label: Text('Dashboard'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.architecture_outlined),
                  selectedIcon: Icon(Icons.architecture_rounded),
                  label: Text('Blueprint'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.sensors_outlined),
                  selectedIcon: Icon(Icons.sensors_rounded),
                  label: Text('Sensors'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.tune_outlined),
                  selectedIcon: Icon(Icons.tune_rounded),
                  label: Text('Valve'),
                ),
                NavigationRailDestination(
                  icon: Badge(
                    isLabelVisible: alertBadge > 0,
                    label: Text('$alertBadge'),
                    child: const Icon(Icons.notifications_outlined),
                  ),
                  selectedIcon: Badge(
                    isLabelVisible: alertBadge > 0,
                    label: Text('$alertBadge'),
                    child: const Icon(Icons.notifications_rounded),
                  ),
                  label: const Text('Alerts'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings_rounded),
                  label: Text('Settings'),
                ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: content),
          ],
        ),
      );
    }

    // Compact mobile keeps 5 clean bottom tabs; Settings sits in the top-right bar
    final bottomIndex = selectedIndex > 4 ? 0 : selectedIndex;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 46,
        title: const Row(
          children: [
            Icon(
              Icons.water_drop_rounded,
              color: LeakAlertColors.royalBlue,
              size: 20,
            ),
            SizedBox(width: 6),
            Text(
              'LeakAlert',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => controller.selectTab(5),
            icon: Icon(
              selectedIndex == 5
                  ? Icons.settings_rounded
                  : Icons.settings_outlined,
              color: selectedIndex == 5 ? LeakAlertColors.royalBlue : null,
            ),
          ),
        ],
      ),
      body: content,
      bottomNavigationBar: NavigationBar(
        selectedIndex: bottomIndex,
        onDestinationSelected: controller.selectTab,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Home',
          ),
          const NavigationDestination(
            icon: Icon(Icons.architecture_outlined),
            selectedIcon: Icon(Icons.architecture_rounded),
            label: 'Blueprint',
          ),
          const NavigationDestination(
            icon: Icon(Icons.sensors_outlined),
            selectedIcon: Icon(Icons.sensors_rounded),
            label: 'Sensors',
          ),
          const NavigationDestination(
            icon: Icon(Icons.tune_outlined),
            selectedIcon: Icon(Icons.tune_rounded),
            label: 'Valve',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: alertBadge > 0,
              label: Text('$alertBadge'),
              child: const Icon(Icons.notifications_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: alertBadge > 0,
              label: Text('$alertBadge'),
              child: const Icon(Icons.notifications_rounded),
            ),
            label: 'Alerts',
          ),
        ],
      ),
    );
  }
}
