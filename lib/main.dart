// Warren Dominic S. Badong //

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'models/user.dart';
import 'services/auth_service.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/work_orders_screen.dart';
import 'screens/facilities_screen.dart';
import 'screens/users_screen.dart';
import 'screens/staffs_screen.dart';
import 'screens/create_account_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Campus Maintenance',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const HomeScreen(),
        '/create_account': (context) => const CreateAccountScreen(),
        '/settings': (context) => const SettingsScreen(),
        '/work_orders': (context) => const WorkOrdersScreen(),
        '/facilities': (context) => const FacilitiesScreen(),
        '/users': (context) => const UsersScreen(),
        '/staffs': (context) => const StaffsScreen(),
      },
    );
  }
}
