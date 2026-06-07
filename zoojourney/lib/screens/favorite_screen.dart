import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:zoojourney/models/post.dart';
import 'package:zoojourney/services/post_service.dart';
import 'package:zoojourney/widgets/post_list_item.dart';

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'Moment Favorite',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        // backgroundColor: Colors.green.shade700,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: StreamBuilder<List<Post>>(
        // Memanggil fungsi (daftar postingan yang disukai) di servoce
        stream: PostService.getFavoritePostList(currentUserId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.green),
            );
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final favPost = snapshot.data ?? [];

          if (favPost.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 60,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Belum ada Favorit',
                    style: TextStyle(fontSize: 18, color: Colors.grey.shade400),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Simpan momen hewan yang kamu sukai di sini!',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.only(top: 10, bottom: 20),
            itemCount: favPost.length,
            itemBuilder: (context, index) {
              final post = favPost[index];
              // cek owner agar tombol titik tiga tetap muncul
              final isOwner = post.userId == currentUserId;

              return PostListItem(isOwner: isOwner, post: post);
            },
          );
        },
      ),
    );
  }
}
