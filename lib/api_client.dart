import 'dart:convert';

import 'package:crud_api_sample/main.dart';
import 'package:http/http.dart' as http;

class ApiClient {
  late String apiUrl;
  String? token;

  ApiClient(this.apiUrl) {
    _init();
  }

  void _init() async {
    print("ApiClient terinisialisasi");
  }

  void setToken(String newToken) {
    token = newToken;
  }

  void clearToken() {
    token = null;
  }

  Future<void> createItem(Map<String, String> requests) async {
    try {
      var postUri = Uri.parse("$apiUrl/create");
      var request = http.MultipartRequest("POST", postUri);

      requests.forEach((key, value) {
        request.fields[key] = value;
      });

      await request.send();
    } catch (e) {
      //
    }
  }

  Future<void> updateItem(Map<String, String> requests, String key) async {
    try {
      var postUri = Uri.parse("$apiUrl/update/$key");
      var request = http.MultipartRequest("POST", postUri);

      requests.forEach((key, value) {
        request.fields[key] = value;
      });
      
      await request.send();
    } catch (e) {
      //
    }
  }

  Future<List<dynamic>?> getItem(String key) async {
    try {
      final response = await http.get(Uri.parse("$apiUrl/get/$key"));

      if (response.statusCode == 200) {
        List<dynamic> body = jsonDecode(response.body);
        return body;
      } else {
        return null;
      }
    } catch (e) {
      //
    }
    return null;
  }

  Future<List<Data>?> getAll() async {
    try {
      final response = await http.get(Uri.parse("$apiUrl/wahana"));

      if (response.statusCode == 200) {
        List<Data> returnData = <Data>[];
        Map<String, dynamic> jsonResponse = await jsonDecode(response.body);
        List<dynamic> dataList = jsonResponse['data'];
        for (var value in dataList) {
          var data = Data(value['id'].toString(), value);
          returnData.add(data);
        }
        return returnData;
      } else {
        return null;
      }
    } catch (e) {
      //
    }
    return null;
  }

  Future<Map<String, dynamic>?> registerPengunjung(Map<String, dynamic> body) async {
    try {
      final response = await http.post(
        Uri.parse("$apiUrl/pengunjung"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      //
    }
    return null;
  }

  Future<Map<String, dynamic>?> createTicket(Map<String, dynamic> body) async {
    try {
      final response = await http.post(
        Uri.parse("$apiUrl/tiket"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      //
    }
    return null;
  }

  Future<Map<String, dynamic>?> createTransaction(Map<String, dynamic> body) async {
    try {
      final response = await http.post(
        Uri.parse("$apiUrl/transaksi"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      //
    }
    return null;
  }

  Future<void> deleteItem(String key) async {
    try {
      var postUri = Uri.parse("$apiUrl/delete/$key");
      var request = http.MultipartRequest("DELETE", postUri);

      await request.send();
    } catch (e) {
      //
    }
  }

  Future<List<dynamic>?> getTicketsByPengunjung(int pengunjungId) async {
    try {
      final response = await http.get(Uri.parse("$apiUrl/tiket?pengunjung_id=$pengunjungId"));

      if (response.statusCode == 200) {
        Map<String, dynamic> jsonResponse = jsonDecode(response.body);
        List<dynamic>? dataList = jsonResponse['data'];
        return dataList;
      }
    } catch (e) {
      //
    }
    return null;
  }

  Future<Map<String, dynamic>?> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse("$apiUrl/login"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email,
          "password": password,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final jsonResponse = jsonDecode(response.body);
        if (jsonResponse['success'] == true && jsonResponse['data'] != null) {
          final token = jsonResponse['data']['token'];
          setToken(token);
          return jsonResponse;
        }
      }
    } catch (e) {
      //
    }
    return null;
  }

  Future<Map<String, dynamic>?> me() async {
    try {
      if (token == null) {
        return null;
      }

      final response = await http.get(
        Uri.parse("$apiUrl/me"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      //
    }
    return null;
  }

  Future<Map<String, dynamic>?> logout() async {
    try {
      if (token == null) {
        return null;
      }

      final response = await http.post(
        Uri.parse("$apiUrl/logout"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        clearToken();
        return jsonDecode(response.body);
      }
    } catch (e) {
      //
    }
    return null;
  }

  Future<Map<String, dynamic>?> updateWahana(int wahanaId, Map<String, dynamic> body) async {
    try {
      if (token == null) {
        return null;
      }

      final response = await http.put(
        Uri.parse("$apiUrl/staff/wahana/$wahanaId"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      //
    }
    return null;
  }

  Future<Map<String, dynamic>?> deleteWahana(int wahanaId) async {
    try {
      if (token == null) {
        return null;
      }

      final response = await http.delete(
        Uri.parse("$apiUrl/staff/wahana/$wahanaId"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      //
    }
    return null;
  }
}
