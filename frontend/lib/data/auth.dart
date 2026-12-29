import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Lokalna demo prijava: jedan račun po uređaju. Nije zamjena za server.
class Auth {
  static String _hash(String s) => sha256.convert(utf8.encode(s)).toString();

  static Future<bool> prijavljen() async =>
      (await SharedPreferences.getInstance()).getBool('prijavljen') ?? false;

  static Future<String?> registruj(String email, String lozinka) async {
    final p = await SharedPreferences.getInstance();
    if (p.containsKey('email')) return 'Račun već postoji. Prijavite se.';
    await p.setString('email', email);
    await p.setString('lozinka', _hash(lozinka));
    await p.setBool('prijavljen', true);
    return null;
  }

  static Future<String?> prijavi(String email, String lozinka) async {
    final p = await SharedPreferences.getInstance();
    if (p.getString('email') != email ||
        p.getString('lozinka') != _hash(lozinka)) {
      return 'Pogrešan email ili lozinka.';
    }
    await p.setBool('prijavljen', true);
    return null;
  }

  static Future<void> odjavi() async =>
      (await SharedPreferences.getInstance()).setBool('prijavljen', false);
}
