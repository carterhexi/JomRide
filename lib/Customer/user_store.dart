// lib/Customer/user_store.dart
import 'package:flutter/foundation.dart';

class UserData {
  String name;
  String email;
  String passwordMasked; // display only (never store real password in plaintext)
  String balanceText;    // e.g., "RM1,000"
  String profileImageAsset;

  UserData({
    required this.name,
    required this.email,
    required this.passwordMasked,
    required this.balanceText,
    required this.profileImageAsset,
  });

  UserData copyWith({
    String? name,
    String? email,
    String? passwordMasked,
    String? balanceText,
    String? profileImageAsset,
  }) {
    return UserData(
      name: name ?? this.name,
      email: email ?? this.email,
      passwordMasked: passwordMasked ?? this.passwordMasked,
      balanceText: balanceText ?? this.balanceText,
      profileImageAsset: profileImageAsset ?? this.profileImageAsset,
    );
  }
}

class UserStore {
  // Global reactive state
  static final ValueNotifier<UserData> user = ValueNotifier<UserData>(
    UserData(
      name: 'Wong Zhi Xian',
      email: 'wong@gmail.com',
      passwordMasked: '*******',
      balanceText: 'RM1,000',
      profileImageAsset: 'assets/images/CustomerProfilePic.png',
    ),
  );
}