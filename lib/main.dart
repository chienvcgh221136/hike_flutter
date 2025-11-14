import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/hike_list_screen.dart'; 

void main() {
  WidgetsFlutterBinding.ensureInitialized(); 
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
     return MaterialApp(
        title: 'Hike Manager',
        debugShowCheckedModeBanner: false, 
        theme: ThemeData(
          primarySwatch: Colors.lightGreen, 
          scaffoldBackgroundColor: const Color(0xFFF0F4F8),
          iconTheme: const IconThemeData(color: Colors.black),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFFF0F4F8),
            elevation: 0,
            titleTextStyle: TextStyle(color: Colors.black, fontSize: 22, fontWeight: FontWeight.bold)
          ),
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        home: HikeListScreen(),
      );
  }
}