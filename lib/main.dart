import 'package:flutter/material.dart';
import 'supabase_client.dart';
import 'root_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseClientManager.initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Advanced Audio Player',
      theme: ThemeData.dark().copyWith(
        useMaterial3: true,
      ),
      home: const RootScreen(),
    );
  }
}
