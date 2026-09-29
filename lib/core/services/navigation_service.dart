// import 'package:flutter/material.dart';
//
// class NavigationService {
//   static final GlobalKey<NavigatorState> navigatorKey =
//       GlobalKey<NavigatorState>();
//
//   static BuildContext? get context => navigatorKey.currentContext;
//
//   static void push(Widget page) {
//     navigatorKey.currentState?.push(
//       _slideRoute(page),
//     );
//   }
//
//   static void pushReplacement(Widget page) {
//     navigatorKey.currentState?.pushReplacement(
//       _slideRoute(page),
//     );
//   }
//
//   static void pushAndRemoveUntil(Widget? page) {
//     if (page == null) return;
//     navigatorKey.currentState?.pushAndRemoveUntil(
//       _slideRoute(page),
//       (route) => false,
//     );
//   }
//
//   static void pop([dynamic result]) {
//     navigatorKey.currentState?.pop(result);
//   }
//
//   static PageRouteBuilder _slideRoute(Widget page) {
//     return PageRouteBuilder(
//       transitionDuration: const Duration(milliseconds: 600),
//       pageBuilder: (_, __, ___) => page,
//       transitionsBuilder: (_, animation, __, child) {
//         const begin = Offset(1.0, 0.0);
//         const end = Offset.zero;
//         final tween =
//             Tween(begin: begin, end: end).chain(CurveTween(curve: Curves.ease));
//         return SlideTransition(position: animation.drive(tween), child: child);
//       },
//     );
//   }
// }


import 'dart:io';

import 'package:flutter/cupertino.dart';

enum SlideDirection { left, right, top, bottom }

class NavigationService {
  static final GlobalKey<NavigatorState> navigatorKey =
  GlobalKey<NavigatorState>();

  static BuildContext? get context => navigatorKey.currentContext;
  static Type? _currentScreen;

  static Type? get currentScreen => _currentScreen;

  static void pop<T extends Object?>([T? result]) {
    navigatorKey.currentState?.pop(result);
  }

  static void popSteps(int steps) {
    int count = 0;
    Navigator.popUntil(context!, (route) {
      return count++ >= steps;
    });
  }

  /// Push new screen
  static Future<void> push(
      Widget page, {
        SlideDirection direction = SlideDirection.right,
      }) {
    final prevScreen = _currentScreen;
    _currentScreen = page.runtimeType;

    return navigatorKey.currentState!.push(_getPageRoute(page, direction)).then(
          (_) {
        _currentScreen = prevScreen;
      },
    );
  }

  /// Replace current screen
  static Future<void> pushReplacement(
      Widget page, {
        SlideDirection direction = SlideDirection.right,

      }) {
    _currentScreen = page.runtimeType;
    return navigatorKey.currentState!.pushReplacement(_getPageRoute(page, direction),);
  }

  /// Push and clear all previous
  static Future<void> pushAndRemoveUntil(
      Widget page, {
        SlideDirection direction = SlideDirection.right,
      }) {
    _currentScreen = page.runtimeType;
    return navigatorKey.currentState!.pushAndRemoveUntil(
      _getPageRoute(page, direction),
          (route) => false,
    );
  }

  /// Create route with screen type stored in settings
  static PageRoute _getPageRoute(Widget page, SlideDirection direction) {
    final settings = RouteSettings(name: page.runtimeType.toString());

    if (Platform.isIOS && direction == SlideDirection.right) {
      return CupertinoPageRoute(builder: (_) => page, settings: settings);
    }
    return SlideTransitionPageRoute(
      page: page,
      direction: direction,
      duration: const Duration(milliseconds: 200),
      settings: settings,
    );
  }
}

class SlideTransitionPageRoute extends PageRouteBuilder {
  final Widget page;
  final SlideDirection direction;
  final Duration duration;

  SlideTransitionPageRoute({
    required this.page,
    this.direction = SlideDirection.right,
    this.duration = const Duration(milliseconds: 200),
    RouteSettings? settings,
  }) : super(
    settings: settings,
    transitionDuration: duration,
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      Offset begin;
      switch (direction) {
        case SlideDirection.left:
          begin = const Offset(-1.0, 0.0);
          break;
        case SlideDirection.right:
          begin = const Offset(1.0, 0.0);
          break;
        case SlideDirection.top:
          begin = const Offset(0.0, -1.0);
          break;
        case SlideDirection.bottom:
          begin = const Offset(0.0, 1.0);
          break;
      }
      const end = Offset.zero;
      const curve = Curves.ease;

      var tween = Tween(
        begin: begin,
        end: end,
      ).chain(CurveTween(curve: curve));
      var offsetAnimation = animation.drive(tween);

      return SlideTransition(position: offsetAnimation, child: child);
    },
  );

}
