/// Responsive kırılım noktaları – docs/05-ui-ux-guidelines.md §4 (NFR-04).
class Breakpoints {
  const Breakpoints._();

  /// Bu genişlikten itibaren listeler 2 sütun.
  static const double medium = 600;

  /// Bu genişlikten itibaren NavigationRail + liste/detay yan yana.
  static const double expanded = 840;

  static bool isCompact(double width) => width < medium;
  static bool isMedium(double width) => width >= medium && width < expanded;
  static bool isExpanded(double width) => width >= expanded;
}
