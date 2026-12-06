
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cliente.dart';

class AuthService {
  static const String _chaveClientes = 'clientes';
  static const String _chaveSessao = 'sessao_email';

  static Future<List<Map<String, dynamic>>> _lerClientes() async {
    final prefs = await SharedPreferences.getInstance();
    final dados = prefs.getString(_chaveClientes);

    if (dados == null) return [];

    final lista = jsonDecode(dados) as List;
    return lista.cast<Map<String, dynamic>>();
  }

  static Future<Cliente?> recuperarSessao() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_chaveSessao);

    if (email == null) return null;

    final clientes = await _lerClientes();

    for (final dados in clientes) {
      if (dados['email'] == email) {
        return Cliente.fromJson(dados);
      }
    }

    await prefs.remove(_chaveSessao);
    return null;
  }

  static String _gerarHash(String senha, String salt) {
    return sha256.convert(utf8.encode('$salt:$senha')).toString();
  }

  static Future<String?> cadastrar({
    required String nome,
    required String telefone,
    required String email,
    required String senha,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final clientes = await _lerClientes();
    final emailNormalizado = email.trim().toLowerCase();

    final existe = clientes.any(
      (cliente) => cliente['email'] == emailNormalizado,
    );

    if (existe) {
      return 'Este e-mail já está cadastrado.';
    }

    final salt = List<int>.generate(
      16,
      (_) => Random.secure().nextInt(256),
    );

    final saltTexto = base64Encode(salt);

    clientes.add({
      'nome': nome.trim(),
      'telefone': telefone.trim(),
      'email': emailNormalizado,
      'salt': saltTexto,
      'senhaHash': _gerarHash(senha, saltTexto),
    });

    await prefs.setString(_chaveClientes, jsonEncode(clientes));
    await prefs.setString(_chaveSessao, emailNormalizado);

    return null;
  }

  static Future<Cliente?> entrar({
    required String email,
    required String senha,
  }) async {
    final emailNormalizado = email.trim().toLowerCase();
    final clientes = await _lerClientes();

    for (final dados in clientes) {
      if (dados['email'] == emailNormalizado) {
        final hash = _gerarHash(senha, dados['salt']);

        if (hash == dados['senhaHash']) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_chaveSessao, emailNormalizado);
          return Cliente.fromJson(dados);
        }

        return null;
      }
    }

    return null;
  }

  static Future<void> sair() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_chaveSessao);
  }
}
