import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/alert_popup_dialog.dart';
import '../../core/widgets/app_page_route.dart';
import '../../core/widgets/floating_bottom_nav_bar.dart';
import '../../core/widgets/notifyloop_logo.dart';
import '../../state/app_state.dart';
import '../bookings/booking_form_screen.dart';
import '../bookings/bookings_screen.dart';
import '../calendar/calendar_screen.dart';
import '../settings/settings_screen.dart';
import 'widgets/category_chips_section.dart';
import 'widgets/dashboard_hero.dart';
import 'widgets/dashboard_sections.dart';

/// Primary shell for Notifyloop, a booking, payment, and reminder manager
/// for event professionals.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _initialPopupShown = false;

  AppState get appState => widget.appState;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybeShowStartupAlerts();
    });
  }

  void _maybeShowStartupAlerts() {
    if (!mounted || _initialPopupShown) return;
    _initialPopupShown = true;
    final alerts = appState.activeAlerts;
    if (alerts.isNotEmpty) {
      AlertPopupDialog.show(
        context,
        appState: appState,
        alerts: alerts,
      );
    }
  }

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
            child: ResponsiveContent(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 28, 20, 6),
                      child: _BrandHeader(
                        alertCount: appState.activeAlerts.length,
                        onAlertsTap: () {
                          final alerts = appState.activeAlerts.isNotEmpty
                              ? appState.activeAlerts
                              : appState.allAlerts;
                          if (alerts.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('No active event or payment alerts.'),
                              ),
                            );
                            return;
                          }
                          AlertPopupDialog.show(
                            context,
                            appState: appState,
                            alerts: alerts,
                          );
                        },
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.navy,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              currentTab.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                    color: AppColors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 240),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) {
                        final slide = Tween<Offset>(
                          begin: const Offset(0, 0.02),
                          end: Offset.zero,
                        ).animate(animation);
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(position: slide, child: child),
                        );
                      },
                      child: Padding(
                        key: ValueKey<int>(selectedIndex),
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
                        child: _buildTabBody(context, selectedIndex),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: FloatingBottomNavBar(
                items: _navItems,
                selectedIndex: selectedIndex,
                onItemSelected: appState.setSelectedTabIndex,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTabBody(BuildContext context, int selectedIndex) {
    return switch (selectedIndex) {
      0 => Column(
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
                AppPageRoute<void>(
                  builder: (_) => BookingFormScreen(appState: appState),
                ),
              ),
              onCalendarTap: () => appState.setSelectedTabIndex(2),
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
      1 => BookingsScreen(appState: appState),
      2 => CalendarScreen(appState: appState),
      _ => SettingsScreen(appState: appState),
    };
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader({
    required this.alertCount,
    required this.onAlertsTap,
  });

  final int alertCount;
  final VoidCallback onAlertsTap;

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
        InkWell(
          onTap: onAlertsTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(
                  Icons.notifications_none_rounded,
                  color: AppColors.navy,
                  size: 20,
                ),
                if (alertCount > 0)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: const BoxDecoration(
                        color: AppColors.pink,
                        shape: BoxShape.circle,
                      ),
                    ),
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
