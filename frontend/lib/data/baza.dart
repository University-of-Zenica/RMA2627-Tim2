import 'dart:convert';
import 'package:http/http.dart' as http;

/// Zajednička baza (Supabase). Dok su polja prazna, aplikacija radi lokalno.
class Baza {
  // Project URL, npr. https://abcd.supabase.co (bez kose crte na kraju).
  static const url = '';
  // Samo "publishable" (ili stari "anon") ključ. Nikad secret/service_role.
  static const kljuc = '';

  static bool get ukljucena => url.isNotEmpty && kljuc.isNotEmpty;

  static Future<List<dynamic>> citaj(String tabela, Map<String, String> upit) async {
    final r = await http
        .get(Uri.parse('$url/rest/v1/$tabela').replace(queryParameters: upit),
            headers: {'apikey': kljuc})
        .timeout(const Duration(seconds: 8));
    if (r.statusCode != 200) throw Exception('${r.statusCode} ${r.body}');
    return jsonDecode(utf8.decode(r.bodyBytes)) as List<dynamic>;
  }

  static Future<void> dodaj(String tabela, Map<String, dynamic> red) async {
    final r = await http
        .post(Uri.parse('$url/rest/v1/$tabela'),
            headers: {'apikey': kljuc, 'Content-Type': 'application/json'},
            body: jsonEncode(red))
        .timeout(const Duration(seconds: 8));
    if (r.statusCode != 201) throw Exception('${r.statusCode} ${r.body}');
  }
}
