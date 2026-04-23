// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

class AppUser {
  final String name;
  final String phoneNumber;
  final String email;
  final String userId;
  final bool emailVerified;
  
  AppUser({
    required this.name,
    required this.phoneNumber,
    required this.email,
    required this.userId,
    this.emailVerified = false,
  });

  AppUser copyWith({
    String? name,
    String? phoneNumber,
    String? email,
    String? userId,
    bool? emailVerified,
  }) {
    return AppUser(
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      userId: userId ?? this.userId,
      emailVerified: emailVerified ?? this.emailVerified,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'name': name,
      'phoneNumber': phoneNumber,
      'email': email,
      'userId': userId,
      'emailVerified': emailVerified,
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      name: map['name'] as String,
      phoneNumber: map['phoneNumber'] as String,
      email: map['email'] as String,
      userId: map['userId'] as String,
      emailVerified: map['emailVerified'] as bool? ?? false,
    );
  }

  String toJson() => json.encode(toMap());

  factory AppUser.fromJson(String source) => AppUser.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'AppUser(name: $name, phoneNumber: $phoneNumber, email: $email, userId: $userId, emailVerified: $emailVerified)';
  }

  @override
  bool operator ==(covariant AppUser other) {
    if (identical(this, other)) return true;
  
    return 
      other.name == name &&
      other.phoneNumber == phoneNumber &&
      other.email == email &&
      other.userId == userId &&
      other.emailVerified == emailVerified;
  }

  @override
  int get hashCode {
    return name.hashCode ^
      phoneNumber.hashCode ^
      email.hashCode ^
      userId.hashCode ^
      emailVerified.hashCode;
  }
}
