import 'package:flutter/material.dart';

enum UserRole { user, admin, guest }

class UserProvider extends ChangeNotifier {
  UserRole _role = UserRole.guest;
  String _userName = "";
  String _userId = ""; // Keeps track of the Firebase UID

  // Getters
  UserRole get role => _role;
  String get userName => _userName;
  String get userId => _userId;
  bool get isAdmin => _role == UserRole.admin;
  bool get isUser => _role == UserRole.user;

  // 1. Matches your LoginScreen call: userProv.loginAsUser(displayName)
  void loginAsUser(String name, {String uid = ""}) {
    _role = UserRole.user;
    _userName = name;
    _userId = uid;
    notifyListeners();
  }

  // 2. Matches your LoginScreen call: userProv.loginAsAdmin()
  void loginAsAdmin({String name = "Admin Manager", String uid = ""}) {
    _role = UserRole.admin;
    _userName = name;
    _userId = uid;
    notifyListeners();
  }

  // Log out
  void logout() {
    _role = UserRole.guest;
    _userName = "";
    _userId = "";
    notifyListeners();
  }
}