import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:zoojourney/screens/main_screen.dart';
import 'package:zoojourney/services/auth_service.dart';

class SigninScreen extends StatefulWidget {
  const SigninScreen({super.key});

  @override
  State<SigninScreen> createState() => _SigninScreenState();
}

class _SigninScreenState extends State<SigninScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool remeberMe = false;
  String _errorMessage = '';

  // Fungsi SignIn Jika pake Firebase
  void _signin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage = 'Email dan Password tidak boleh Kosong';
      });
      return;
    }
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => MainScreen()),
        (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      setState(() {
        if (e.code == 'user-not-found') {
          _errorMessage = 'Akun Tidak ditemukan';
        } else if (e.code == 'wrong-password') {
          _errorMessage = 'Password Salah';
        } else {
          _errorMessage = 'Login Gagal';
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // cara agar saat kita klik di luar form cursor hilang atau unfocus
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        // backgroundColor: Colors.white,
        // resizeToAvoidBottomInset: false,
        // backgroundColor: Colors.white,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(25.0),
              child: Container(
                padding: EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  // color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),

                child: Form(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Center(
                        child: Image.asset(
                          'assets/image_logo6.png',
                          height: 130,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Membuat Teks Login
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Log In Untuk Melanjutkan',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.green.shade600,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Form UserName
                      TextFormField(
                        controller: _emailController,
                        // Mengubah Warna Cursor saat form di klik
                        cursorColor: Colors.green.shade600,
                        decoration: InputDecoration(
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.green)
                          ),
                          hintText: 'Email',
                          hintStyle: TextStyle(color: Colors.grey),
                          // Memmbuat label Text tidak berubah saat form diklik
                          labelStyle: TextStyle(color: Colors.grey),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),

                          // ubah Warna form ketika di klik
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: Colors.green.shade600,
                              width: 2,
                            ),
                          ),

                          // Membuat warna form menjadi biru
                          // enabledBorder: OutlineInputBorder(
                          //   borderRadius: BorderRadius.circular(10),
                          //   borderSide: BorderSide(color: Colors.green.shade600),
                          // ),
                          prefixIcon: Icon(
                            Icons.mail_outline,
                            color: Colors.grey,
                          ),
                        ),
                      ),

                      const SizedBox(height: 25),

                      // Form Password
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        cursorColor: Colors.green.shade600,
                        decoration: InputDecoration(
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: Colors.green
                            )
                          ),
                          hintText: 'Password',
                          hintStyle: TextStyle(color: Colors.grey),
                          errorText: _errorMessage.isNotEmpty
                              ? _errorMessage
                              : null,
                          labelStyle: TextStyle(color: Colors.grey),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: Colors.green.shade600,
                              width: 2,
                            ),
                          ),
                          prefixIcon: Icon(
                            Icons.lock_outline,
                            color: Colors.grey,
                          ),

                          // Tambahkan Icon Mata
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      Row(
                        children: [
                          Checkbox(
                            value: remeberMe,
                            activeColor: Colors.blue,
                            onChanged: (value) {
                              setState(() {
                                remeberMe = value!;
                              });
                            },
                          ),
                          Text(
                            'Remember Me',
                            style: TextStyle(
                              fontSize: 16,
                              // color: Colors.black87,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 22),

                      // Tombol Login
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _signin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade600,
                            padding: EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: Text(
                            'Sing In',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      Center(
                        child: Text(
                          'Or',
                          style: TextStyle(
                            fontSize: 16,
                            // color: Colors.black54
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () async {
                            final user = await AuthService.signInWithGoogle();
                            if (user != null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Login Berhasil')),
                              );

                              // Arahkan ke halaman Home
                              Navigator.pushReplacementNamed(
                                context,
                                '/mainScreen',
                              );
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            side: BorderSide(color: Colors.grey),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset('assets/logo-google.png', height: 24),
                              SizedBox(width: 10),
                              Text(
                                'Sign In With Google',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 28),

                      RichText(
                        text: TextSpan(
                          text: 'Forgot Password?',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.blue.shade700,
                          ),
                          recognizer: TapGestureRecognizer()..onTap = () {},
                        ),
                      ),

                      const SizedBox(height: 22),

                      // Tombol Register
                      Text.rich(
                        TextSpan(
                          text: "Don't have a account? ",
                          style: TextStyle(
                            fontSize: 16,
                            // color: Colors.black87
                          ),
                          children: <TextSpan>[
                            TextSpan(
                              text: 'Sign Up',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.blue.shade700,
                                decoration: TextDecoration.underline,
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  Navigator.pushNamed(context, '/signUp');
                                },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 8.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
