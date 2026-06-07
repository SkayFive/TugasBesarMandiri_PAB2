import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zoojourney/main.dart';
// import 'package:zoojourney/screens/favorite_screen.dart';
import 'package:zoojourney/screens/sign_in_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String userName = '';
  String email = '';
  // 1. Tambahkan variabel khusus untuk menangani indikator loading
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    getUserData();
  }

  // Ambil Data User dari Firebase
  Future<void> getUserData() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (doc.exists && doc.data() != null) {
          final data = doc.data()!;
          setState(() {
            // 2. Cast eksplisit ke 'String?' agar JS undefined dikonversi menjadi Dart null yang aman
            userName = (data['username'] as String?) ?? 'user';
            email = (data['email'] as String?) ?? '';
          });
        } else {
          setState(() {
            userName = user.displayName ?? 'Google user';
            email = user.email ?? '';
          });
        }
      }
    } catch (e) {
      debugPrint("Error mengambil data profil: $e");
    } finally {
      // 3. Matikan loading apa pun hasilnya (sukses/gagal)
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // Ambil Inisial Nama
  String getInitials(String? name) {
    if (name == null || name.trim().isEmpty) {
      return 'U';
    }

    List<String> words = name.trim().split(' ');

    if (words.length == 1) {
      return words[0][0].toUpperCase();
    }
    return (words[0][0] + words[1][0].toUpperCase());
  }

  // Warna Avatar
  Color getAvatarColor(String name) {
    final colors = [
      Colors.green,
      Colors.blue,
      Colors.orange,
      Colors.purple,
      Colors.red,
    ];
    // Cegah crash jika string kosong
    if (name.isEmpty) return colors[0];
    return colors[name.length % colors.length];
  }

  // void logout() async {
  //   await FirebaseAuth.instance.signOut();
  //   Navigator.pushReplacementNamed(context, '/signIn');
  // }

  // pop up Logout
  Future<void> signOut() async {
    // konfirmasi sebelum logout
    final confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Keluar'),
        content: const Text('Akhiri perjalananmu hari ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Batal',),
          ),

          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await FirebaseAuth.instance.signOut();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const SigninScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'User Profile',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        // backgroundColor: Colors.green.shade600,
      ),
      // Gunakan SingleChildScrollView agar layar bisa di-scroll jika menu panjang
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.green,))
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 30,
                ),
                child: Column(
                  // Ubah mainAxisAlignment menjadi start agar item dimulai dari atas
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    // --- BAGIAN PROFIL ---
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: getAvatarColor(userName),
                      child: Text(
                        getInitials(userName),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Nama
                    Text(
                      userName,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Email
                    Text(
                      email,
                      style: const TextStyle(color: Colors.grey, fontSize: 16),
                    ),

                    const SizedBox(height: 40), // Jarak antara profil dan menu
                    // --- BAGIAN MENU PENGATURAN ---
                    const Divider(),

                    // Menu like
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.favorite, color: Colors.red),
                      ),
                      title: const Text('Momen Favorite Anda'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        // navigasi ke favorite screen
                        Navigator.pushReplacementNamed(
                          context,
                          '/mainScreen',
                        );
                      },
                    ),

                    // Menu Ubah Password
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.lock_outline,
                          color: Colors.blue,
                        ),
                      ),
                      title: const Text('Ubah Password'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        // TODO: Navigasi ke halaman ubah password
                      },
                    ),

                    // Menu Mode Gelap
                    ValueListenableBuilder<ThemeMode>(
                      valueListenable: themeNotifier,
                      builder: (context, currentMode, child) {
                        final isDarkMode = currentMode == ThemeMode.dark;

                        return ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isDarkMode
                                  ? Colors.yellow.withOpacity(0.2)
                                  : Colors.purple.withOpacity(0.1),

                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isDarkMode
                                  ? Icons.dark_mode
                                  : Icons.dark_mode_outlined,
                              color: isDarkMode ? Colors.yellow : Colors.purple,
                            ),
                          ),
                          title: const Text('Mode Gelap'),
                          trailing: Switch(
                            value: isDarkMode,
                            activeColor: Colors.green.shade600,
                            onChanged: (value) async {
                              // 1. Ubah tema aplikasi secara langsung
                              themeNotifier.value = value
                                  ? ThemeMode.dark
                                  : ThemeMode.light;

                              // 2. Simpan pilihan ke SharedPreferences
                              final prefs =
                                  await SharedPreferences.getInstance();
                              await prefs.setBool('isDark', value);
                            },
                          ),
                        );
                      },
                    ),

                    // Menu Bantuan / Lainnya
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.help_outline,
                          color: Colors.orange,
                        ),
                      ),
                      title: const Text('Bantuan & Dukungan'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        // TODO: Navigasi ke halaman bantuan
                      },
                    ),

                    const Divider(),
                    const SizedBox(height: 30),

                    // --- TOMBOL LOGOUT ---
                    SizedBox(
                      width: double.infinity, // Buat tombol memanjang penuh
                      child: ElevatedButton(
                        onPressed: signOut,
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              Colors.red.shade50, // Latar belakang merah pudar
                          foregroundColor: Colors.red, // Warna teks merah
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          elevation:
                              0, // Hilangkan bayangan agar terlihat modern
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                            side: const BorderSide(
                              color: Colors.red,
                              width: 1,
                            ), // Garis pinggir merah
                          ),
                        ),
                        child: const Text(
                          'Log Out',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
