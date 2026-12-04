
import 'package:flutter/material.dart';
import 'package:frontend_asas/pages/cashier/payment_detail_page.dart';
import '../../service/api.dart';

class PaymentVerificationPage extends StatefulWidget {
  const PaymentVerificationPage({super.key});

  @override
  State<PaymentVerificationPage> createState() =>
      _PaymentVerificationPageState();
}

class _PaymentVerificationPageState
    extends State<PaymentVerificationPage> {
  static const Color primaryYellow = Color(0xFFEAB308);
  static const Color backgroundBlack = Color(0xFF121212);

  List<dynamic> payments = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchPendingPayments();
  }

  Future<void> fetchPendingPayments() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await ApiService.getPendingPayments();

      if (!mounted) return;

      setState(() {
        payments = List<dynamic>.from(response['data'] ?? []);
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
        isLoading = false;
      });
    }
  }

  String formatRupiah(dynamic amount) {
    final value = double.tryParse(amount.toString()) ?? 0;

    return 'Rp${value.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    )}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundBlack,
      appBar: AppBar(
        backgroundColor: backgroundBlack,
        foregroundColor: Colors.white,
        title: const Text(
          'Payment Verification',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: fetchPendingPayments,
        color: primaryYellow,
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: primaryYellow,
                ),
              )
            : errorMessage != null
                ? ListView(
                    children: [
                      const SizedBox(height: 100),
                      Center(
                        child: Text(
                          errorMessage!,
                          style: const TextStyle(color: Colors.red),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Center(
                        child: TextButton(
                          onPressed: fetchPendingPayments,
                          child: const Text(
                            'Coba Lagi',
                            style: TextStyle(color: primaryYellow),
                          ),
                        ),
                      ),
                    ],
                  )
                : payments.isEmpty
                    ? ListView(
                        children: const [
                          SizedBox(height: 140),
                          Icon(
                            Icons.inbox_outlined,
                            size: 65,
                            color: Colors.white38,
                          ),
                          SizedBox(height: 12),
                          Center(
                            child: Text(
                              'Belum ada pembayaran pending.',
                              style: TextStyle(color: Colors.white70),
                            ),
                          ),
                        ],
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: payments.length,
                        itemBuilder: (context, index) {
                          final payment = payments[index];

                          return Card(
                            color: const Color(0xFF242424),
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: primaryYellow.withOpacity(0.25),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          payment['kodePemesanan']
                                                  ?.toString() ??
                                              '-',
                                          style: const TextStyle(
                                            color: primaryYellow,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                      const Chip(
                                        side: BorderSide(color: primaryYellow),
                                        label: Text(
                                          'Pending',
                                          style: TextStyle(fontSize: 11),
                                        ),
                                        backgroundColor: primaryYellow,
                                        labelStyle: TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    payment['namaLayanan']?.toString() ??
                                        '-',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Tanggal: ${payment['tanggalPemesanan'] ?? '-'}',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                    ),
                                  ),
                                  Text(
                                    'Jam: ${payment['jamMulai'] ?? '-'} - ${payment['jamSelesai'] ?? '-'}',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                    ),
                                  ),
                                  Text(
                                    'Metode: ${payment['metodePembayaran'] ?? '-'}',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    formatRupiah(payment['jumlahBayar']),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: () async {
                                        final result = await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => PaymentDetailPage(
                                              idPembayaran: int.parse(
                                                payment['idPembayaran'].toString(),
                                              ),
                                            ),
                                          ),
                                        );
                                      
                                        if (result == true) {
                                          fetchPendingPayments();
                                        }
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: primaryYellow,
                                        foregroundColor: Colors.black,
                                      ),
                                      child: const Text(
                                        'Lihat Detail Pembayaran', style: TextStyle(fontWeight: FontWeight.bold,)
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
      ),
    );
  }
}
