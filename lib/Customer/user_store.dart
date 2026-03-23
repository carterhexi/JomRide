// lib/Customer/user_store.dart
import 'package:flutter/foundation.dart';

class UserData {
  final String name;
  final String email;
  final String passwordMasked;
  final String balanceText;
  final String profileImageAsset;

  // NEW
  final String customerId;
  final String phone;

  const UserData({
    required this.name,
    required this.email,
    required this.passwordMasked,
    required this.balanceText,
    required this.profileImageAsset,
    required this.customerId, // NEW
    required this.phone,      // NEW
  });

  UserData copyWith({
    String? name,
    String? email,
    String? passwordMasked,
    String? balanceText,
    String? profileImageAsset,
    String? customerId, // NEW
    String? phone,      // NEW
  }) {
    return UserData(
      name: name ?? this.name,
      email: email ?? this.email,
      passwordMasked: passwordMasked ?? this.passwordMasked,
      balanceText: balanceText ?? this.balanceText,
      profileImageAsset: profileImageAsset ?? this.profileImageAsset,
      customerId: customerId ?? this.customerId, // NEW
      phone: phone ?? this.phone,                 // NEW
    );
  }
}

class UserStore {
  static final ValueNotifier<UserData> user = ValueNotifier<UserData>(
    const UserData(
      name: 'Wong Zhi Xian',
      email: 'wong@gmail.com',
      passwordMasked: '*******',
      balanceText: 'RM1,000',
      profileImageAsset: 'assets/images/CustomerProfilePic.png',
      // NEW defaults
      customerId: 'CUST-0001',
      phone: '+60 12-345 6789',
    ),
  );
}
