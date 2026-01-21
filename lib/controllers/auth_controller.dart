import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import '../config/auth_config.dart';
import '../db/db_helper.dart';
import '../models/user_model.dart';

class AuthController extends GetxController {
  final _box = GetStorage();
  final String _tokenKey = 'accessToken';
  final String _refreshTokenKey = 'refreshToken';
  final String _userKey = 'userData';

  var isLoggedIn = false.obs;
  var isLoading = false.obs;
  var userData = {}.obs;

  @override
  void onInit() {
    super.onInit();
    checkLoginStatus();
  }

  void checkLoginStatus() {
    String? token = _box.read(_tokenKey);
    if (token != null && token.isNotEmpty) {
      isLoggedIn.value = true;
      var savedUser = _box.read(_userKey);
      if (savedUser != null) {
        userData.value = savedUser;
      }
    } else {
      isLoggedIn.value = false;
    }
  }

  Future<bool> login(String username, String password) async {
    try {
      isLoading.value = true;
      // Load local credentials
      final localUsers = await AuthConfig.loadLocalUsers();
      final matched = localUsers.firstWhere(
        (u) => (u['username']?.toString().toLowerCase() ?? '') == username.toLowerCase()
             && (u['password']?.toString() ?? '') == password,
        orElse: () => {},
      );

      if (matched.isNotEmpty) {
        // Simulate tokens with local auth
        _box.write(_tokenKey, 'local-token');
        _box.write(_refreshTokenKey, 'local-refresh');

        final userDataToSave = {
          'id': matched['id'] ?? DateTime.now().millisecondsSinceEpoch,
          'username': matched['username'],
          'email': matched['email'] ?? '',
          'firstName': matched['firstName'] ?? '',
          'lastName': matched['lastName'] ?? '',
          'image': matched['image'] ?? '',
        };
        _box.write(_userKey, userDataToSave);

        // Save to local DB
        try {
          await DBHelper.instance.insertUser(User.fromJson(userDataToSave));
        } catch (_) {}

        userData.value = userDataToSave;
        isLoggedIn.value = true;
        isLoading.value = false;
        return true;
      }

      isLoading.value = false;
      Get.snackbar(
        'خطأ في تسجيل الدخول',
        'اسم المستخدم أو كلمة المرور غير صحيحة',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
      );
      return false;
    } catch (e) {
      isLoading.value = false;
      Get.snackbar(
        'خطأ',
        'حدث خطأ أثناء الاتصال. يرجى المحاولة مرة أخرى',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
      );
      return false;
    }
  }

  void logout() {
    _box.remove(_tokenKey);
    _box.remove(_refreshTokenKey);
    _box.remove(_userKey);
    isLoggedIn.value = false;
    userData.value = {};
    // Navigate will be handled by the calling screen
  }

  String? getAccessToken() {
    return _box.read(_tokenKey);
  }

  bool getIsLoggedIn() {
    return _box.read(_tokenKey) != null;
  }

  // Fetch full user data from API and save to local database
  Future<void> _fetchAndSaveUserData(int userId, String token, Map<String, dynamic> basicUserData) async {
    try {
      // Fetch user data from API
      final response = await http.get(
        Uri.parse('https://dummyjson.com/users/$userId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        var userDataFromApi = jsonDecode(response.body);
        
        // Create User model from API response
        User user = User.fromJson(userDataFromApi);
        
        // Save to local database
        await DBHelper.instance.insertUser(user);
        
        print('تم حفظ بيانات المستخدم في قاعدة البيانات المحلية');
      } else {
        print('فشل جلب بيانات المستخدم من API: ${response.statusCode}');
        // If API call fails, save basic data from login response
        User user = User(
          id: basicUserData['id'],
          username: basicUserData['username'],
          email: basicUserData['email'],
          firstName: basicUserData['firstName'],
          lastName: basicUserData['lastName'],
          image: basicUserData['image'],
        );
        await DBHelper.instance.insertUser(user);
        print('تم حفظ البيانات الأساسية للمستخدم في قاعدة البيانات المحلية');
      }
    } catch (e) {
      print('خطأ في جلب بيانات المستخدم: $e');
      // If API call fails, save basic data from login response
      try {
        User user = User(
          id: basicUserData['id'],
          username: basicUserData['username'],
          email: basicUserData['email'],
          firstName: basicUserData['firstName'],
          lastName: basicUserData['lastName'],
          image: basicUserData['image'],
        );
        await DBHelper.instance.insertUser(user);
        print('تم حفظ البيانات الأساسية للمستخدم في قاعدة البيانات المحلية');
      } catch (dbError) {
        print('خطأ في حفظ بيانات المستخدم في قاعدة البيانات: $dbError');
      }
    }
  }

  // Get user data from local database
  Future<User?> getUserFromDatabase() async {
    try {
      int? userId = userData['id'];
      if (userId != null) {
        return await DBHelper.instance.getUserById(userId);
      }
      return await DBHelper.instance.getCurrentUser();
    } catch (e) {
      print('خطأ في جلب بيانات المستخدم من قاعدة البيانات: $e');
      return null;
    }
  }
}