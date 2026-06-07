import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:zoojourney/models/post.dart';

class DetailScreen extends StatefulWidget {
  final Post post;

  const DetailScreen({super.key, required this.post});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  // Controller untuk input komentar
  final TextEditingController _commentController = TextEditingController();
  bool _isSubmittingComment = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  // fungsi untuk warna label category
  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'karnivora':
        return Colors.red;
      case 'herbivora':
        return Colors.green;
      case 'omnivora':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  // Fungsi membuka google map
  Future<void> _openMap(double? lat, double? lng) async {
    if (lat == null || lng == null) return;

    final Uri googleMapsUrl = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
    );

    try {
      if (await canLaunchUrl(googleMapsUrl)) {
        await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
      } else {
        debugPrint('Tidak bisa Membuka Url: $googleMapsUrl');
      }
    } catch (e) {
      debugPrint('Error membuka peta: $e');
    }
  }

  // fungsi untuk mengubah format waktu
  String _formatWaktu(Timestamp? timestamp) {
    if (timestamp == null) return 'Waktu tidak diketahui';
    final DateTime date = timestamp.toDate();

    final List<String> bulan = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    final String tanggal = date.day.toString().padLeft(2, '0');
    final String namaBulan = bulan[date.month - 1];
    final String tahun = date.year.toString();
    final String jam = date.hour.toString().padLeft(2, '0');
    final String menit = date.minute.toString().padLeft(2, '0');

    return '$tanggal $namaBulan $tahun • $jam:$menit';
  }

  // --- FUNGSI MENGIRIM KOMENTAR ---
  Future<void> _submitComment() async {
    final commentText = _commentController.text.trim();
    if (commentText.isEmpty) return;

    setState(() {
      _isSubmittingComment = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      final userName = user?.displayName ?? 'Pengguna Anonim';

      await FirebaseFirestore.instance
          .collection('posts')
          .doc(widget.post.id)
          .collection('comments')
          .add({
            'text': commentText,
            'userId': user?.uid, // Penting untuk deteksi siapa yang komen
            'userName': userName,
            'createdAt': Timestamp.now(),
          });

      _commentController.clear();
      FocusScope.of(context).unfocus();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal mengirim komentar: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isSubmittingComment = false;
        });
      }
    }
  }

  // --- FUNGSI MENGHAPUS KOMENTAR ---
  Future<void> _deleteComment(String commentId) async {
    // Tampilkan popup konfirmasi dulu agar tidak tidak sengaja kehapus
    final bool? confirmDelete = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'Hapus Komentar',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'Apakah kamu yakin ingin menghapus komentar ini?',
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade600,
              ),
              child: const Text('Hapus', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );

    // Jika user klik "Hapus" (true)
    if (confirmDelete == true) {
      try {
        await FirebaseFirestore.instance
            .collection('posts')
            .doc(widget.post.id)
            .collection('comments')
            .doc(commentId)
            .delete();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Komentar berhasil dihapus')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal menghapus komentar: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final currentUserId =
        FirebaseAuth.instance.currentUser?.uid; // Ambil ID user yang lagi login

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Detail Momen',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          foregroundColor: Colors.white,
          elevation: 0,
        ),

        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Area Gambar Full Width
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          width: double.infinity,
                          height: 300,
                          child: widget.post.image != null
                              ? Image.memory(
                                  base64Decode(widget.post.image!),
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  color: Colors.grey.shade300,
                                  child: const Icon(
                                    Icons.image_not_supported,
                                    size: 80,
                                  ),
                                ),
                        ),
                      ),
                    ),

                    // Konten Detail
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header: Nama & Kategori
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  widget.post.animalName ?? 'Hewan Misterius',
                                  style: const TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.bold,
                                    height: 1.2,
                                  ),
                                ),
                              ),
                              if (widget.post.category != null &&
                                  widget.post.category!.isNotEmpty) ...[
                                Builder(
                                  builder: (context) {
                                    final categoryColor = _getCategoryColor(
                                      widget.post.category!,
                                    );
                                    return Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: categoryColor.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        widget.post.category!,
                                        style: TextStyle(
                                          color: categoryColor,
                                          fontSize: 12,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ],
                          ),

                          const SizedBox(height: 16),

                          // Lokasi
                          InkWell(
                            onTap: () => _openMap(
                              widget.post.latitude,
                              widget.post.longitude,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.location_on,
                                  color: Colors.red.shade500,
                                  size: 22,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    widget.post.locationName ??
                                        'Lokasi Tidak diketahui',
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 8),

                          // Koordinat
                          Row(
                            children: [
                              Icon(
                                Icons.map_rounded,
                                color: Colors.blue.shade500,
                                size: 22,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${widget.post.latitude ?? '-'} , ${widget.post.longitude ?? '-'}',
                                style: const TextStyle(fontSize: 16),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          // Tombol Peta
                          if (widget.post.latitude != null &&
                              widget.post.longitude != null)
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () => _openMap(
                                  widget.post.latitude,
                                  widget.post.longitude,
                                ),
                                icon: const Icon(
                                  Icons.directions_outlined,
                                  size: 22,
                                ),
                                label: const Text(
                                  'Buka Google Maps',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isDarkMode
                                      ? Colors.grey.shade700
                                      : Colors.green.shade50,
                                  foregroundColor: isDarkMode
                                      ? Colors.grey.shade300
                                      : Colors.green,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    side: BorderSide(
                                      color: isDarkMode
                                          ? Colors.white54
                                          : Colors.green.shade100,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                          const SizedBox(height: 20),
                          const Divider(),
                          const SizedBox(height: 20),

                          // Info Pengunggah
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 26,
                                backgroundColor: Colors.green.shade700,
                                child: const Icon(
                                  Icons.person,
                                  color: Colors.white,
                                  size: 26,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Posted by',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  Text(
                                    widget.post.userFullName ?? 'Zoo Explorer',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _formatWaktu(widget.post.createdAt),
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),

                          const SizedBox(height: 22),

                          // Deskripsi
                          const Text(
                            'Deskripsi Hewan',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            widget.post.description ?? 'Tidak ada Deskripsi',
                            style: const TextStyle(fontSize: 16, height: 1.6),
                          ),

                          const SizedBox(height: 30),
                          const Divider(thickness: 4),
                          const SizedBox(height: 10),

                          // --- AREA KOMENTAR ---
                          const Text(
                            'Komentar',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),

                          StreamBuilder<QuerySnapshot>(
                            stream: FirebaseFirestore.instance
                                .collection('posts')
                                .doc(widget.post.id)
                                .collection('comments')
                                .orderBy('createdAt', descending: true)
                                .snapshots(),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const Center(
                                  child: CircularProgressIndicator(),
                                );
                              }
                              if (!snapshot.hasData ||
                                  snapshot.data!.docs.isEmpty) {
                                return Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(20.0),
                                    child: Text(
                                      'Belum ada komentar. Jadilah yang pertama!',
                                      style: TextStyle(
                                        color: Colors.grey.shade500,
                                      ),
                                    ),
                                  ),
                                );
                              }

                              final comments = snapshot.data!.docs;

                              return ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: comments.length,
                                itemBuilder: (context, index) {
                                  // 1. Dapatkan Dokumen Komentar
                                  final commentDoc = comments[index];
                                  final comment =
                                      commentDoc.data() as Map<String, dynamic>;

                                  // 2. Ekstrak Data
                                  final commentId = commentDoc
                                      .id; // ID komentar untuk dihapus nanti
                                  final commentUserId =
                                      comment['userId'] as String?;
                                  final userName =
                                      comment['userName'] ?? 'Anonim';
                                  final text = comment['text'] ?? '';
                                  final createdAt =
                                      comment['createdAt'] as Timestamp?;

                                  // 3. Cek apakah ini komentar milik user yang login
                                  final bool isMyComment =
                                      currentUserId != null &&
                                      commentUserId == currentUserId;

                                  return Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: 16.0,
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        CircleAvatar(
                                          radius: 18,
                                          backgroundColor:
                                              Colors.blueGrey.shade200,
                                          child: Text(
                                            userName[0].toUpperCase(),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Container(
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color: isDarkMode
                                                  ? Colors.grey.shade800
                                                  : Colors.grey.shade100,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                // Bagian Atas Komentar (Nama & Waktu & Titik Tiga)
                                                Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            userName,
                                                            style:
                                                                const TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  fontSize: 13,
                                                                ),
                                                          ),
                                                          const SizedBox(
                                                            height: 2,
                                                          ),
                                                          Text(
                                                            _formatWaktu(
                                                              createdAt,
                                                            ),
                                                            style: TextStyle(
                                                              fontSize: 11,
                                                              color: Colors
                                                                  .grey
                                                                  .shade500,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),

                                                    // --- TITIK TIGA KANAN ATAS (HANYA MUNCUL JIKA INI KOMENTARKU) ---
                                                    if (isMyComment)
                                                      InkWell(
                                                        onTap: () {
                                                          // munculkan menu dari bawah layar
                                                          showBottomSheet(
                                                            context: context,
                                                            shape: const RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius.vertical(
                                                                    top:
                                                                        Radius.circular(
                                                                          20,
                                                                        ),
                                                                  ),
                                                            ),
                                                            builder: (context) => SafeArea(
                                                              child: Column(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .min,
                                                                children: [
                                                                  const SizedBox(
                                                                    height: 12,
                                                                  ),
                                                                  // Garis abu-abu kecil
                                                                  Container(
                                                                    width: 40,
                                                                    height: 5,
                                                                    decoration: BoxDecoration(
                                                                      color: Colors
                                                                          .grey
                                                                          .shade300,
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                            10,
                                                                          ),
                                                                    ),
                                                                  ),
                                                                  const SizedBox(
                                                                    height: 16,
                                                                  ),
                                                                  // tombol hapus
                                                                  ListTile(
                                                                    leading: Container(
                                                                      padding:
                                                                          const EdgeInsets.all(
                                                                            8,
                                                                          ),
                                                                      decoration: BoxDecoration(
                                                                        color: Colors
                                                                            .red
                                                                            .shade50,
                                                                        shape: BoxShape
                                                                            .circle,
                                                                      ),
                                                                      child: Icon(
                                                                        Icons
                                                                            .delete_outline,
                                                                        color: Colors
                                                                            .red
                                                                            .shade600,
                                                                      ),
                                                                    ),
                                                                    title: Text(
                                                                      'Hapus Komentar',
                                                                      style: TextStyle(
                                                                        color: Colors
                                                                            .red
                                                                            .shade600,
                                                                        fontWeight:
                                                                            FontWeight.bold,
                                                                      ),
                                                                    ),
                                                                    onTap: () {
                                                                      Navigator.pop(
                                                                        context,
                                                                      ); // Tutup menu bawahnya dulu
                                                                      _deleteComment(
                                                                        commentId,
                                                                      ); // Lalu jalankan fungsi hapus + popup konfirmasi
                                                                    },
                                                                  ),
                                                                  const SizedBox(
                                                                    height: 16,
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          );
                                                        },
                                                        child: const Padding(
                                                          padding:
                                                              EdgeInsets.only(
                                                                left: 8.0,
                                                                bottom: 8.0,
                                                              ),
                                                          child: Icon(
                                                            Icons.more_horiz,
                                                            size: 20,
                                                            color: Colors.grey,
                                                          ),
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                                const SizedBox(height: 8),
                                                Text(
                                                  text,
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // --- AREA INPUT KOMENTAR ---
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isDarkMode ? Colors.grey.shade900 : Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    offset: const Offset(0, -2),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _commentController,
                        decoration: InputDecoration(
                          hintText: 'Tambahkan komentar...',
                          hintStyle: TextStyle(color: Colors.grey.shade500),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: isDarkMode
                              ? Colors.grey.shade800
                              : Colors.grey.shade100,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                        ),
                        maxLines: null,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _submitComment(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _isSubmittingComment
                        ? const Padding(
                            padding: EdgeInsets.all(12.0),
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : IconButton(
                            icon: const Icon(Icons.send_rounded),
                            color: Colors.green.shade600,
                            onPressed: _submitComment,
                          ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
