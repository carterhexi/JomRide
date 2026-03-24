import 'package:flutter/foundation.dart';

class UserData {
  final String name;
  final String email;
  final String passwordMasked;
  final String balanceText;
  final String profileImageAsset;
  final String customerId;
  final String phone;

  const UserData({
    required this.name,
    required this.email,
    required this.passwordMasked,
    required this.balanceText,
    required this.profileImageAsset,
    required this.customerId,
    required this.phone,
  });

  UserData copyWith({
    String? name,
    String? email,
    String? passwordMasked,
    String? balanceText,
    String? profileImageAsset,
    String? customerId,
    String? phone,
  }) {
    return UserData(
      name: name ?? this.name,
      email: email ?? this.email,
      passwordMasked: passwordMasked ?? this.passwordMasked,
      balanceText: balanceText ?? this.balanceText,
      profileImageAsset: profileImageAsset ?? this.profileImageAsset,
      customerId: customerId ?? this.customerId,
      phone: phone ?? this.phone,
    );
  }
}

class UserStore {
  static final ValueNotifier<UserData> user = ValueNotifier(
    const UserData(
      name: 'Wong Zhi Xian',
      email: 'wong@gmail.com',
      passwordMasked: '*******',
      balanceText: 'RM1,000',
      profileImageAsset: 'assets/images/CustomerProfilePic.png',
      customerId: 'CUST-0001',
      phone: '+60 12-345 6789',
    ),
  );
}