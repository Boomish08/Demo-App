import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/notifyloop_logo.dart';
import '../../state/app_state.dart';

/// Primary shell for Notifyloop, a booking, payment, and reminder manager
/// for event professionals.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.appState});

  final AppState appState;

  static const List<_TabConfig> _tabs = [
    _TabConfig(
      label: 'Overview',
      icon: Icons.grid_view_rounded,
      title: 'Overview',
      emptyTitle: 'Ready for your first event',
      emptySubtitle:
          'Your booking, payment, and reminder summaries will appear here once you add your first booking.',
      emptyIcon: Icons.event_available_rounded,
    ),
    _TabConfig(
      label: 'Bookings',
      icon: Icons.calendar_month_rounded,
      title: 'Bookings',
      emptyTitle: 'No bookings yet',
      emptySubtitle:
          'Your client event bookings and schedules are empty. Start fresh with your real events.',
      emptyIcon: Icons.event_note_rounded,
    ),
    _TabConfig(
      label: 'Payments',
      icon: Icons.account_balance_wallet_rounded,
      title: 'Payments',
      emptyTitle: 'No payments recorded',
      emptySubtitle:
          'Track deposits, milestone installments, and final balances here as bookings are added.',
      emptyIcon: Icons.payments_rounded,
    ),
    _TabConfig(
      label: 'Reminders',
      icon: Icons.notifications_active_rounded,
      title: 'Reminders',
      emptyTitle: 'No reminders scheduled',
      emptySubtitle:
          'Upcoming payment follow-ups and event prep reminders will show up here.',
      emptyIcon: Icons.notifications_none_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final selectedIndex = appState.selectedTabIndex;
        final currentTab = _tabs[selectedIndex];

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: _BrandHeader(sectionTitle: currentTab.title),
                  ),
                ),
                if (selectedIndex == 0)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                      child: _EmptyMetricsRow(
                        activeBookingsCount: appState.activeBookingsCount,
                        pendingDuesCount: appState.pendingDuesCount,
                      ),
                    ),
                  ),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    child: _EmptyStateCard(tab: currentTab),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border, width: 1)),
            ),
            child: NavigationBar(
              selectedIndex: selectedIndex,
              onDestinationSelected: appState.setSelectedTabIndex,
              destinations: _tabs
                  .map(
                    (tab) => NavigationDestination(
                      icon: Icon(tab.icon),
                      label: tab.label,
                    ),
                  )
                  .toList(),
            ),
          ),
        );
      },
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader({required this.sectionTitle});

  final String sectionTitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        const NotifyloopLogo(size: 44),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppConstants.appName,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.navy,
                  letterSpacing: -0.3,
                ),
              ),
              Text(
                AppConstants.appTagline,
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.navy,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            sectionTitle,
            style: textTheme.labelMedium?.copyWith(
              color: AppColors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyMetricsRow extends StatelessWidget {
  const _EmptyMetricsRow({
    required this.activeBookingsCount,
    required this.pendingDuesCount,
  });

  final int activeBookingsCount;
  final int pendingDuesCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _MetricTile(
            label: 'Active Bookings',
            value: '$activeBookingsCount',
            accentColor: AppColors.purple,
            softColor: AppColors.purpleSoft,
            icon: Icons.event_rounded,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _MetricTile(
            label: 'Pending Dues',
            value: '$pendingDuesCount',
            accentColor: AppColors.pink,
            softColor: AppColors.pinkSoft,
            icon: Icons.schedule_rounded,
          ),
        ),
      ],
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.accentColor,
    required this.softColor,
    required this.icon,
  });

  final String label;
  final String value;
  final Color accentColor;
  final Color softColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: softColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: accentColor),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.textMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyStateCard extends StatelessWidget {
  const _EmptyStateCard({required this.tab});

  final _TabConfig tab;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.purpleSoft,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                tab.emptyIcon,
                size: 30,
                color: AppColors.purple,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              tab.emptyTitle,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              tab.emptySubtitle,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textMuted,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabConfig {
  const _TabConfig({
    required this.label,
    required this.icon,
    required this.title,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.emptyIcon,
  });

  final String label;
  final IconData icon;
  final String title;
  final String emptyTitle;
  final String emptySubtitle;
  final IconData emptyIcon;
}
