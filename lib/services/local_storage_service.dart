import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/pesantren.dart';

class LocalStorageService {
  static const String _favoritesKey = 'pesantren_favorites';
  static const String _historyKey = 'search_history';
  static const String _usersKey = 'registered_users';
  static const String _currentUserKey = 'current_user';

  // ==================== FAVORITES ====================

  /// Get all favorite pesantren
  static Future<List<Map<String, String>>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_favoritesKey);
    if (data == null || data.isEmpty) return [];
    final List<dynamic> decoded = jsonDecode(data);
    return decoded.map((e) => Map<String, String>.from(e)).toList();
  }

  /// Add a pesantren to favorites
  static Future<void> addFavorite({
    required Pesantren pesantren,
    required String namaKabupaten,
  }) async {
    final favorites = await getFavorites();
    // Avoid duplicates
    if (favorites.any((f) => f['id'] == pesantren.id)) return;

    favorites.add({
      'id': pesantren.id,
      'nama': pesantren.nama,
      'nspp': pesantren.nspp,
      'alamat': pesantren.alamat,
      'kyai': pesantren.kyai,
      'kabupaten': namaKabupaten,
      'timestamp': DateTime.now().toIso8601String(),
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_favoritesKey, jsonEncode(favorites));
  }

  /// Remove a pesantren from favorites
  static Future<void> removeFavorite(String pesantrenId) async {
    final favorites = await getFavorites();
    favorites.removeWhere((f) => f['id'] == pesantrenId);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_favoritesKey, jsonEncode(favorites));
  }

  /// Check if a pesantren is in favorites
  static Future<bool> isFavorite(String pesantrenId) async {
    final favorites = await getFavorites();
    return favorites.any((f) => f['id'] == pesantrenId);
  }

  /// Clear all favorites
  static Future<void> clearFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_favoritesKey);
  }

  // ==================== SEARCH HISTORY ====================

  /// Get all search history
  static Future<List<Map<String, String>>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_historyKey);
    if (data == null || data.isEmpty) return [];
    final List<dynamic> decoded = jsonDecode(data);
    return decoded.map((e) => Map<String, String>.from(e)).toList();
  }

  /// Add an entry to search history
  static Future<void> addHistory({
    required String type,
    required String nama,
    String? detail,
  }) async {
    final history = await getHistory();

    // Remove duplicate if exists
    history.removeWhere((h) => h['nama'] == nama && h['type'] == type);

    // Insert at beginning (most recent first)
    history.insert(0, {
      'type': type,
      'nama': nama,
      'detail': detail ?? '',
      'timestamp': DateTime.now().toIso8601String(),
    });

    // Keep max 50 entries
    if (history.length > 50) {
      history.removeRange(50, history.length);
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_historyKey, jsonEncode(history));
  }

  /// Remove a single history entry by index
  static Future<void> removeHistory(int index) async {
    final history = await getHistory();
    if (index >= 0 && index < history.length) {
      history.removeAt(index);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_historyKey, jsonEncode(history));
    }
  }

  /// Clear all search history
  static Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_historyKey);
  }

  // ==================== AUTH & PROFILE ====================

  static Future<List<Map<String, String>>> _getRegisteredUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_usersKey);
    if (data == null || data.isEmpty) return [];
    final List<dynamic> decoded = jsonDecode(data);
    return decoded.map((e) => Map<String, String>.from(e)).toList();
  }

  /// Register a new user and automatically log in. Returns null on success or an error message.
  static Future<String?> registerUser({
    required String nama,
    required String email,
    required String password,
    String noHp = '',
    String kota = '',
  }) async {
    final users = await _getRegisteredUsers();
    final normalizedEmail = email.trim().toLowerCase();

    if (users.any((u) => (u['email'] ?? '').toLowerCase() == normalizedEmail)) {
      return 'Email sudah terdaftar. Silakan masuk.';
    }

    final newUser = {
      'nama': nama.trim(),
      'email': normalizedEmail,
      'password': password,
      'noHp': noHp.trim(),
      'kota': kota.trim(),
    };

    users.add(newUser);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, jsonEncode(users));
    await _saveCurrentSession({
      'nama': newUser['nama']!,
      'email': newUser['email']!,
      'noHp': newUser['noHp']!,
      'kota': newUser['kota']!,
      'isGuest': 'false',
    });
    return null;
  }

  /// Authenticate user with email & password. Returns null on success or an error message.
  static Future<String?> loginUser({
    required String email,
    required String password,
  }) async {
    final users = await _getRegisteredUsers();
    final normalizedEmail = email.trim().toLowerCase();

    final index = users.indexWhere(
      (u) => (u['email'] ?? '').toLowerCase() == normalizedEmail,
    );

    if (index == -1) {
      return 'Email belum terdaftar. Silakan daftar terlebih dahulu.';
    }

    final user = users[index];
    if (user['password'] != password) {
      return 'Kata sandi salah. Silakan coba lagi.';
    }

    await _saveCurrentSession({
      'nama': user['nama'] ?? 'Pengguna',
      'email': user['email'] ?? normalizedEmail,
      'noHp': user['noHp'] ?? '',
      'kota': user['kota'] ?? '',
      'isGuest': 'false',
    });
    return null;
  }

  /// Sign in as guest
  static Future<void> loginAsGuest() async {
    await _saveCurrentSession({
      'nama': 'Tamu',
      'email': 'tamu@pesantrenku.id',
      'noHp': '-',
      'kota': 'Indonesia',
      'isGuest': 'true',
    });
  }

  static Future<void> _saveCurrentSession(Map<String, String> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentUserKey, jsonEncode(user));
  }

  /// Get currently logged in user, or null if not logged in
  static Future<Map<String, String>?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_currentUserKey);
    if (data == null || data.isEmpty) return null;
    final dynamic decoded = jsonDecode(data);
    return Map<String, String>.from(decoded);
  }

  /// Update profile info of the current user
  static Future<void> updateCurrentUserProfile({
    required String nama,
    required String noHp,
    required String kota,
  }) async {
    final current = await getCurrentUser();
    if (current == null) return;

    final updated = {
      ...current,
      'nama': nama.trim(),
      'noHp': noHp.trim(),
      'kota': kota.trim(),
    };
    await _saveCurrentSession(updated);

    if (current['isGuest'] != 'true') {
      final users = await _getRegisteredUsers();
      final idx = users.indexWhere(
        (u) => (u['email'] ?? '').toLowerCase() == (current['email'] ?? '').toLowerCase(),
      );
      if (idx != -1) {
        users[idx]['nama'] = nama.trim();
        users[idx]['noHp'] = noHp.trim();
        users[idx]['kota'] = kota.trim();
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_usersKey, jsonEncode(users));
      }
    }
  }

  /// Logout active user
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
  }
}
