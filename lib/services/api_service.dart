import 'dart:convert';
import 'package:http/http.dart' as http;

const String API = "https://sherill-transitional-conception.ngrok-free.dev";

class ApiService {
  Future<dynamic> request(
    String path, {
    String method = "GET",
    dynamic body,
    Map<String, String>? headers,
  }) async {
    final url = Uri.parse(API + path);

    final requestHeaders = {
      "Content-Type": "application/json",
      "ngrok-skip-browser-warning": "true", // 🔥 INI KUNCI UTAMA
      if (headers != null) ...headers,
    };

    late http.Response res;

    if (method.toUpperCase() == "GET") {
      res = await http.get(url, headers: requestHeaders);
    } else if (method.toUpperCase() == "POST") {
      res = await http.post(
        url,
        headers: requestHeaders,
        body: jsonEncode(body),
      );
    } else {
      throw Exception("Method $method not supported");
    }

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception(res.body.isNotEmpty ? res.body : "API Error");
    }

    return jsonDecode(res.body);
  }

  Future<dynamic> getStatus() => request("/status");
  Future<dynamic> getMonitoring() => request("/monitoring");
  Future<dynamic> getFeeding() => request("/feeding/log");
  Future<dynamic> getJadwal() => request("/jadwal");
}
