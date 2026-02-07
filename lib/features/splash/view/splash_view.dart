import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodel/splash_viewmodel.dart';
import '../../../core/navigation/main_navigation.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      final splashVm = context.read<SplashViewModel>();

      await splashVm.wait();

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const MainNavigationView(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SplashViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Image(
              image: AssetImage('assets/images/logotubes.png'),
              width: 220,
            ),
            const SizedBox(height: 24),
            if (vm.isLoading)
              const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
