import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:frontend_asas/service/api.dart';

class ServiceFormPage extends StatefulWidget {
  final Map<String, dynamic>? service;

  const ServiceFormPage({super.key, this.service});

  @override
  State<ServiceFormPage> createState() => _ServiceFormPageState();
}

class _ServiceFormPageState extends State<ServiceFormPage> {
  static const Color primaryYellow = Color(0xFFEAB308);
  static const Color backgroundBlack = Color(0xFF121212);
  static const Color cardColor = Color(0xFF202020);

  final formKey = GlobalKey<FormState>();
  final namaController = TextEditingController();
  final deskripsiController = TextEditingController();
  final hargaController = TextEditingController();
  final durasiController = TextEditingController();

  final ImagePicker picker = ImagePicker();

  XFile? selectedImage;
  Uint8List? selectedImageBytes;
  bool isSaving = false;

  bool get isEdit => widget.service != null;

  @override
  void initState() {
    super.initState();

    final service = widget.service;

    if (service != null) {
      namaController.text = service['namaLayanan']?.toString() ?? '';
      deskripsiController.text = service['deskripsi']?.toString() ?? '';
      hargaController.text = service['harga']?.toString() ?? '';
      durasiController.text = service['durasiMenit']?.toString() ?? '';
    }
  }

  @override
  void dispose() {
    namaController.dispose();
    deskripsiController.dispose();
    hargaController.dispose();
    durasiController.dispose();
    super.dispose();
  }

  Future<void> pickImage() async {
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image == null) return;

    final bytes = await image.readAsBytes();

    if (bytes.length > 2 * 1024 * 1024) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ukuran foto maksimal 2 MB')),
      );
      return;
    }

    final extension = image.name.split('.').last.toLowerCase();

    if (!['jpg', 'jpeg', 'png', 'webp'].contains(extension)) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Format foto harus JPG, PNG, atau WEBP')),
      );
      return;
    }

    setState(() {
      selectedImage = image;
      selectedImageBytes = bytes;
    });
  }

  Future<void> saveService() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => isSaving = true);

    try {
      await ApiService.saveService(
        idLayanan: isEdit
            ? int.parse(widget.service!['idLayanan'].toString())
            : null,
        namaLayanan: namaController.text.trim(),
        deskripsi: deskripsiController.text.trim(),
        harga: hargaController.text.trim(),
        durasiMenit: durasiController.text.trim(),
        image: selectedImage,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEdit
                ? 'Layanan berhasil diperbarui'
                : 'Layanan berhasil ditambahkan',
          ),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan layanan: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  Widget _buildLabel(String text) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
        fontSize: 14,
      ),
    ),
  );
}

InputDecoration _inputDecoration(String hint) {
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Colors.white38),
    filled: true,
    fillColor: cardColor,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Colors.white24),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: primaryYellow),
    ),
  );
}

Widget _emptyPhoto() {
  return const Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Icon(
        Icons.add_a_photo,
        color: primaryYellow,
        size: 40,
      ),
      SizedBox(height: 8),
      Text(
        'Pilih Foto Layanan',
        style: TextStyle(color: Colors.white70),
      ),
    ],
  );
}

  Widget buildTextField({
    required String label,
    required TextEditingController controller,
    required String errorMessage,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          filled: true,
          fillColor: cardColor,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.white24),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: primaryYellow),
          ),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return errorMessage;
          }

          return null;
        },
      ),
    );
  }

  @override
Widget build(BuildContext context) {
  final String? fotoLama = widget.service?['fotoUrl']?.toString();

  return Scaffold(
    backgroundColor: backgroundBlack,
    appBar: AppBar(
      backgroundColor: backgroundBlack,
      foregroundColor: Colors.white,
      title: Text(
        isEdit ? 'Edit Layanan' : 'Tambah Layanan',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Foto Layanan',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 12),

            Center(
              child: GestureDetector(
                onTap: pickImage,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: primaryYellow,
                      width: 1,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: selectedImageBytes != null
                      ? Image.memory(
                          selectedImageBytes!,
                          fit: BoxFit.cover,
                        )
                      : fotoLama != null && fotoLama.isNotEmpty
                          ? Image.network(
                              fotoLama,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  _emptyPhoto(),
                            )
                          : _emptyPhoto(),
                ),
              ),
            ),

            const SizedBox(height: 8),

            const Center(
              child: Text(
                'Ketuk untuk memilih foto',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                ),
              ),
            ),

            const SizedBox(height: 28),

            _buildLabel('Nama Layanan'),
            TextFormField(
              controller: namaController,
              style: const TextStyle(color: Colors.white),
              decoration: _inputDecoration('Masukkan nama layanan'),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama layanan wajib diisi';
                }
                return null;
              },
            ),

            const SizedBox(height: 20),

            _buildLabel('Deskripsi'),
            TextFormField(
              controller: deskripsiController,
              maxLines: 4,
              style: const TextStyle(color: Colors.white),
              decoration: _inputDecoration(
                'Masukkan deskripsi layanan',
              ),
            ),

            const SizedBox(height: 20),

            _buildLabel('Harga'),
            TextFormField(
              controller: hargaController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: _inputDecoration('Masukkan harga layanan'),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Harga layanan wajib diisi';
                }

                final harga = double.tryParse(value);

                if (harga == null || harga <= 0) {
                  return 'Harga harus berupa angka lebih dari 0';
                }

                return null;
              },
            ),

            const SizedBox(height: 20),

            _buildLabel('Durasi (menit)'),
            TextFormField(
              controller: durasiController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: _inputDecoration('Contoh: 30'),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Durasi layanan wajib diisi';
                }

                final durasi = int.tryParse(value);

                if (durasi == null || durasi <= 0) {
                  return 'Durasi harus berupa bilangan bulat lebih dari 0';
                }

                return null;
              },
            ),

            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 40,
              child: ElevatedButton(
                onPressed: isSaving ? null : saveService,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryYellow,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: isSaving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.black,
                        ),
                      )
                    : Text(
                        isEdit ? 'Simpan Perubahan' : 'Tambah Layanan',
                        style: const TextStyle(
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