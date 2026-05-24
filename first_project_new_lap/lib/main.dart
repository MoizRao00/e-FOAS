import 'package:first_project_new_lap/counter_model.dart';
import 'package:first_project_new_lap/homepage.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'decrementModel.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => CounterModel()),
        ChangeNotifierProvider(create: (context) => Decrementmodel()),
      ],

      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: Homepage());
  }
}
