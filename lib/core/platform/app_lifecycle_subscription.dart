import 'package:flutter/widgets.dart';

/// Ignore callbacks already captured by a dispatch when its owner is disposed.
class AppLifecycleSubscription with WidgetsBindingObserver {
  AppLifecycleSubscription(this.onState) {
    WidgetsBinding.instance.addObserver(this);
  }
  final ValueChanged<AppLifecycleState> onState;
  bool _active = true;
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_active) onState(state);
  }

  void dispose() {
    _active = false;
    WidgetsBinding.instance.removeObserver(this);
  }
}
