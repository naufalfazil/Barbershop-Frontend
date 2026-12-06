import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:frontend_asas/service/api.dart';

class BarberFormPage extends StatefulWidget {
  final Map<String, dynamic>? barber;

  const BarberFormPage({
    super.key,
    this.barber,
  });

  @override
  State<BarberFormPage> createState() => _BarberFormPageState();
}

class _BarberFormPageState extends State<BarberFormPage> {
  static const Color primaryYellow = Color(0xFFEAB308);
  static const Color backgroundBlack = Color(0xFF121212);
  static const Color cardColor = Color(0xFF202020);

  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _deskripsiController = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  Uint8List? selectedImageBytes;

  XFile? selectedImage;
  bool isSaving = false;

  bool get isEdit => widget.barber != null;

  @override
  void initState() {
    super.initState();

    if (isEdit) {
      _namaController.text =
          widget.barber!['namaPegawai']?.toString() ?? '';

      _deskripsiController.text =
          widget.barber!['deskripsi']?.toString() ?? '';
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  Future<void> pickImage() async {
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image == null) return;

    final extension = image.name.toLowerCase();

    if (!extension.endsWith('.jpg') &&
        !extension.endsWith('.jpeg') &&
        !extension.endsWith('.png') &&
        !extension.endsWith('.webp')) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto harus berformat JPG, PNG, atau WEBP.'),
        ),
      );
      return;
    }

    final bytes = await image.readAsBytes();

    if (bytes.length > 2 * 1024 * 1024) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ukuran foto maksimal 2 MB.'),
        ),
      );
      return;
    }

    setState(() {
      selectedImage = image;
      selectedImageBytes = bytes;
    });
  }

  Future<void> saveBarber() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isSaving = true;
    });

    try {
      await ApiService.saveBarber(
        idPegawai: isEdit
            ? int.parse(widget.barber!['idPegawai'].toString())
            : null,
        namaPegawai: _namaController.text.trim(),
        deskripsi: _deskripsiController.text.trim(),
        image: selectedImage,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEdit
                ? 'Data barber berhasil diperbarui'
                : 'Barber berhasil ditambahkan',
          ),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan data barber: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final fotoLama = widget.barber?['fotoUrl']?.toString();

    return Scaffold(
      backgroundColor: backgroundBlack,
      appBar: AppBar(
        backgroundColor: backgroundBlack,
        foregroundColor: Colors.white,
        title: Text(
          isEdit ? 'Edit Barber' : 'Tambah Barber',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Foto Barber',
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

              _buildLabel('Nama Barber'),
              TextFormField(
                controller: _namaController,
                style: const TextStyle(color: Colors.white),
                decoration: _inputDecoration('Masukkan nama barber'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama barber wajib diisi';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              _buildLabel('Deskripsi'),
              TextFormField(
                controller: _deskripsiController,
                maxLines: 4,
                style: const TextStyle(color: Colors.white),
                decoration: _inputDecoration(
                  'Masukkan deskripsi barber',
                ),
              ),

              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 40,
                child: ElevatedButton(
                  onPressed: isSaving ? null : saveBarber,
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
                          isEdit ? 'Simpan Perubahan' : 'Tambah Barber',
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

  Widget _emptyPhoto() {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.add_a_photo_outlined,
          color: primaryYellow,
          size: 40,
        ),
        SizedBox(height: 8),
        Text(
          'Pilih Foto',
          style: TextStyle(color: Colors.white70),
        ),
      ],
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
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
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: primaryYellow),
      ),
    );
  }
}