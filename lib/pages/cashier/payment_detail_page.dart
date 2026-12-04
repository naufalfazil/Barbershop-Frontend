import 'package:flutter/material.dart';
import 'package:frontend_asas/service/api.dart';

class PaymentDetailPage extends StatefulWidget {
  final int idPembayaran;

  const PaymentDetailPage({
    super.key,
    required this.idPembayaran,
  });

  @override
  State<PaymentDetailPage> createState() => _PaymentDetailPageState();
}

class _PaymentDetailPageState extends State<PaymentDetailPage> {
  Map<String, dynamic>? payment;
  bool isLoading = true;
  bool isProcessing = false;
  String? errorMessage;

  static const Color yellow = Color(0xFFEAB308);
  static const Color dark = Color(0xFF121212);

  @override
  void initState() {
    super.initState();
    fetchPaymentDetail();
  }

  Future<void> fetchPaymentDetail() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response =
          await ApiService.getPaymentById(widget.idPembayaran);

      if (!mounted) return;

      setState(() {
        payment = Map<String, dynamic>.from(response['data']);
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  String formatRupiah(dynamic value) {
    final number = num.tryParse(value.toString()) ?? 0;
    return 'Rp ${number.toStringAsFixed(0)}';
  }

  
  Future<void> approvePayment() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: yellow, width: 1),
        ),
        title: const Text(
          'Setujui Pembayaran?',
          style: TextStyle(
            color: yellow,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text(
          'Apakah kamu yakin ingin menyetujui pembayaran ini? ',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            style: TextButton.styleFrom(
              side: BorderSide(
                color: yellow,

              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: yellow),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: yellow,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Ya, Setujui',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  
    if (confirmed == true) {
      await submitVerification('approved');
    }
  }


  
  Future<void> rejectPayment() async {
    final reasonController = TextEditingController();

    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: yellow, width: 1),
        ),
        title: const Text(
          'Alasan Penolakan',
          style: TextStyle(
            color: yellow,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: SizedBox(
          width: 300,
          height: 100,
          child: TextField(
            controller: reasonController,
            expands: true,
            minLines: null,
            maxLines: null,
            textAlignVertical: TextAlignVertical.top,
            keyboardType: TextInputType.multiline,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Masukkan alasan penolakan...',
              hintStyle: const TextStyle(color: Colors.white54),
              filled: true,
              fillColor: const Color(0xFF2A2A2A),
              contentPadding: const EdgeInsets.all(12),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Colors.white24),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: yellow,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            style: TextButton.styleFrom(
              side: BorderSide(
                color: yellow,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(
              'Batal',
              style: TextStyle(color: yellow),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: yellow,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {
              final text = reasonController.text.trim();

              if (text.isEmpty) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(
                    content: Text('Alasan penolakan wajib diisi.'),
                  ),
                );
                return;
              }

              Navigator.pop(dialogContext, text);
            },
            child: const Text(
              'Tolak Pembayaran',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    reasonController.dispose();

    if (reason != null && reason.trim().isNotEmpty) {
      await submitVerification(
        'rejected',
        alasanPenolakan: reason.trim(),
      );
    }
  }


  Future<void> submitVerification(
    String keputusan, {
    String? alasanPenolakan,
  }) async {
    setState(() => isProcessing = true);

    try {
      final response = await ApiService.verifyPayment(
        idPembayaran: widget.idPembayaran,
        keputusan: keputusan,
        alasanPenolakan: alasanPenolakan,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response['message'] ?? 'Verifikasi berhasil.',
          ),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memverifikasi: $e')),
      );

      setState(() => isProcessing = false);
    }
  }

  Widget detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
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
      backgroundColor: dark,
      appBar: AppBar(
        backgroundColor: dark,
        foregroundColor: Colors.white,
        title: const Text('Detail Pembayaran'),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: yellow),
            )
          : errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        errorMessage!,
                        style: const TextStyle(color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: fetchPaymentDetail,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                )
              : payment == null
                  ? const Center(
                      child: Text(
                        'Data pembayaran tidak ditemukan.',
                        style: TextStyle(color: Colors.white),
                      ),
                    )
                  : _buildContent(),
    );
  }

  Widget _buildContent() {
    final data = payment!;
    final proofUrl = data['buktiPembayaranUrl']?.toString() ?? '';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Informasi Pemesanan',
          style: TextStyle(
            color: yellow,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),

        detailRow('Kode Booking', '${data['kodePemesanan'] ?? '-'}'),
        detailRow('Layanan', '${data['namaLayanan'] ?? '-'}'),
        detailRow('Tanggal', '${data['tanggalPemesanan'] ?? '-'}'),
        detailRow('Jam Mulai', '${data['jamMulai'] ?? '-'}'),
        detailRow('Jam Selesai', '${data['jamSelesai'] ?? '-'}'),

        const Divider(color: Colors.grey, height: 28),

        const Text(
          'Informasi Pembayaran',
          style: TextStyle(
            color: yellow,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),

        detailRow('Metode', '${data['metodePembayaran'] ?? '-'}'),
        detailRow(
          'Jumlah Bayar',
          formatRupiah(data['jumlahBayar'] ?? 0),
        ),
        detailRow(
          'Status',
          '${data['statusVerifikasi'] ?? '-'}',
        ),

        const SizedBox(height: 20),
        const Text(
          'Bukti Pembayaran',
          style: TextStyle(
            color: yellow,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),

        if (proofUrl.isNotEmpty)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              proofUrl,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'Gambar bukti pembayaran gagal dimuat.',
                    style: TextStyle(color: Colors.white),
                  ),
                );
              },
            ),
          )
        else
          const Text(
            'Bukti pembayaran belum tersedia.',
            style: TextStyle(color: Colors.white),
          ),

        const SizedBox(height: 28),

        if (data['statusVerifikasi'] == 'pending') ...[
          ElevatedButton(
            onPressed: isProcessing ? null : approvePayment,
            style: ElevatedButton.styleFrom(
              backgroundColor: yellow,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text(
              'Setujui Pembayaran',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: isProcessing ? null : rejectPayment,
            style: OutlinedButton.styleFrom(
              foregroundColor: yellow,
              side: const BorderSide(color: yellow),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text('Tolak Pembayaran'),
          ),
          if (isProcessing)
            const Padding(
              padding: EdgeInsets.all(12),
              child: Center(
                child: CircularProgressIndicator(color: yellow),
              ),
            ),
        ],
      ],
    );
  }
}
