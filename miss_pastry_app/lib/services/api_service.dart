import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'https://popcorn-comment-deviation.ngrok-free.dev/api';

  static String? _token;
  static Map<String, dynamic>? currentUser;

  static Future<String?> getToken() async {
    if (_token != null) return _token;
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
    return _token;
  }

  static Future<Map<String, String>> _headers({bool withAuth = true}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    if (withAuth) {
      final token = await getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  static Future<Map<String, dynamic>> login(
      String usernameEmail, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: await _headers(withAuth: false),
        body: jsonEncode({
          'username_email': usernameEmail,
          'password': password,
        }),
      );

      final decoded = _decodeResponse(response);
      if (decoded is! Map<String, dynamic>) {
        return {
          'success': false,
          'message': 'Respons server tidak valid (${response.statusCode}).',
        };
      }
      final body = decoded;
      if (response.statusCode == 200 && body['status'] == true) {
        final data = body['data'] as Map<String, dynamic>;
        _token = data['token']?.toString();
        currentUser = (data['pengguna'] ?? data['user'] ?? data)
            as Map<String, dynamic>;

        final prefs = await SharedPreferences.getInstance();
        if (_token != null) {
          await prefs.setString('auth_token', _token!);
        }
        await prefs.setString(
            'user_role', currentUser?['role']?.toString() ?? '');
        return {'success': true, 'user': currentUser};
      }

      return {
        'success': false,
        'message': body['message'] ?? 'Login gagal. Periksa email & password.',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server CI4 ($e)',
      };
    }
  }

  static Future<Map<String, dynamic>> register({
    required String nama,
    required String usernameEmail,
    required String password,
    required String noTelepon,
    String alamatKontak = '',
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: await _headers(withAuth: false),
        body: jsonEncode({
          'nama': nama,
          'username_email': usernameEmail,
          'password': password,
          'no_telepon': noTelepon,
          'alamat_kontak': alamatKontak,
        }),
      );
      final decoded = _decodeResponse(response);
      if (decoded is! Map<String, dynamic>) {
        return {
          'success': false,
          'message': 'Respons server tidak valid (${response.statusCode}).',
        };
      }
      final body = decoded;
      if ((response.statusCode == 200 || response.statusCode == 201) &&
          body['status'] == true) {
        return {
          'success': true,
          'message': body['message'] ?? 'Registrasi berhasil. Silakan login.',
        };
      }
      String msg = body['message']?.toString() ?? 'Registrasi gagal.';
      if (body['errors'] is Map && (body['errors'] as Map).isNotEmpty) {
        msg = (body['errors'] as Map).values.first.toString();
      }
      return {'success': false, 'message': msg};
    } catch (e) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server CI4 ($e)',
      };
    }
  }

  static Future<void> logout() async {
    try {
      await http.post(
        Uri.parse('$baseUrl/auth/logout'),
        headers: await _headers(),
      );
    } catch (_) {}
    _token = null;
    currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_role');
  }

  static dynamic _decodeResponse(http.Response res) {
    if (res.body.isEmpty) {
      return {
        'status': res.statusCode >= 200 && res.statusCode < 300,
        'message': 'Empty response (${res.statusCode})',
      };
    }
    try {
      return jsonDecode(res.body);
    } catch (_) {
      return {
        'status': false,
        'message': 'Respons server tidak valid (${res.statusCode})',
      };
    }
  }

  static Future<dynamic> get(String endpoint) async {
    final res = await http.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: await _headers(),
    );
    return _decodeResponse(res);
  }

  static Future<dynamic> post(
      String endpoint, Map<String, dynamic> payload) async {
    final res = await http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: await _headers(),
      body: jsonEncode(payload),
    );
    return _decodeResponse(res);
  }

  static Future<dynamic> put(
      String endpoint, Map<String, dynamic> payload) async {
    final res = await http.put(
      Uri.parse('$baseUrl$endpoint'),
      headers: await _headers(),
      body: jsonEncode(payload),
    );
    return _decodeResponse(res);
  }

  static Future<dynamic> delete(String endpoint) async {
    final res = await http.delete(
      Uri.parse('$baseUrl$endpoint'),
      headers: await _headers(),
    );
    return _decodeResponse(res);
  }
}
