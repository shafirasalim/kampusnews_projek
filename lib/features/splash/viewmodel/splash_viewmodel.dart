class SplashViewModel {
  Future<void> wait() async {
    await Future.delayed(const Duration(seconds: 2));
  }
}
