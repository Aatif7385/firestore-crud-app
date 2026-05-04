import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'Home/HomePage.dart';

void main() async {

  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MaterialApp(
    home: MyApp(),
  ));
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Homepage();
  }
}
