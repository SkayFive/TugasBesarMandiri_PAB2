import 'dart:convert';

// digunakan untuk menyimpan hasil decode image base64 ke Uint8List
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:zoojourney/models/post.dart';
import 'package:zoojourney/screens/detail_screen.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zoojourney/services/post_service.dart';

class PostListItem extends StatefulWidget {
  final Post post;
  final bool isOwner;

  const PostListItem({super.key, required this.isOwner, required this.post});

  @override
  State<PostListItem> createState() => _PostListItemState();
}

class _PostListItemState extends State<PostListItem> {
  // digunakan untuk menyimpan image yang sudah di decode
  // agar gambar tidak decode ulang saat widget rebuild
  Uint8List? imageBytes;

  @override
  void initState() {
    super.initState();

    // decode image dilakukan sekali saat widget pertama dibuat
    if (widget.post.image != null) {
      imageBytes = base64Decode(widget.post.image!);
    }
  }

  // membersihkan memory image saat widget dihancurkan
  @override
  void dispose() {
    imageBytes = null;
    super.dispose();
  }

  void _sharePost() {
    final text =
        '${widget.post.animalName ?? ''}\n'
        '${widget.post.locationName}\n'
        '${widget.post.description ?? ''}\n'
        'posted by: ${widget.post.userFullName ?? ''}';

    SharePlus.instance.share(ShareParams(text: text));
  }

  Future<void> _deletePost(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Data'),
        content: const Text('Yakin ingin menghapus data ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal', style: TextStyle(color: Colors.black87)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await PostService.deletePost(widget.post);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // menutup keyboard saat pindah halaman
        FocusManager.instance.primaryFocus?.unfocus();

        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DetailScreen(post: widget.post)),
        );
      },

      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical:8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation:4,

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // image menggunakan hasil cache imageBytes
            // supaya tidak flicker atau reload ulang
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),

              child: imageBytes != null
                  ? Image.memory(
                      imageBytes!,

                      // menjaga image tetap tampil saat rebuild
                      gaplessPlayback: true,

                      height: 300,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      height: 180,
                      color: Colors.grey[300],
                      child: const Icon(Icons.image, size: 50),
                    ),
            ),

            Padding(
              padding: const EdgeInsets.all(12),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // nama hewan
                  Text(
                    widget.post.animalName ?? 'Hewan',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 4),

                  // lokasi
                  Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        color: Colors.red.shade500,
                        size: 16,
                      ),

                      const SizedBox(width: 2),

                      Expanded(
                        child: Text(
                          widget.post.locationName ?? 'Tidak diketahui',

                          style: const TextStyle(color: Colors.grey),

                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  // deskripsi
                  Text(
                    widget.post.description ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 10),

                  // action button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // like dan share
                      Builder(
                        builder: (context) {
                          // mengambil uid user login
                          final currentUserId =
                              FirebaseAuth.instance.currentUser?.uid ?? '';
                          // mengecek apakah user sudah like
                          final isLiked =
                              widget.post.likedBy != null &&
                              widget.post.likedBy!.contains(currentUserId);

                          // menghitung total like
                          final totalLikes = widget.post.likedBy?.length ?? 0;

                          return Row(
                            children: [
                              // tombol like
                              IconButton(
                                onPressed: () {
                                  if (currentUserId.isNotEmpty &&
                                      widget.post.id != null) {
                                    PostService.toggleFavorite(
                                      widget.post.id!,
                                      currentUserId,
                                      isLiked,
                                    );
                                  }
                                },

                                icon: Icon(
                                  isLiked
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                ),

                                color: isLiked
                                    ? Colors.red
                                    : Colors.grey.shade700,
                              ),

                              // jumlah like
                              if (totalLikes > 0)
                                Padding(
                                  padding: const EdgeInsets.only(left: 0),

                                  child: Text(
                                    '$totalLikes likes',

                                    style: TextStyle(
                                      color: Colors.grey.shade700,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),

                              const SizedBox(width: 12),

                              // tombol share
                              IconButton(
                                padding: EdgeInsets.zero,

                                constraints: const BoxConstraints(),

                                onPressed: _sharePost,

                                icon: const Icon(Icons.share_outlined),
                              ),
                            ],
                          );
                        },
                      ),

                      // menu owner
                      if (widget.isOwner)
                        PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert),
                          onSelected: (value) {
                            if (value == 'delete') {
                              _deletePost(context);
                            }
                          },

                          itemBuilder: (BuildContext context) => [
                            PopupMenuItem<String>(
                              value: 'delete',

                              child: Row(
                                children: [
                                  Icon(
                                    Icons.delete_outline,
                                    color: Colors.red.shade600,
                                  ),

                                  const SizedBox(width: 12),

                                  Text(
                                    'Hapus Postingan',

                                    style: TextStyle(
                                      color: Colors.red.shade600,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
