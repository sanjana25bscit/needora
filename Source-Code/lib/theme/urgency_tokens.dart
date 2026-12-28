import "package:material_ui/material_ui.dart";

enum UrgencyLevel { critical, high, moderate, readyVerified, infoGap }

class UrgencyToken {
  final UrgencyLevel level;
  final String label;
  final IconData icon;
  final Color color;
  final Color onColor;
  final Color container;
  final Color onContainer;

  const UrgencyToken({
    required this.level,
    required this.label,
    required this.icon,
    required this.color,
    required this.onColor,
    required this.container,
    required this.onContainer,
  });

  static UrgencyToken of(UrgencyLevel level, ColorScheme scheme) {
    final isDark = scheme.brightness == Brightness.dark;
    switch (level) {
      case UrgencyLevel.critical:
        return UrgencyToken(
          level: level,
          label: "Critical",
          icon: Icons.error_rounded,
          color: scheme.error,
          onColor: scheme.onError,
          container: scheme.errorContainer,
          onContainer: scheme.onErrorContainer,
        );
      case UrgencyLevel.high:
        return UrgencyToken(
          level: level,
          label: "High",
          icon: Icons.warning_rounded,
          color: isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309),
          onColor: isDark ? const Color(0xFF451A03) : Colors.white,
          container: isDark ? const Color(0xFF451A03) : const Color(0xFFFEF3C7),
          onContainer: isDark ? const Color(0xFFFDE68A) : const Color(0xFF78350F),
        );
      case UrgencyLevel.moderate:
        return UrgencyToken(
          level: level,
          label: "Medium",
          icon: Icons.schedule_rounded,
          color: isDark ? const Color(0xFF60A5FA) : const Color(0xFF1D4ED8),
          onColor: isDark ? const Color(0xFF172554) : Colors.white,
          container: isDark ? const Color(0xFF1E3A5F) : const Color(0xFFDBEAFE),
          onContainer: isDark ? const Color(0xFFBFDBFE) : const Color(0xFF1E3A8A),
        );
      case UrgencyLevel.readyVerified:
        return UrgencyToken(
          level: level,
          label: "Low / Ready",
          icon: Icons.verified_rounded,
          color: isDark ? const Color(0xFF34D399) : const Color(0xFF047857),
          onColor: isDark ? const Color(0xFF022C22) : Colors.white,
          container: isDark ? const Color(0xFF064E3B) : const Color(0xFFD1FAE5),
          onContainer: isDark ? const Color(0xFFD1FAE5) : const Color(0xFF064E3B),
        );
      case UrgencyLevel.infoGap:
        return UrgencyToken(
          level: level,
          label: "Low",
          icon: Icons.info_outline_rounded,
          color: scheme.secondary,
          onColor: scheme.onSecondary,
          container: scheme.secondaryContainer,
          onContainer: scheme.onSecondaryContainer,
        );
    }
  }

  static UrgencyLevel fromDueDate(DateTime dueAt, {DateTime? now, bool isDone = false}) {
    if (isDone) return UrgencyLevel.readyVerified;
    final n = now ?? DateTime.now();
    if (dueAt.isBefore(n)) return UrgencyLevel.critical;
    final diff = dueAt.difference(n);
    if (diff <= const Duration(hours: 24)) return UrgencyLevel.high;
    if (diff <= const Duration(days: 3)) return UrgencyLevel.moderate;
    return UrgencyLevel.infoGap;
  }
}
