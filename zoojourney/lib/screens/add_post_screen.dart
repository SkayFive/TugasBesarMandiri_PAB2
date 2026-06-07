import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import 'package:zoojourney/models/post.dart';
import 'package:zoojourney/services/post_service.dart';

class AddPostScreen extends StatefulWidget {
  const AddPostScreen({super.key});

  @override
  State<AddPostScreen> createState() => _AddPostScreenState();
}

class _AddPostScreenState extends State<AddPostScreen> {
  // Controller
  final TextEditingController _animalNameController = TextEditingController();
  final TextEditingController _locatioNameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  String? _base64Image;
  double? _latitude;
  double? _longitude;
  String? _category;

  bool _isSubmitting = false;
  bool _isGettingLocation = false;

  // daftar categories
  final List<String> _categories = [
    'Karnivora',
    'Herbivora',
    'Omnivora',
    'Lainnya',
  ];

  // 1. Fungsi pick, Compress, and Convert Image
  Future<void> pickImageAndConvert() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );

    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() {
        _base64Image = base64Encode(bytes);
      });
    }
  }

  // 2. Fungsi untuk mendapat lokasi
  Future<void> _getLocation() async {
    setState(() {
      _isGettingLocation = true;
    });
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _isGettingLocation = false;
        });

        if (mounted) {
          final bool? shouldOpenSettings = await showDialog<bool>(
            context: context,
            barrierDismissible: false,
            builder: (BuildContext context) {
              return AlertDialog(
                title: const Text(
                  'GPS Tidak Aktif',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                content: const Text(
                  'Fitur ini membutuhkan GPS untuk mencatat lokasi satwa. '
                  'Mohon aktifkan layanan Lokasi (GPS) di pengaturan HP kamu terlebih dahulu.',
                  style: TextStyle(height: 1.5),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text(
                      'Batal',
                      // style: TextStyle(),
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                    ),
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text(
                      'Buka Pengaturan',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              );
            },
          );

          // kalau user setuju masuk ke menu lokasi bawaan hp
          if (shouldOpenSettings == true) {
            await Geolocator.openLocationSettings();
          }
        }
        return;
      }

      // Cek izin
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.deniedForever ||
            permission == LocationPermission.denied) {
          _showSnackBar('Izin lokasi ditolak', isError: true);
          return;
        }
      }

      // ambil titik koordinat
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      ).timeout(const Duration(seconds: 10));

      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
      });
      _showSnackBar('Titik koordinat berhasil didapatkan!', isError: false);
    } catch (e) {
      debugPrint('Failed to to retrieve location: $e');
      _showSnackBar('Gagal mengambil titik koordinat lokasi.', isError: true);
      setState(() {
        _latitude = null;
        _longitude = null;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isGettingLocation = false;
        });
      }
    }
  }

  // menampilkan pesan
  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(color: Colors.white)),
        backgroundColor: isError ? Colors.red.shade600 : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // Fungsi Submit
  Future<void> _submitPost() async {
    final animalName = _animalNameController.text.trim();
    final locationName = _locatioNameController.text.trim();
    final description = _descriptionController.text.trim();

    // validasi kelenngkapan data
    if (_base64Image == null) {
      _showSnackBar('Foto hewan wajib diisi', isError: true);
      return;
    }
    if (animalName.isEmpty || locationName.isEmpty || description.isEmpty) {
      _showSnackBar('Semua Form Wajib diisi', isError: true);
      return;
    }
    setState(() {
      _isSubmitting = true;
    });

    final user = FirebaseAuth.instance.currentUser;
    final userId = user?.uid;
    final fullName = user?.displayName ?? 'Pengguna Anonime';

    try {
      // Pastikan ada koorinat
      if (_latitude == null || _longitude == null) {
        await _getLocation();
      }

      // Pastikan post model menerima parameter ini
      await PostService.addPost(
        Post(
          image: _base64Image,
          category: _category,
          description: description,
          animalName: animalName,
          locationName: locationName,
          latitude: _latitude,
          longitude: _longitude,
          userId: userId,
          userFullName: fullName,
        ),
      );

      _showSnackBar(('berhasil disimpan!'));
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      _showSnackBar('Gagal menyimpan postingan: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _animalNameController.dispose();
    _locatioNameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 1. fungsi agar deteksi model malam atau terang
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        // Sesuaikan background scaffold
        backgroundColor: isDarkMode
            ? Colors.grey.shade900
            : Colors.grey.shade50,
        appBar: AppBar(
          title: const Text(
            'Bagikan Moment Hewan',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          elevation: 0,
          // iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Bagian Post gambar
                GestureDetector(
                  onTap: _isSubmitting ? null : pickImageAndConvert,
                  child: Container(
                    height: 220,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      // Ubah warna kontainer saat kalau mode malam
                      color: isDarkMode ? Colors.grey.shade800 : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _base64Image == null
                            ? Colors.green.shade400
                            : Colors.transparent,
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          // menghilangkan bayangan jika mode gelap
                          color: isDarkMode
                              ? Colors.transparent
                              : Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: _base64Image == null
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_photo_alternate_outlined,
                                size: 50,
                                color: Colors.green.shade400,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Tap untuk mengunggah foto hewan',
                                style: TextStyle(
                                  color: isDarkMode
                                      ? Colors.grey.shade400
                                      : Colors.grey,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.memory(
                              base64Decode(_base64Image!),
                              fit: BoxFit.cover,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 25),

                // Form
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    // mengubah warna kotak form
                    color: isDarkMode ? Colors.grey.shade800 : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: isDarkMode
                            ? Colors.transparent
                            : Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      _buildTextField(
                        controller: _animalNameController,
                        labelText: 'Nama Hewan',
                        hint: 'Contoh: Harimau Sumatera...',
                        icon: Icons.pets_outlined,
                        isDarkMode: isDarkMode, // mengirim status mode gelap
                      ),
                      const SizedBox(height: 16),

                      DropdownButtonFormField<String>(
                        value: _category,
                        dropdownColor: isDarkMode
                            ? Colors.grey.shade800
                            : Colors.white, // Warna menu ketika dibuka
                        decoration: InputDecoration(
                          hintText: 'Kategori',
                          hintStyle: TextStyle(
                            color: isDarkMode
                                ? Colors.grey.shade400
                                : Colors.grey,
                          ),
                          prefixIcon: Icon(
                            Icons.category_outlined,
                            color: isDarkMode
                                ? Colors.grey.shade400
                                : Colors.grey,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: isDarkMode
                                  ? Colors.grey.shade600
                                  : Colors.grey.shade300,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: isDarkMode
                                  ? Colors.grey.shade600
                                  : Colors.grey.shade300,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: Colors.green.shade600,
                            ),
                          ),
                          filled: true,
                          // Warna isi dropdown
                          fillColor: isDarkMode
                              ? Colors.grey.shade800
                              : Colors.grey.shade50,
                        ),
                        items: _categories.map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            // Warna teks item dropdown mengikuti default tema
                            child: Text(value),
                          );
                        }).toList(),
                        onChanged: _isSubmitting
                            ? null
                            : (newValue) {
                                setState(() {
                                  _category = newValue;
                                });
                              },
                      ),

                      const SizedBox(height: 16),

                      _buildTextField(
                        controller: _locatioNameController,
                        labelText: 'Nama Lokasi',
                        hint: 'contoh: Kebun Binatang Ragunan',
                        icon: Icons.location_on_outlined,
                        isDarkMode: isDarkMode,
                      ),

                      const SizedBox(height: 16),

                      _buildTextField(
                        controller: _descriptionController,
                        labelText: 'Deskripsi',
                        hint: 'Ceritakan momenmu dengan hewan ini...',
                        icon: Icons.description_outlined,
                        maxLines: 4,
                        isDarkMode: isDarkMode,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // Coordinat
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: (_isSubmitting || _isGettingLocation)
                            ? null
                            : _getLocation,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          side: BorderSide(
                            color: isDarkMode
                                ? Colors.grey.shade600
                                : Colors.grey.shade400,
                          ),
                        ),
                        icon: _isGettingLocation
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.green,
                                ),
                              )
                            : Icon(
                                Icons.gps_fixed_outlined,
                                size: 20,
                                color: isDarkMode
                                    ? Colors.white70
                                    : Colors.black54,
                              ),
                        label: Text(
                          _isGettingLocation
                              ? 'Mencari lokasi...'
                              : 'Dapatkan Koordinat GPS',
                          style: TextStyle(
                            color: isDarkMode ? Colors.white70 : Colors.black54,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (_latitude != null && _longitude != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Koordinat terkunci: $_latitude, $_longitude',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: isDarkMode ? Colors.white : Colors.grey.shade800,
                    ),
                  ),
                ],

                const SizedBox(height: 30),

                // Tombol Submit
                ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitPost,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    elevation: isDarkMode
                        ? 0
                        : 2, // Hilangkan bayangan kalau displayName mode gelap
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadiusGeometry.circular(16),
                    ),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Bagikan Perjalanan',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Tambahkan parameter dark mode
  Widget _buildTextField({
    required TextEditingController controller,
    required String labelText,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    required bool isDarkMode,
  }) {
    // Warna border menyesuaikan mode
    final borderColor = isDarkMode
        ? Colors.grey.shade600
        : Colors.grey.shade300;

    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      cursorColor: Colors.green.shade500,
      style: TextStyle(
        color: isDarkMode ? Colors.white : Colors.black87,
      ), // Warna ketikan teks
      decoration: InputDecoration(
        labelText: labelText,
        labelStyle: TextStyle(
          color: isDarkMode ? Colors.grey.shade400 : Colors.grey,
        ),
        hintText: hint,
        hintStyle: TextStyle(
          color: isDarkMode ? Colors.grey.shade600 : Colors.grey.shade400,
        ),
        prefixIcon: Padding(
          padding: EdgeInsets.only(bottom: maxLines > 1 ? 60.0 : 0.0),
          child: Icon(
            icon,
            color: isDarkMode
                ? Colors.grey.shade400
                : Colors.grey, // Warna ikon dalam form
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.green.shade500, width: 2),
        ),
      ),
    );
  }
}
