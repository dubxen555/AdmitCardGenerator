import 'package:flutter/foundation.dart';

import '../utils/app_routes.dart';

class WorkspaceProvider extends ChangeNotifier {
  String _currentRoute = AppRoutes.dashboard;

  String get currentRoute => _currentRoute;

  void selectRoute(String route) {
    if (_currentRoute == route) {
      return;
    }
    _currentRoute = route;
    notifyListeners();
  }
}
