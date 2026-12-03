// ignore: file_names
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';

Future<List<Map<String, dynamic>>> fetchList(String path) async {
  final res = await http
      .get(
        Uri.parse('${ApiService.baseUrl}/$path'),
        headers: {'Accept': 'application/json'},
      )
      .timeout(const Duration(seconds: 15));

  if (res.statusCode != 200) throw Exception('Error ${res.statusCode}');

  final body = jsonDecode(res.body);
  final list = body is List ? body : (body['data'] as List);
  return list.map((e) => Map<String, dynamic>.from(e)).toList();
}

double toNum(dynamic v) => double.tryParse('$v') ?? 0;