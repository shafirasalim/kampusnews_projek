import 'package:flutter/material.dart';

class SplashViewModel extends ChangeNotifier {
  bool isLoading = true;

  Future<void> wait() async {
    await Future.delayed(const Duration(seconds: 2));
    isLoading = false;
    notifyListeners();
  }
}
