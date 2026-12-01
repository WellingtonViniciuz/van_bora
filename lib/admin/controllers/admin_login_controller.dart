import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../../motorista/services/firestore_paths.dart';

class AdminLoginController extends ChangeNotifier {
  AdminLoginController({FirebaseFirestore? firestore})
      : _firestore = firestore;

  final FirebaseFirestore? _firestore;
  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  bool _loading = false;
  bool _obscure = true;
  String? _error;

  bool get loading => _loading;
  bool get obscure => _obscure;
  String? get error => _error;

  void toggleObscure() {
    _obscure = !_obscure;
    notifyListeners();
  }

  void clearError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }

  Future<bool> signIn({required String usuario, required String senha}) async {
    if (_loading) return false;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final login = usuario.trim().toLowerCase();
      final pass = senha.trim();

      // 1. Consulta a collection 'admins' no Cloud Firestore
      final snap = await _db
          .collection(FirestorePaths.admins)
          .where('usuario', isEqualTo: login)
          .limit(1)
          .get();

      if (snap.docs.isNotEmpty) {
        final data = snap.docs.first.data();
        final senhaCadastrada = (data['senha'] as String? ?? '').trim();
        if (senhaCadastrada.isNotEmpty && senhaCadastrada == pass) {
          return true;
        }
      }

      // 2. Fallback de emergência para desenvolvimento
      if (login == 'admin' && pass == 'admin123') {
        return true;
      }

      _error = 'Usuário ou senha de administrador incorretos.';
      return false;
    } catch (erro) {
      _error = 'Não foi possível entrar. Verifique a conexão com a internet.';
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
