
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../service/api.dart';

class PaymentPage extends StatefulWidget {
  final Map<String, dynamic> booking;

  const PaymentPage({
    super.key,
    required this.booking,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  static const Color yellow = Color(0xFFE9D209);
  static const Color background = Color(0xFF0C0C0C);
  static const Color cardColor = Color(0xFF252525);
  static const Color primaryText = Color(0xFFF5F5F5);
  static const Color secondaryText = Color(0xFFAAAAAA);

  String? qrisImageUrl;
  XFile? selectedImage;

  bool isLoadingQris = true;
  bool isUploading = false;

  @override
  void initState() {
    super.initState();
    fetchQris();
  }

  Future<void> fetchQris() async {
    try {
      final response = await ApiService.getQris();

      if (!mounted) return;

      setState(() {
        qrisImageUrl = response['data']['qrisImageUrl'];
        isLoadingQris = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingQris = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengambil QRIS: $e')),
      );
    }
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();

    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (image == null) return;

    final imageSize = await image.length();
    if (imageSize > 2 * 1024 * 1024) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ukuran gambar maksimal 2 MB.'),
        ),
      );
      return;
    }

    setState(() {
      selectedImage = image;
    });
  }

  Future<void> uploadProof() async {
    if (selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih bukti pembayaran terlebih dahulu.'),
        ),
      );
      return;
    }

    setState(() {
      isUploading = true;
    });

    try {
      final idBooking = int.parse(
        widget.booking['idPemesanan'].toString(),
      );

      final response = await ApiService.uploadPaymentProof(
        idBooking: idBooking,
        image: selectedImage!,
      );

      if (!mounted) return;

      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            backgroundColor: cardColor,
            title: const Text(
              'Bukti Terkirim!',
              style: TextStyle(color: yellow),
            ),
            content: Text(
              response['message'] ??
                  'Bukti pembayaran berhasil dikirim.',
              style: const TextStyle(color: primaryText),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext); // Tutup dialog
                  Navigator.pop(context);        // Kembali ke Home
                },
                child: const Text(
                  'Selesai',
                  style: TextStyle(color: yellow),
                ),
              ),
            ],
          );
        },
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Upload gagal: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isUploading = false;
        });
      }
    }
  }

  String formatRupiah(dynamic value) {
    final price = double.tryParse(value.toString()) ?? 0;
    final formatted = price.toStringAsFixed(0);

    final result = formatted.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp$result';
  }

  Widget detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: secondaryText),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: primaryText,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: primaryText,
        title: const Text('Pembayaran QRIS'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Selesaikan Pembayaran',
              style: TextStyle(
                color: yellow,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Scan QRIS berikut untuk melakukan pembayaran.',
              style: TextStyle(color: secondaryText),
            ),
            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  if (isLoadingQris)
                    const CircularProgressIndicator(color: yellow)
                  else if (qrisImageUrl != null)
                    Image.network(
                      qrisImageUrl!,
                      height: 240,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) {
                        return const Text(
                          'Gagal menampilkan QRIS.',
                          style: TextStyle(color: primaryText),
                        );
                      },
                    )
                  else
                    const Text(
                      'QRIS belum tersedia.',
                      style: TextStyle(color: primaryText),
                    ),
                  const SizedBox(height: 12),
                  const Text(
                    'QRIS CukurIn',
                    style: TextStyle(
                      color: primaryText,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  detailRow(
                    'Kode Booking',
                    widget.booking['kodePemesanan'].toString(),
                  ),
                  detailRow(
                    'Tanggal',
                    widget.booking['tanggalPemesanan'].toString(),
                  ),
                  detailRow(
                    'Jam',
                    '${widget.booking['jamMulai']} - ${widget.booking['jamSelesai']}',
                  ),
                  const Divider(color: secondaryText),
                  detailRow(
                    'Total Pembayaran',
                    formatRupiah(widget.booking['harga']),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Upload Bukti Pembayaran',
              style: TextStyle(
                color: primaryText,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            GestureDetector(
              onTap: isUploading ? null : pickImage,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: yellow),
                ),
                child: Column(
                  children: [
                    if (selectedImage != null)
                      FutureBuilder(
                        future: selectedImage!.readAsBytes(),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) {
                            return const CircularProgressIndicator(
                              color: yellow,
                            );
                          }

                          return Image.memory(
                            snapshot.data!,
                            height: 180,
                            fit: BoxFit.contain,
                          );
                        },
                      )
                    else
                      const Icon(
                        Icons.cloud_upload_outlined,
                        color: yellow,
                        size: 45,
                      ),
                    const SizedBox(height: 10),
                    Text(
                      selectedImage == null
                          ? 'Pilih gambar bukti pembayaran'
                          : selectedImage!.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: primaryText),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'JPG, PNG, atau WEBP • Maksimal 2 MB',
                      style: TextStyle(
                        color: secondaryText,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed:
                    isUploading || isLoadingQris || qrisImageUrl == null
                        ? null
                        : uploadProof,
                style: ElevatedButton.styleFrom(
                  backgroundColor: yellow,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: isUploading
                    ? const CircularProgressIndicator(color: Colors.black)
                    : const Text(
                        'Kirim Bukti Pembayaran',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
