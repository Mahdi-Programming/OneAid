import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import '../state/app_settings.dart';

/// All user-facing text lives here, in English and Bangla.
/// Use `context.tr('key')` inside build methods only.
const Map<String, Map<String, String>> _t = {
  'en': {
    'nav_home': 'Home',
    'nav_donors': 'Donors',
    'nav_requests': 'Requests',
    'nav_profile': 'Profile',
    'tagline_1': 'Find blood donors\n',
    'tagline_2': 'when every minute counts.',
    'landing_sub':
        'Post an emergency request or register as a donor. OneAid connects people who need blood with people who can give it.',
    'f1_t': 'Search donors',
    'f1_d': 'Filter by blood group and availability.',
    'f2_t': 'Request blood',
    'f2_d': 'Share patient, hospital and urgency in one form.',
    'f3_t': 'Become a donor',
    'f3_d': 'Keep your profile and availability up to date.',
    'get_started': 'Get started',
    'have_account': 'I already have an account',
    'welcome_back': 'Welcome back',
    'login_sub': 'Log in to find or give blood.',
    'email_or_phone': 'Email or phone number',
    'email': 'Email',
    'password': 'Password',
    'confirm_password': 'Confirm password',
    'login': 'Log in',
    'new_here': 'New to OneAid? Create an account',
    'create_account': 'Create account',
    'join_sub': 'Join OneAid in under a minute.',
    'full_name': 'Full name',
    'phone': 'Phone number',
    'blood_group': 'Blood group',
    'skip': 'Skip',
    'next': 'Next',
    'splash_tag': 'Every drop counts',
    'ob1_t': 'Find donors fast',
    'ob1_d': 'Search by blood group and see who is available near you.',
    'ob2_t': 'Request blood in a minute',
    'ob2_d': 'Share the patient, hospital and urgency in one simple form.',
    'ob3_t': "Become someone's hero",
    'ob3_d': 'Register as a donor and help save a life when it matters most.',
  },
  'bn': {
    'nav_home': 'হোম',
    'nav_donors': 'রক্তদাতা',
    'nav_requests': 'অনুরোধ',
    'nav_profile': 'প্রোফাইল',
    'tagline_1': 'রক্তদাতা খুঁজুন\n',
    'tagline_2': 'যখন প্রতিটি মুহূর্ত মূল্যবান।',
    'landing_sub':
        'জরুরি রক্তের অনুরোধ করুন অথবা রক্তদাতা হিসেবে নিবন্ধন করুন। ওয়ানএইড রক্তের প্রয়োজনে থাকা মানুষকে রক্তদাতার সঙ্গে যুক্ত করে।',
    'f1_t': 'রক্তদাতা খুঁজুন',
    'f1_d': 'রক্তের গ্রুপ ও প্রাপ্যতা অনুযায়ী খুঁজুন।',
    'f2_t': 'রক্তের অনুরোধ',
    'f2_d': 'একটি ফর্মে রোগী, হাসপাতাল ও জরুরিতার তথ্য দিন।',
    'f3_t': 'রক্তদাতা হন',
    'f3_d': 'আপনার প্রোফাইল ও প্রাপ্যতা হালনাগাদ রাখুন।',
    'get_started': 'শুরু করুন',
    'have_account': 'আমার অ্যাকাউন্ট আছে',
    'welcome_back': 'স্বাগতম',
    'login_sub': 'রক্ত খুঁজতে বা দিতে লগইন করুন।',
    'email_or_phone': 'ইমেইল বা ফোন নম্বর',
    'email': 'ইমেইল',
    'password': 'পাসওয়ার্ড',
    'confirm_password': 'পাসওয়ার্ড নিশ্চিত করুন',
    'login': 'লগইন',
    'new_here': 'ওয়ানএইডে নতুন? অ্যাকাউন্ট খুলুন',
    'create_account': 'অ্যাকাউন্ট খুলুন',
    'join_sub': 'এক মিনিটেরও কম সময়ে ওয়ানএইডে যোগ দিন।',
    'full_name': 'পূর্ণ নাম',
    'phone': 'ফোন নম্বর',
    'blood_group': 'রক্তের গ্রুপ',
    'skip': 'এড়িয়ে যান',
    'next': 'পরবর্তী',
    'splash_tag': 'প্রতিটি ফোঁটাই মূল্যবান',
    'ob1_t': 'দ্রুত রক্তদাতা খুঁজুন',
    'ob1_d': 'রক্তের গ্রুপ অনুযায়ী খুঁজুন এবং কাছাকাছি কারা প্রস্তুত তা দেখুন।',
    'ob2_t': 'এক মিনিটে রক্তের অনুরোধ',
    'ob2_d': 'একটি সহজ ফর্মে রোগী, হাসপাতাল ও জরুরিতার তথ্য দিন।',
    'ob3_t': 'কারও জীবনের নায়ক হন',
    'ob3_d': 'রক্তদাতা হিসেবে নিবন্ধন করুন এবং সবচেয়ে জরুরি সময়ে একটি জীবন বাঁচাতে সাহায্য করুন।',
  },
};

extension Tr on BuildContext {
  String tr(String key) {
    final lang = watch<AppSettings>().lang;
    return _t[lang]?[key] ?? _t['en']![key] ?? key;
  }
}
