import 'package:flutter/material.dart';
import '../screens/landing_screen.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/home_screen.dart';
import '../screens/donor_profile_screen.dart';
import '../screens/blood_request_screen.dart';
import '../screens/donor_search_screen.dart';
import '../screens/request_list_screen.dart';
import '../screens/admin_screen.dart';

class Routes {
  static const landing = '/landing';
  static const login = '/login';
  static const register = '/register';
  static const home = '/home';
  static const donorProfile = '/donor-profile';
  static const createRequest = '/create-request';
  static const donorSearch = '/donor-search';
  static const requests = '/requests';
  static const admin = '/admin';

  static Map<String, WidgetBuilder> get table => {
        landing: (_) => const LandingScreen(),
        login: (_) => const LoginScreen(),
        register: (_) => const RegisterScreen(),
        home: (_) => const HomeScreen(),
        donorProfile: (_) => const DonorProfileScreen(),
        createRequest: (_) => const BloodRequestScreen(),
        donorSearch: (_) => const DonorSearchScreen(),
        requests: (_) => const RequestListScreen(),
        admin: (_) => const AdminScreen(),
      };
}
