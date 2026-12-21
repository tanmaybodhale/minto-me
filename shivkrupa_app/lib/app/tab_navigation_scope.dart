import 'package:flutter/widgets.dart';

/// Lets any screen (Home's category cards, Profile's "Order History"
/// tile, etc.) switch MainShell's bottom-nav tab without a direct
/// dependency on MainShell itself.
class TabNavigationScope extends InheritedWidget {
  const TabNavigationScope({super.key, required this.onRequest, required super.child});

  final void Function(int index) onRequest;

  static void Function(int index)? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<TabNavigationScope>()?.onRequest;
  }

  @override
  bool updateShouldNotify(TabNavigationScope oldWidget) => onRequest != oldWidget.onRequest;
}
