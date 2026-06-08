import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:zoojourney/screens/add_post_screen.dart';
import 'package:zoojourney/screens/profile_screen.dart';
import 'package:zoojourney/services/post_service.dart';
import 'package:zoojourney/widgets/post_list_item.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _userName = 'Explorer';
  bool _isAdmin = false;

  // variabel untuk pencarian
  final TextEditingController _searchController = TextEditingController();
  final ValueNotifier<String> _searchQuery = ValueNotifier<String>('');

  // digunakan agar menyimpan stream dari firestore supaya tidak dibuat ulang ataudata nya tidak loading ulang
  late final Stream _postStream;

  List<dynamic> _cachePosts = [];

  // menyimpan hasil filter search
  late final ValueNotifier<List<dynamic>> _filteredPosts;

  // dispose untuk pencarian
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _fetchUserName();
    // tambahkan ini juga di initState setelah membuat late final Stream _postStream;
    _postStream = PostService.getPostList();

    _filteredPosts = ValueNotifier<List<dynamic>>([]);
  }

  Future<void> _fetchUserName() async {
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
            _userName =
                (data['username'] as String?) ??
                user.displayName ??
                'ZooExplorer';

            // Cek Role admin
            _isAdmin = (data['role'] == 'admin');
          });
        } else {
          setState(() {
            _userName = user.displayName ?? 'ZooExplorer';
          });
        }
      }
    } catch (e) {
      debugPrint('Error mengambil data username: $e');
    }
  }

  // fungsi warna background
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

  Color getAvatarColor(String name) {
    final colors = [
      Colors.green,
      Colors.blue,
      Colors.orange,
      Colors.purple,
      Colors.red,
    ];
    if (name.isEmpty) return colors[0];
    return colors[name.length % colors.length];
  }

  // fungsi filtered seacrch
  void _filterPosts(String query) {
    final filtered = _cachePosts.where((post) {
      final namaHewan = (post.animalName ?? '').toLowerCase();
      final lokasi = (post.locationName ?? '').toLowerCase();
      final deskripsi = (post.description ?? '').toLowerCase();
      final kategori = (post.category ?? '').toLowerCase();

      final search = query.toLowerCase();

      return namaHewan.contains(search) ||
          lokasi.contains(search) ||
          deskripsi.contains(search) ||
          kategori.contains(search);
    }).toList();

    _filteredPosts.value = filtered;
  }

  @override
  Widget build(BuildContext context) {
    // fungsi untuk dark mode
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // final currentUser = FirebaseAuth.instance.currentUser;
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    // final displayName = currentUser?.displayName;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text(
            'ZooJourney',
            style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
          ),
          elevation: 0,
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ProfileScreen(),
                    ),
                  ).then((_) {
                    // 4. Update nama lagi saat akun di ganti
                    _fetchUserName();
                  });
                },

                child: Center(
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white,
                        width: 2,
                      ), // // Lingkaran putih sebagai border
                    ),
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: getAvatarColor(_userName),
                      child: Text(
                        getInitials(_userName),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),

        body: Column(
          children: [
            // search
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                cursorColor: Colors.green.shade600,
                controller: _searchController,
                onChanged: (value) {
                  _searchQuery.value = value;
                  _filterPosts(value);
                },
                style: TextStyle(
                  color: isDarkMode
                      ? Colors.grey.shade300
                      : Colors.grey.shade900,
                ),
                decoration: InputDecoration(
                  hintText: 'Cari Hewan, lokasi, atau kategori...',
                  hintStyle: TextStyle(
                    color: isDarkMode
                        ? Colors.grey.shade500
                        : Colors.grey.shade600,
                  ),
                  prefixIcon: Icon(Icons.search, color: Colors.grey.shade700),
                  suffixIcon: _searchQuery.value.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.grey),
                          onPressed: () {
                            _searchController.clear();
                            _searchQuery.value = '';
                            FocusScope.of(context).unfocus();
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: isDarkMode
                      ? Colors.grey.shade800
                      : Colors.grey.shade200,
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(color: Colors.green),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(
                      color: isDarkMode
                          ? Colors.grey.shade500
                          : Colors.grey.shade600,
                    ),
                  ),
                ),
              ),
            ),

            Expanded(
              child: StreamBuilder(
                // lalu panggil variabel nya disini
                stream: _postStream,
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    _cachePosts = snapshot.data!;
                  }

                  if (_searchQuery.value.isEmpty) {
                    _filteredPosts.value = _cachePosts;
                  }
                  // && !snapshot.hasData tambahkan ini supaya tidak loading ulang kalau data nya sudah ada
                  if (snapshot.connectionState == ConnectionState.waiting &&
                      _cachePosts.isEmpty) {
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.green),
                    );
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: Text('Terjadi Kesalahan: ${snapshot.error}'),
                    );
                  }

                  return ValueListenableBuilder(
                    valueListenable: _filteredPosts,
                    builder: (context, posts, child) {
                      if (posts.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _searchQuery.value.isEmpty
                                    ? Icons.search_off
                                    : Icons.pets_outlined,
                                size: 80,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _searchQuery.value.isEmpty
                                    ? 'Belum ada momen Perjalanan'
                                    : 'Pencarian tidak ditemukan',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 8),

                              Text(
                                _searchQuery.value.isNotEmpty
                                    ? 'Yuk, bagikan petualangan pertamamu!'
                                    : 'Coba cari kata kunci lain',
                                style: TextStyle(color: Colors.grey.shade500),
                              ),
                            ],
                          ),
                        );
                      }

                      return RefreshIndicator(
                        onRefresh: () async {},
                        child: ListView.builder(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: const EdgeInsets.only(bottom: 80),
                          itemCount: posts.length,
                          itemBuilder: (context, index) {
                            final post = posts[index];

                            final isRealOwner =
                                currentUserId != null &&
                                post.userId == currentUserId;

                            final canModerate = isRealOwner || _isAdmin;

                            return PostListItem(
                              key: ValueKey(post.id),
                              isOwner: canModerate,
                              post: post,
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),

        // tombol tambah
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => const AddPostScreen()),
            );
          },
          backgroundColor: Colors.green.shade600,
          foregroundColor: Colors.white,
          elevation: 4,
          icon: const Icon(Icons.add_a_photo_outlined),
          label: const Text(
            'Bagikan Moment',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
