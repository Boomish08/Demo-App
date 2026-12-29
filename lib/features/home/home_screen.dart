import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/floating_bottom_nav_bar.dart';
import '../../core/widgets/notifyloop_logo.dart';
import '../../state/app_state.dart';
import '../bookings/booking_form_screen.dart';
import '../bookings/bookings_screen.dart';
import '../calendar/calendar_screen.dart';
import '../onboarding/onboarding_screen.dart';
import 'widgets/category_chips_section.dart';
import 'widgets/dashboard_hero.dart';
import 'widgets/dashboard_sections.dart';

/// Primary shell for Notifyloop, a booking, payment, and reminder manager
/// for event professionals.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.appState});

  final AppState appState;

  static const List<FloatingNavItem> _navItems = [
    FloatingNavItem(
      label: 'Home',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    FloatingNavItem(
      label: 'Bookings',
      icon: Icons.receipt_long_outlined,
      activeIcon: Icons.receipt_long_rounded,
    ),
    FloatingNavItem(
      label: 'Calendar',
      icon: Icons.calendar_month_outlined,
      activeIcon: Icons.calendar_month_rounded,
    ),
    FloatingNavItem(
      label: 'Settings',
      icon: Icons.settings_outlined,
      activeIcon: Icons.settings_rounded,
    ),
  ];

  static const List<_TabConfig> _tabs = [
    _TabConfig(
      title: 'Home',
      emptyTitle: 'Ready for your first event',
      emptySubtitle:
          'Your booking, payment, and reminder summaries will appear here once you add your first booking.',
      emptyIcon: Icons.event_available_rounded,
    ),
    _TabConfig(
      title: 'Bookings',
      emptyTitle: 'No bookings yet',
      emptySubtitle:
          'Your client event bookings and payment schedules are empty. Start fresh with your real events.',
      emptyIcon: Icons.event_note_rounded,
    ),
    _TabConfig(
      title: 'Calendar',
      emptyTitle: 'Your calendar is clear',
      emptySubtitle:
          'Scheduled event dates and payment due dates will appear here once you add bookings.',
      emptyIcon: Icons.calendar_today_rounded,
    ),
    _TabConfig(
      title: 'Settings',
      emptyTitle: 'Workspace Settings',
      emptySubtitle:
          'Manage your Notifyloop preferences and review app details.',
      emptyIcon: Icons.settings_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final selectedIndex = appState.selectedTabIndex.clamp(
          0,
          _tabs.length - 1,
        );
        final currentTab = _tabs[selectedIndex];

        return Scaffold(
          backgroundColor: AppColors.background,
          extendBody: true,
          body: SafeArea(
            bottom: false,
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
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DashboardHeroSection(
                            totalBookings: appState.totalBookingsCount,
                            upcomingEvents: appState.upcomingEventsCount,
                            outstandingAmount: appState.outstandingAmount,
                            collectedAmount: appState.collectedAmount,
                          ),
                          const SizedBox(height: 16),
                          DashboardShortcutsRow(
                            onAddBookingTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    BookingFormScreen(appState: appState),
                              ),
                            ),
                            onCalendarTap: () =>
                                appState.setSelectedTabIndex(2),
                          ),
                          const SizedBox(height: 22),
                          CategoryChipsSection(
                            selectedCategory: appState.selectedCategory,
                            onCategoryTap: appState.toggleCategory,
                          ),
                          const SizedBox(height: 22),
                          DashboardEmptySection(
                            title: 'Upcoming events',
                            count: appState.upcomingEventsCount,
                            emptyTitle: 'No upcoming events yet',
                            emptySubtitle:
                                'When you add a booking, your upcoming event dates will appear right here.',
                            icon: Icons.celebration_rounded,
                            accentColor: AppColors.purple,
                            softColor: AppColors.purpleSoft,
                          ),
                          const SizedBox(height: 20),
                          const DashboardEmptySection(
                            title: 'Payment deadlines',
                            count: 0,
                            emptyTitle: 'No payment deadlines',
                            emptySubtitle:
                                'Deposit and balance due dates will show up here so nothing slips through.',
                            icon: Icons.payments_rounded,
                            accentColor: AppColors.pink,
                            softColor: AppColors.pinkSoft,
                          ),
                        ],
                      ),
                    ),
                  )
                else if (selectedIndex == 1)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
                      child: BookingsScreen(appState: appState),
                    ),
                  )
                else if (selectedIndex == 2)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
                      child: CalendarScreen(appState: appState),
                    ),
                  )
                else
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
                      child: selectedIndex == 3
                          ? _SettingsView(appState: appState)
                          : _EmptyStateCard(tab: currentTab),
                    ),
                  ),
              ],
            ),
          ),
          bottomNavigationBar: FloatingBottomNavBar(
            items: _navItems,
            selectedIndex: selectedIndex,
            onItemSelected: appState.setSelectedTabIndex,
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

class _SettingsView extends StatelessWidget {
  const _SettingsView({required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Preferences',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Configure your Notifyloop workspace.',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.purpleSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      color: AppColors.purple,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    'View Onboarding',
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.navy,
                    ),
                  ),
                  subtitle: Text(
                    'Revisit the 3-step introduction',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textMuted,
                  ),
                  onTap: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => OnboardingScreen(appState: appState),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TabConfig {
  const _TabConfig({
    required this.title,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.emptyIcon,
  });

  final String title;
  final String emptyTitle;
  final String emptySubtitle;
  final IconData emptyIcon;
}
