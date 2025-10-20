import 'package:continuous_rfid/features/continuous_read/continuous_read_screen.dart';
import 'package:flutter/material.dart';

class AppRoutes {
  static Route onGenerateRoutes(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return _materialRoute(const ContinuousReadScreen());

      case '/home':
        return _materialRoute(const ContinuousReadScreen());

      default:
        return _materialRoute(const ContinuousReadScreen());
    }
  }

  static Route<dynamic> _materialRoute(Widget view) {
    return MaterialPageRoute(builder: (_) => view, maintainState: false);
  }
}
