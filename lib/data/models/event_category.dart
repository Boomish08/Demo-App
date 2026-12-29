import 'package:material_ui/material_ui.dart';

/// Supported event service categories in Notifyloop.
enum EventCategory {
  wedding(
    label: 'Wedding',
    icon: Icons.favorite_rounded,
    pastelColor: Color(0xFFFCE7F3),
    accentColor: Color(0xFFDB2777),
  ),
  birthday(
    label: 'Birthday',
    icon: Icons.cake_rounded,
    pastelColor: Color(0xFFFEF3C7),
    accentColor: Color(0xFFD97706),
  ),
  corporate(
    label: 'Corporate',
    icon: Icons.business_center_rounded,
    pastelColor: Color(0xFFE0E7FF),
    accentColor: Color(0xFF4F46E5),
  ),
  party(
    label: 'Party',
    icon: Icons.celebration_rounded,
    pastelColor: Color(0xFFEDE9FE),
    accentColor: Color(0xFF6247F5),
  ),
  otherServices(
    label: 'Other Services',
    icon: Icons.auto_awesome_rounded,
    pastelColor: Color(0xFFD1FAE5),
    accentColor: Color(0xFF059669),
  );

  const EventCategory({
    required this.label,
    required this.icon,
    required this.pastelColor,
    required this.accentColor,
  });

  final String label;
  final IconData icon;
  final Color pastelColor;
  final Color accentColor;
}
