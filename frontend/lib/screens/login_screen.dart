import 'package:flutter/material.dart';
import '../data/auth.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _State();
}

class _State extends State<LoginScreen> {
  final _email = TextEditingController();
  final _lozinka = TextEditingController();
  var _registracija = false;

  @override
  void dispose() {
    _email.dispose();
    _lozinka.dispose();
    super.dispose();
  }

  Future<void> _potvrdi() async {
    final email = _email.text.trim().toLowerCase();
    final lozinka = _lozinka.text;
    final greska = !email.contains('@') || lozinka.length < 6
        ? 'Unesite ispravan email i lozinku od najmanje 6 znakova.'
        : _registracija
            ? await Auth.registruj(email, lozinka)
            : await Auth.prijavi(email, lozinka);
    if (!mounted) return;
    if (greska != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(greska)));
      return;
    }
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const HomeScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final akcija = _registracija ? 'Registruj se' : 'Prijavi se';
    return Scaffold(
      appBar: AppBar(title: const Text('Planinar.BA')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email')),
          TextField(
              controller: _lozinka,
              obscureText: true,
              onSubmitted: (_) => _potvrdi(),
              decoration: const InputDecoration(labelText: 'Lozinka')),
          const SizedBox(height: 24),
          FilledButton(onPressed: _potvrdi, child: Text(akcija)),
          TextButton(
              onPressed: () => setState(() => _registracija = !_registracija),
              child: Text(_registracija
                  ? 'Već imate račun? Prijavite se'
                  : 'Nemate račun? Registrujte se')),
        ],
      ),
    );
  }
}
