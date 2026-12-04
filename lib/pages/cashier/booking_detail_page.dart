
import 'package:flutter/material.dart';
import '../../service/api.dart';

class BookingDetailPage extends StatefulWidget {
  final Map<String, dynamic> booking;

  const BookingDetailPage({
    super.key,
    required this.booking,
  });

  @override
  State<BookingDetailPage> createState() => _BookingDetailPageState();
}

class _BookingDetailPageState extends State<BookingDetailPage> {
  static const Color yellow = Color(0xFFEAB308);
  static const Color dark = Color(0xFF121212);

  late String currentStatus;
  bool isUpdating = false;

  @override
  void initState() {
    super.initState();
    currentStatus =
        widget.booking['statusPemesanan']?.toString() ?? '';
  }

  Future<void> updateStatus(String status, String title) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          title: Text(
            title,
            style: const TextStyle(
              color: yellow,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Apakah kamu yakin ingin mengubah status booking ini?',
            style: TextStyle(color: Colors.white),
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(
                side: BorderSide(
                  color: yellow
                )
              ),
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text(
                'Kembali',
                style: TextStyle(color: yellow, fontWeight: FontWeight.bold),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: yellow,
                foregroundColor: Colors.black,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Ya, Lanjutkan', style: TextStyle(fontWeight: FontWeight.bold),),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    setState(() => isUpdating = true);

    try {
      final idPemesanan =
          int.parse(widget.booking['idPemesanan'].toString());

      await ApiService.updateBookingStatus(
        idPemesanan: idPemesanan,
        statusPemesanan: status,
      );

      if (!mounted) return;

      setState(() {
        currentStatus = status;
        isUpdating = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Status booking berhasil diperbarui'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      setState(() => isUpdating = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui status: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final canUpdate = currentStatus == 'confirmed';

    return Scaffold(
      backgroundColor: dark,
      appBar: AppBar(
        backgroundColor: dark,
        foregroundColor: Colors.white,
        title: const Text('Booking Detail', style: TextStyle(fontWeight: FontWeight.bold),),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            widget.booking['kodePemesanan']?.toString() ?? '-',
            style: const TextStyle(
              color: yellow,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),

          detailRow('Customer', widget.booking['namaCustomer']),
          detailRow('Email', widget.booking['emailCustomer']),
          detailRow('Barber', widget.booking['namaBarber']),
          detailRow('Layanan', widget.booking['namaLayanan']),
          detailRow('Harga', widget.booking['hargaLayanan']),
          detailRow(
            'Durasi',
            '${widget.booking['durasiMenit'] ?? '-'} menit',
          ),
          detailRow('Tanggal', widget.booking['tanggalPemesanan']),
          detailRow('Jam Mulai', widget.booking['jamMulai']),
          detailRow('Jam Selesai', widget.booking['jamSelesai']),
          detailRow('Status', currentStatus),
          detailRow(
            'Jumlah Reschedule',
            widget.booking['jumlahReschedule'],
          ),

          const SizedBox(height: 28),

          if (canUpdate) ...[
            const Text(
              'Booking Action',
              style: TextStyle(
                color: yellow,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: isUpdating
                    ? null
                    : () => updateStatus(
                          'completed',
                          'Completed',
                        ),
                label: const Text('Completed', style: TextStyle(fontWeight: FontWeight.bold),),
                style: ElevatedButton.styleFrom(
                  backgroundColor: yellow,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: isUpdating
                    ? null
                    : () => updateStatus(
                          'no_show',
                          'No Show',
                        ),
                label: const Text('No Show'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: yellow,
                  side: const BorderSide(color: yellow),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: isUpdating
                    ? null
                    : () => updateStatus(
                          'canceled',
                          'Canceled',
                        ),
                label: const Text('Canceled', style: TextStyle(fontWeight: FontWeight.bold),),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.redAccent,
                  side: const BorderSide(color: Colors.redAccent),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),

            if (isUpdating) ...[
              const SizedBox(height: 16),
              const Center(
                child: CircularProgressIndicator(color: yellow),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget detailRow(String label, dynamic value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.white12),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(color: Colors.white54),
            ),
          ),
          Expanded(
            flex: 6,
            child: Text(
              value?.toString() ?? '-',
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
}
