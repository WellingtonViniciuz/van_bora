import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firestore_paths.dart';
import 'modo_teste.dart';

class AuthService {
  AuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore;

  final FirebaseAuth _auth;
  final FirebaseFirestore? _firestore;

  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  static const _dominioEmail = 'vanbora.com.br';

  String? get currentUid => _auth.currentUser?.uid;

  Future<String> signIn({required String usuario, required String senha}) async {
    if (ModoTeste.credenciaisValidas(usuario, senha)) {
      return ModoTeste.uid;
    }
    final login = usuario.trim().toLowerCase();
    final pass = senha.trim();

    // 1. Tenta autenticar pelas credenciais criadas pelo Admin no Firestore
    try {
      final snap = await _db
          .collection(FirestorePaths.motoristas)
          .where('usuario', isEqualTo: login)
          .limit(1)
          .get();
      if (snap.docs.isNotEmpty) {
        final doc = snap.docs.first;
        final data = doc.data();
        final senhaCadastrada = (data['senha'] as String? ?? '').trim();
        if (senhaCadastrada.isNotEmpty && senhaCadastrada == pass) {
          return doc.id;
        }
      }
    } catch (_) {}

    // 2. Fallback para Firebase Auth tradicional
    final email = login.contains('@') ? login : '$login@$_dominioEmail';
    final credential = await _auth.signInWithEmailAndPassword(email: email, password: pass);
    return credential.user!.uid;
  }

  Future<void> signOut() => _auth.signOut();

  static String mensagemDeErro(Object erro) {
    if (erro is FirebaseAuthException) {
      switch (erro.code) {
        case 'invalid-credential':
        case 'wrong-password':
        case 'user-not-found':
        case 'invalid-email':
          return 'Usuário ou senha incorretos.';
        case 'user-disabled':
          return 'Este acesso foi desativado. Fale com o gestor.';
        case 'too-many-requests':
          return 'Muitas tentativas. Aguarde alguns minutos.';
        case 'network-request-failed':
          return 'Sem conexão. Verifique a internet e tente de novo.';
      }
    }
    return 'Não foi possível entrar. Tente novamente.';
  }
}
