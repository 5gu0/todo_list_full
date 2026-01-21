import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

class AuthConfig {
  static Future<List<Map<String, dynamic>>> loadLocalUsers() async {
    try {
      final data = await rootBundle.loadString('assets/credentials.json');
      final jsonMap = jsonDecode(data) as Map<String, dynamic>;
      final users = (jsonMap['users'] as List?) ?? [];
      return users.cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }

  static Future<String?> loadLoginNotice() async {
    try {
      final data = await rootBundle.loadString('assets/credentials.json');
      final jsonMap = jsonDecode(data) as Map<String, dynamic>;
      final notice = jsonMap['notice'];
      if (notice is String && notice.trim().isNotEmpty) {
        return notice;
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}