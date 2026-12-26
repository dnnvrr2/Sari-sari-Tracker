import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../features/items/items_screen.dart';
import '../../features/report/report_screen.dart';
import '../../features/sell/sell_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/sync/allow_device_dialog.dart';
import '../../features/sync/local_sync_section.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_providers.dart';
import '../theme/app_theme.dart';

class _NavDestination {
  const _NavDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// Adaptive top-level shell:
/// - Phone (`maxWidth < 720`): wrapping-safe bottom navigation bar.
/// - Tablet & Desktop (`maxWidth >= 720`): persistent side navigation column.
class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  static const double wideBreakpoint = 720.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final selectedIndex = ref.watch(selectedNavIndexProvider);
    final storeProfile = ref.watch(storeProfileProvider).valueOrNull;

    final destinations = <_NavDestination>[
      _NavDestination(
        label: l10n.navSell,
        icon: PhosphorIconsRegular.storefront,
        selectedIcon: PhosphorIconsFill.storefront,
      ),
      _NavDestination(
        label: l10n.navItems,
        icon: PhosphorIconsRegular.package,
        selectedIcon: PhosphorIconsFill.package,
      ),
      _NavDestination(
        label: l10n.navReport,
        icon: PhosphorIconsRegular.chartBar,
        selectedIcon: PhosphorIconsFill.chartBar,
      ),
      _NavDestination(
        label: l10n.navSettings,
        icon: PhosphorIconsRegular.gearSix,
        selectedIcon: PhosphorIconsFill.gearSix,
      ),
    ];

    final pages = <Widget>[
      const SellScreen(),
      const ItemsScreen(),
      const ReportScreen(),
      const SettingsScreen(syncSection: LocalSyncSection()),
    ];

    void selectTab(int index) {
      ref.read(selectedNavIndexProvider.notifier).state = index;
    }

    return AllowDeviceListener(
      child: LayoutBuilder(
        builder: (context, constraints) {
        final isWide = constraints.maxWidth >= wideBreakpoint;
        final isExtended = constraints.maxWidth >= 1024;
        final activeBody = IndexedStack(
          index: selectedIndex,
          children: pages,
        );

        if (isWide) {
          return Scaffold(
            body: SafeArea(
              child: Row(
                children: [
                  _SideNavigation(
                    storeName: (storeProfile?.storeName.isNotEmpty ?? false)
                        ? storeProfile!.storeName
                        : l10n.appTitle,
                    destinations: destinations,
                    selectedIndex: selectedIndex,
                    extended: isExtended,
                    onSelect: selectTab,
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(child: activeBody),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: activeBody,
          ),
          bottomNavigationBar: _AdaptiveBottomNavBar(
            destinations: destinations,
            selectedIndex: selectedIndex,
            onSelect: selectTab,
          ),
        );
      },
      ),
    );
  }
}

class _SideNavigation extends StatelessWidget {
  const _SideNavigation({
    required this.storeName,
    required this.destinations,
    required this.selectedIndex,
    required this.extended,
    required this.onSelect,
  });

  final String storeName;
  final List<_NavDestination> destinations;
  final int selectedIndex;
  final bool extended;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final width = extended ? 228.0 : 108.0;

    return Container(
      width: width,
      color: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
            child: Row(
              mainAxisAlignment: extended
                  ? MainAxisAlignment.start
                  : MainAxisAlignment.center,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    PhosphorIconsRegular.storefront,
                    color: AppColors.background,
                    size: 20,
                  ),
                ),
                if (extended) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      storeName,
                      style: textTheme.titleSmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(8),
              itemCount: destinations.length,
              separatorBuilder: (context, index) => const SizedBox(height: 4),
              itemBuilder: (context, index) {
                final dest = destinations[index];
                final selected = index == selectedIndex;
                return Material(
                  color:
                      selected ? AppColors.primaryTint : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                  child: InkWell(
                    key: ValueKey('nav_side_$index'),
                    onTap: () => onSelect(index),
                    borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 52),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      child: extended
                          ? Row(
                              children: [
                                Icon(
                                  selected ? dest.selectedIcon : dest.icon,
                                  size: 24,
                                  color: selected
                                      ? AppColors.primary
                                      : AppColors.textSecondary,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    dest.label,
                                    softWrap: true,
                                    style: textTheme.labelLarge?.copyWith(
                                      color: selected
                                          ? AppColors.primaryDark
                                          : AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  selected ? dest.selectedIcon : dest.icon,
                                  size: 24,
                                  color: selected
                                      ? AppColors.primary
                                      : AppColors.textSecondary,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  dest.label,
                                  textAlign: TextAlign.center,
                                  softWrap: true,
                                  style: textTheme.labelSmall?.copyWith(
                                    fontWeight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: selected
                                        ? AppColors.primaryDark
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Wrapping-safe bottom navigation bar designed to never clip or overflow even
/// at 160% text scale on 360px-wide phones in both English and Bisaya.
class _AdaptiveBottomNavBar extends StatelessWidget {
  const _AdaptiveBottomNavBar({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelect,
  });

  final List<_NavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(destinations.length, (index) {
              final dest = destinations[index];
              final selected = index == selectedIndex;
              return Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    key: ValueKey('nav_bottom_$index'),
                    onTap: () => onSelect(index),
                    borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 54),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primaryTint
                            : Colors.transparent,
                        borderRadius:
                            BorderRadius.circular(AppTheme.borderRadius),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            selected ? dest.selectedIcon : dest.icon,
                            size: 24,
                            color: selected
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            dest.label,
                            textAlign: TextAlign.center,
                            softWrap: true,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelSmall?.copyWith(
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: selected
                                  ? AppColors.primaryDark
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
