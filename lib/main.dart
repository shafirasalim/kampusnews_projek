import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:projek_mediakampus/features/profile/viewmodel/profile_viewmodel.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'features/splash/view/splash_view.dart';
import 'features/auth/viewmodel/auth_viewmodel.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthViewModel(),
        ),
        ChangeNotifierProvider(
          create: (_) => ProfileViewModel(),
       ),
        // nanti nambah ViewModel lain di sini
      ],
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: SplashView(),
      ),
    );
  }
}
