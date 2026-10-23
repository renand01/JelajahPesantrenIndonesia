import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/provinsi.dart';
import '../models/kabupaten.dart';
import '../models/pesantren.dart';

class ApiService {
  static const String baseUrl = 'https://api-pesantren-indonesia.vercel.app';

  static Future<List<Provinsi>> fetchProvinsi() async {
    final response = await http.get(Uri.parse('$baseUrl/provinsi.json'));
    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.map((json) => Provinsi.fromJson(json)).toList();
    } else {
      throw Exception('Gagal memuat data provinsi');
    }
  }

  static Future<List<Kabupaten>> fetchKabupaten(String idProvinsi) async {
    final response = await http.get(Uri.parse('$baseUrl/kabupaten/$idProvinsi.json'));
    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.map((json) => Kabupaten.fromJson(json)).toList();
    } else {
      throw Exception('Gagal memuat data kabupaten/kota');
    }
  }

  static Future<List<Pesantren>> fetchPesantren(String idKabKota) async {
    final response = await http.get(Uri.parse('$baseUrl/pesantren/$idKabKota.json'));
    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.map((json) => Pesantren.fromJson(json)).toList();
    } else {
      throw Exception('Gagal memuat data pesantren');
    }
  }
}