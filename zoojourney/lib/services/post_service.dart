import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:zoojourney/models/post.dart';

class PostService {
  static final FirebaseFirestore _database = FirebaseFirestore.instance;
  static final CollectionReference _postsCollection = _database.collection(
    'posts',
  );

  // Create Post
  static Future<void> addPost(Post post) async {
    try {
      await _postsCollection.add({
        'image': post.image,
        'description': post.description,
        'category': post.category,
        'animal_name': post.animalName,
        'latitude': post.latitude,
        'longitude': post.longitude,
        'location_name': post.locationName,
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
        'user_id': post.userId,
        'user_full_name': post.userFullName,
      });
    } catch (e) {
      print('Error Add Post: $e');
    }
  }

  // Update Post
  static Future<void> updatePost(Post post) async {
    try {
      await _postsCollection.doc(post.id).update({
        'image': post.image,
        'description': post.description,
        'category': post.category,
        'animal_name': post.animalName,
        'latitude': post.latitude,
        'longitude': post.longitude,
        'location_name': post.locationName,
        'updated_at': FieldValue.serverTimestamp(),
        'user_id': post.userId,
        'user_full_name': post.userFullName,
      });
    } catch (e) {
      print('Error Update Post: $e');
    }
  }

  // Delete Post
  static Future<void> deletePost(Post post) async {
    try {
      await _postsCollection.doc(post.id).delete();
    } catch (e) {
      print('Error Delete Post: $e');
      rethrow;
    }
  }

  // Realtime Stream
  static Stream<List<Post>> getPostList() {
    return _postsCollection
        .orderBy('created_at', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return Post.fromDocument(doc);
          }).toList();
        });
  }

  // fungsi untuk like / unlike
  static Future<void> toggleFavorite(
    String postId,
    String userId,
    bool isAlreadyLiked,
  ) async {
    try {
      if (isAlreadyLiked) {
        // kalau user sudah like hapus dari unlike
        await _postsCollection.doc(postId).update({
          'liked_by': FieldValue.arrayRemove([userId]),
        });
      } else {
        // kalau belum di-like, tambahkan uiserId ke daftar (like)
        await _postsCollection.doc(postId).update({
          'liked_by': FieldValue.arrayUnion([userId]),
        });
      }
    } catch (e) {
      print('Error Toggle Favorite: $e');
    }
  }

  // fungsi mengambil daftar postingan yang disukai user
  static Stream<List<Post>> getFavoritePostList(String userId) {
    return _postsCollection
        .where('liked_by', arrayContains: userId)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return Post.fromDocument(doc);
          }).toList();
        });
  }
}
