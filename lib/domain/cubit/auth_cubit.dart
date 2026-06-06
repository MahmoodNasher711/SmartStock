import 'package:bloc/bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  AuthCubit({FirebaseAuth? firebaseAuth, GoogleSignIn? googleSignIn})
      : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn(),
        super(AuthInitial());

  Future<void> checkAuthStatus() async {
    final user = _firebaseAuth.currentUser;
    if (user != null) {
      await user.reload(); // Refresh token and verification status
      final updatedUser = _firebaseAuth.currentUser;
      if (updatedUser != null && updatedUser.emailVerified) {
        emit(AuthAuthenticated(updatedUser));
      } else if (updatedUser != null && !updatedUser.emailVerified) {
        emit(AuthUnverified(updatedUser));
      } else {
        emit(AuthUnauthenticated());
      }
    } else {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> signUpWithEmail(String email, String password) async {
    emit(AuthLoading());
    try {
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      final user = userCredential.user;
      if (user != null) {
        await user.sendEmailVerification();
        emit(AuthUnverified(user));
      } else {
        emit(AuthError('errorUnknown'));
      }
    } on FirebaseAuthException catch (e) {
      emit(AuthError(_mapExceptionCode(e.code), message: e.message));
    } catch (e) {
      emit(AuthError('errorUnknown', message: e.toString()));
    }
  }

  Future<void> loginWithEmail(String email, String password) async {
    emit(AuthLoading());
    try {
      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      final user = userCredential.user;
      if (user != null) {
        if (user.emailVerified) {
          emit(AuthAuthenticated(user));
        } else {
          emit(AuthUnverified(user));
        }
      } else {
        emit(AuthError('errorUnknown'));
      }
    } on FirebaseAuthException catch (e) {
      emit(AuthError(_mapExceptionCode(e.code), message: e.message));
    } catch (e) {
      emit(AuthError('errorUnknown', message: e.toString()));
    }
  }

  Future<void> signInWithGoogle() async {
    emit(AuthLoading());
    try {
      final GoogleSignInAccount? googleSignInAccount = await _googleSignIn.signIn();
      if (googleSignInAccount == null) {
        emit(AuthUnauthenticated()); // Canceled by user
        return;
      }

      final GoogleSignInAuthentication googleAuth = await googleSignInAccount.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
        accessToken: googleAuth.accessToken,
      );

      final userCredential = await _firebaseAuth.signInWithCredential(credential);
      final user = userCredential.user;

      if (user != null) {
        // Google accounts are considered verified
        emit(AuthAuthenticated(user));
      } else {
        emit(AuthError('errorUnknown'));
      }
    } on FirebaseAuthException catch (e) {
      emit(AuthError(_mapExceptionCode(e.code), message: e.message));
    } catch (e) {
      emit(AuthError('errorUnknown', message: e.toString()));
    }
  }

  Future<void> signOut() async {
    emit(AuthLoading());
    try {
      await _firebaseAuth.signOut();
      await _googleSignIn.signOut();
      emit(AuthUnauthenticated());
    } catch (e) {
      emit(AuthError('errorUnknown', message: e.toString()));
    }
  }

  Future<void> sendVerificationEmail() async {
    final user = _firebaseAuth.currentUser;
    if (user != null && !user.emailVerified) {
      try {
        await user.sendEmailVerification();
      } on FirebaseAuthException catch (e) {
        if (e.code == 'too-many-requests') {
           emit(AuthError('errorTooManyRequests'));
        }
      }
    }
  }

  Future<void> checkEmailVerified() async {
    emit(AuthLoading());
    try {
      final user = _firebaseAuth.currentUser;
      if (user != null) {
        await user.reload(); // Force refresh from Firebase
        if (_firebaseAuth.currentUser?.emailVerified == true) {
          emit(AuthAuthenticated(_firebaseAuth.currentUser!));
        } else {
          emit(AuthUnverified(_firebaseAuth.currentUser!));
        }
      } else {
        emit(AuthUnauthenticated());
      }
    } catch (e) {
      emit(AuthError('errorUnknown', message: e.toString()));
    }
  }

  String _mapExceptionCode(String firebaseCode) {
    switch (firebaseCode) {
      case 'user-not-found':
        return 'errorUserNotFound';
      case 'wrong-password':
        return 'errorWrongPassword';
      case 'invalid-email':
      case 'invalid-credential':
        return 'errorInvalidEmail';
      case 'weak-password':
        return 'errorWeakPassword';
      case 'email-already-in-use':
        return 'errorEmailInUse';
      case 'network-request-failed':
        return 'errorNetworkRequestFailed';
      case 'too-many-requests':
        return 'errorTooManyRequests';
      default:
        return 'errorUnknown';
    }
  }
}
