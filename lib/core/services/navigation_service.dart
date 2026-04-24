import 'package:flutter/material.dart';

class NavigationService {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static BuildContext? get context => navigatorKey.currentContext;

  static void push(Widget page) {
    navigatorKey.currentState?.push(
      _slideRoute(page),
    );
  }

  static void pushReplacement(Widget page) {
    navigatorKey.currentState?.pushReplacement(
      _slideRoute(page),
    );
  }

  static void pushAndRemoveUntil(Widget? page) {
    if (page == null) return;
    navigatorKey.currentState?.pushAndRemoveUntil(
      _slideRoute(page),
      (route) => false,
    );
  }

  static void pop([dynamic result]) {
    navigatorKey.currentState?.pop(result);
  }

  static PageRouteBuilder _slideRoute(Widget page) {
    return PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 600),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        final tween =
            Tween(begin: begin, end: end).chain(CurveTween(curve: Curves.ease));
        return SlideTransition(position: animation.drive(tween), child: child);
      },
    );
  }
}
