import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:tuc/constants/app_theme.dart';
import 'package:tuc/screens/chat_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    print('Warning: Could not load .env file: $e');
  }
  
  runApp(const TUCApp());
}

class TUCApp extends StatelessWidget {
  const TUCApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TUC Assistant',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: const ChatScreen(),
    );
  }
}
