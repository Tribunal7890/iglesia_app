import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Envuelve el flujo de Google Sign-In + Firebase Auth.
///
/// Usa la API de `google_sign_in` 7.x (rediseñada respecto a versiones
/// anteriores: `GoogleSignIn.instance`, `.authenticate()`, en vez de la
/// vieja `GoogleSignIn().signIn()`). Solo se pide el ID token (identidad)
/// para iniciar sesion en Firebase -- no se solicitan scopes/access
/// token adicionales, porque esta app no necesita llamar otras APIs de
/// Google en nombre del usuario, solo saber quien es.
class AuthService {
  AuthService(this._firebaseAuth);

  final FirebaseAuth _firebaseAuth;

  /// Debe llamarse una vez al iniciar la app (en `main()`), antes de
  /// usar `signInWithGoogle()`. Ver comentario en `main.dart`.
  static Future<void> ensureGoogleSignInInitialized() {
    return GoogleSignIn.instance.initialize();
  }

  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  User? get currentUser => _firebaseAuth.currentUser;

  /// Lanza el flujo de Google Sign-In y luego inicia sesion en Firebase
  /// con esa identidad. Devuelve `null` si el usuario cancela el
  /// selector de cuentas (no se trata como error).
  Future<UserCredential?> signInWithGoogle() async {
    final GoogleSignInAccount googleUser;
    try {
      googleUser = await GoogleSignIn.instance.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }

    final idToken = googleUser.authentication.idToken;
    final credential = GoogleAuthProvider.credential(idToken: idToken);

    return _firebaseAuth.signInWithCredential(credential);
  }

  Future<void> signOut() async {
    await GoogleSignIn.instance.signOut();
    await _firebaseAuth.signOut();
  }
}
