import 'package:cloud_firestore/cloud_firestore.dart';

class Post {
  String? id;
  String? image;
  final String description;
  final String animalName; 
  String? category;
  double? latitude; 
  double? longitude;
  String? locationName; // opsional 
  Timestamp? createdAt;
  Timestamp? updatedAt;
  String? userId;
  String? userFullName;
  List<String>? likedBy; // <-- Tambah untuk tahu (daftar id user yang like postingan)

  Post({
    this.id,
    this.image,
    required this.description,
    required this.animalName,
    this.category,
    this.latitude,
    this.longitude,
    this.locationName,
    this.createdAt,
    this.updatedAt,
    this.userId,
    this.userFullName,
    this.likedBy,
  });

  factory Post.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return Post(
      id: doc.id,
      image: data['image'],
      description: data['description'],
      animalName: data['animal_name'] ?? '',
      category: data['category'],
      latitude: (data['latitude'] as num?)?.toDouble(),
      longitude: (data['longitude'] as num?)?.toDouble(),
      locationName: data['location_name'],
      createdAt: data['created_at'],
      updatedAt: data['updated_at'],
      userId: data['user_id'],
      userFullName: data['user_full_name'],
      likedBy: data['liked_by'] != null ? List<String>.from(data['liked_by']) : [],
    );
  }

  Map<String, dynamic> toDocument() {
    return {
      'image': image,
      'description': description,
      'animal_name': animalName,
      'category': category,
      'latitude': latitude,
      'longitude': longitude,
      'location_name': locationName,
      'created_at': createdAt ?? Timestamp.now(),
      'updated_at': Timestamp.now(),
      'user_id': userId,
      'user_full_name': userFullName,
      'liked_by': likedBy ?? [],
    };
  }
}
