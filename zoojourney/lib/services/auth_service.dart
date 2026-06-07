// import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  static Future<User?> signInWithGoogle() async {
    try {
      // 1. Gunakan instance singleton
      final googleSignIn = GoogleSignIn.instance;

      // 2. Wajib initialize() di versi 7+ (Masukkan Client ID di sini)
      await googleSignIn.initialize(
        clientId:
            '1094071490947-aackglmt88uulnihbip55evf98gs6mnn.apps.googleusercontent.com',
      );

      // 3. Gunakan authenticate() sebagai pengganti signIn()
      final GoogleSignInAccount? googleUser = await googleSignIn.authenticate();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // 4. Minta izin akses (Authorization) secara terpisah untuk mendapatkan accessToken
      final clientAuth = await googleUser.authorizationClient.authorizeScopes([
        'email',
        'profile',
      ]);

      if (googleAuth.idToken == null) {
        print('Token null! idToken tidak ada');
        return null;
      }

      // 5. Gabungkan token dari 2 sumber yang berbeda
      final credential = GoogleAuthProvider.credential(
        accessToken: clientAuth.accessToken, // Sekarang diambil dari clientAuth
        idToken: googleAuth.idToken, // Tetap diambil dari googleAuth
      );

      final UserCredential userCredential = await FirebaseAuth.instance
          .signInWithCredential(credential);

      // Ambil objek user-nya
      final User? user = userCredential.user;

      if (user != null) {
        // mengecek sudah pernah login atau belum
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        // kalau dokumen nya belum ada buat baru
        if (!userDoc.exists) {
          await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .set({
                'username': user.displayName ?? 'Google user',
                'email': user.email ?? '',
                'createdAt': Timestamp.now(),
              });
        }
      }
      return user;
    } catch (e) {
      print('Google Sign In Error : $e');
      return null;
    }
  }
}
