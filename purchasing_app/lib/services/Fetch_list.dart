// ignore: file_names
import 'dart:convert';
import 'package:http/http.dart' as http;

// ប្តូរ URL នេះបើ API របស់អ្នកប្រើ port/path ផ្សេង
const String baseUrl = 'http://127.0.0.1:8000/api';

Future<List<Map<String, dynamic>>> fetchList(String path) async {
  final res = await http.get(
    Uri.parse('$baseUrl/$path'),
    headers: {'Accept': 'application/json'},
  );
  if (res.statusCode != 200) throw Exception('Error ${res.statusCode}');
  final body = jsonDecode(res.body);
  final list = body is List ? body : (body['data'] as List);
  return list.map((e) => Map<String, dynamic>.from(e)).toList();
}

double toNum(dynamic v) => double.tryParse('$v') ?? 0;