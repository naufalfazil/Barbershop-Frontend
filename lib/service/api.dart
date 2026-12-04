import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http_parser/http_parser.dart';

class ApiService {
  // Alamat backend CukurIn yang berjalan di komputer lokal.
  static const String baseUrl = 'http://localhost:3000/api';

  // Nama kunci untuk menyimpan JWT.
  static const String _tokenKey = 'token';

  // Menyimpan token setelah login berhasil.
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  // Mengambil token yang tersimpan.
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // Menghapus token ketika logout.
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  // Menyiapkan header untuk setiap request.
  static Future<Map<String, String>> _headers() async {
    final token = await getToken();

    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  // Mengolah respons dari backend.
  static dynamic _handleResponse(http.Response response) {
  dynamic data;

    try {
      data = response.body.isNotEmpty
          ? jsonDecode(response.body)
          : null;
    } catch (e) {
      final bodyPreview = response.body.length > 500
          ? response.body.substring(0, 500)
          : response.body;

      throw Exception(
        'Respons backend bukan JSON. '
        'Status: ${response.statusCode}. '
        'Isi respons: $bodyPreview',
      );
    }

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return data;
    }

    final message = data is Map
        ? data['message'] ?? 'Terjadi kesalahan pada server'
        : 'Terjadi kesalahan pada server';

    throw Exception(message);
  }

  // Mengirim request GET.
  static Future<dynamic> get(String endpoint) async {
    final response = await http.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: await _headers(),
    );

    return _handleResponse(response);
  }

  // Mengirim request POST.
  static Future<dynamic> post(
    String endpoint, {
    required Map<String, dynamic> body,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: await _headers(),
      body: jsonEncode(body),
    );

    return _handleResponse(response);
  }

  // Mengirim request PUT.
  static Future<dynamic> put(
    String endpoint, {
    required Map<String, dynamic> body,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl$endpoint'),
      headers: await _headers(),
      body: jsonEncode(body),
    );

    return _handleResponse(response);
  }

  // Mengirim request PATCH.
  static Future<dynamic> patch(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    final response = await http.patch(
      Uri.parse('$baseUrl$endpoint'),
      headers: await _headers(),
      body: body == null ? null : jsonEncode(body),
    );

    return _handleResponse(response);
  }

  // Mengirim request DELETE.
  static Future<dynamic> delete(String endpoint) async {
    final response = await http.delete(
      Uri.parse('$baseUrl$endpoint'),
      headers: await _headers(),
    );

    return _handleResponse(response);
  }


  // Login pengguna.
  static Future<dynamic> login({
    required String email,
    required String password,
  }) async {
    final response = await post(
      '/auth/login',
      body: {
        'email': email,
        'password': password,
      },
    );

    // Simpan token jika login berhasil.
    if (response is Map && response['token'] != null) {
      await saveToken(response['token']);
    }

    return response;
  }

  static Future<dynamic> uploadPaymentProof({
    required int idBooking,
    required XFile image,
  }) async {
    final token = await getToken();

    final fileName = image.name.toLowerCase();

    MediaType contentType;

    if (fileName.endsWith('.jpg') || fileName.endsWith('.jpeg')) {
      contentType = MediaType('image', 'jpeg');
    } else if (fileName.endsWith('.png')) {
      contentType = MediaType('image', 'png');
    } else if (fileName.endsWith('.webp')) {
      contentType = MediaType('image', 'webp');
    } else {
      throw Exception('Format file harus JPG, PNG, atau WEBP.');
    }

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/payments/$idBooking'),
    );

    request.headers['Accept'] = 'application/json';

    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    request.files.add(
      http.MultipartFile.fromBytes(
        'buktiPembayaran',
        await image.readAsBytes(),
        filename: image.name,
        contentType: contentType,
      ),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    return _handleResponse(response);
  }

  static Future<dynamic> getQris() async {
    return await get('/payments/qris');
  }

  static Future<dynamic> getPendingPayments() async {
    return await get('/payments/pending');
  }

  static Future<dynamic> getPaymentById(int idPembayaran) async {
    return await get('/payments/$idPembayaran');
  }

  static Future<dynamic> verifyPayment({
      required int idPembayaran,
      required String keputusan,
      String? alasanPenolakan,
    }) async {
      final body = <String, dynamic>{
        'keputusan': keputusan,
      };

      if (alasanPenolakan != null) {
        body['alasanPenolakan'] = alasanPenolakan;
      }

      return await patch('/payments/$idPembayaran/verify', body: body);
    }

    static Future<dynamic> getAllBookings() async {
    return await get('/bookings');
  }

  static Future<dynamic> updateBookingStatus({
    required int idPemesanan,
    required String statusPemesanan,
  }) async {
    return await patch(
      '/bookings/$idPemesanan/status',
      body: {
        'statusPemesanan': statusPemesanan,
      },
    );
  }

  static Future<dynamic> getPaymentHistory() async {
    return await get('/payments/history');
  }

  static Future<dynamic> getCashierDashboard() async {
    return await get('/dashboard/kasir');
  }

  
}
