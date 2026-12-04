import 'package:flutter/material.dart';
import 'package:frontend_asas/pages/cashier/booking_detail_page.dart';
import '../../service/api.dart';

class BookingListPage extends StatefulWidget {
  const BookingListPage({super.key});

  @override
  State<BookingListPage> createState() => _BookingListPageState();
}

class _BookingListPageState extends State<BookingListPage> {
  static const Color yellow = Color(0xFFEAB308);
  static const Color dark = Color(0xFF121212);

  List<dynamic> bookings = [];
  bool isLoading = true;
  String? errorMessage;
  String selectedFilter = 'All';

  final List<String> filters = [
    'All',
    'Awaiting Payment',
    'Awaiting Verification',
    'Confirmed',
    'Completed',
    'Canceled',
    'No Show',
  ];

  final Map<String, String> statusLabels = {
    'awaiting_payment': 'Awaiting Payment',
    'awaiting_verification': 'Awaiting Verification',
    'confirmed': 'Confirmed',
    'completed': 'Completed',
    'canceled': 'Canceled',
    'no_show': 'No Show',
  };

  @override
  void initState() {
    super.initState();
    fetchBookings();
  }

  Future<void> fetchBookings() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await ApiService.getAllBookings();

      if (!mounted) return;

      setState(() {
        bookings = List<dynamic>.from(response['data'] ?? []);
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

  List<dynamic> get filteredBookings {
    if (selectedFilter == 'All') return bookings;

    return bookings.where((booking) {
      final status = booking['statusPemesanan'];
      return statusLabels[status] == selectedFilter;
    }).toList();
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'confirmed':
        return Colors.greenAccent;
      case 'completed':
        return Colors.lightBlueAccent;
      case 'awaiting_payment':
      case 'awaiting_verification':
        return yellow;
      case 'no_show':
        return Colors.orange;
      case 'canceled':
        return Colors.redAccent;
      default:
        return Colors.white70;
    }
  }

  String formatRupiah(dynamic value) {
    final number = num.tryParse(value.toString()) ?? 0;
    return 'Rp ${number.toStringAsFixed(0)}';
  }

  Widget bookingCard(dynamic booking) {
    final status = booking['statusPemesanan']?.toString() ?? '';
    final statusLabel = statusLabels[status] ?? status;

    return Card(
      color: const Color(0xFF1E1E1E),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: yellow.withOpacity(0.3)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => BookingDetailPage(
                booking: Map<String, dynamic>.from(booking),
              ),
            ),
          );

          if (result == true) {
            fetchBookings();
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Kode booking dan status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      booking['kodePemesanan']?.toString() ?? '-',
                      style: const TextStyle(
                        color: yellow,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: getStatusColor(
                        booking['statusPemesanan'],
                      ).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      statusLabels[booking['statusPemesanan']] ??
                          booking['statusPemesanan']?.toString() ??
                          '-',
                      style: TextStyle(
                        color: getStatusColor(booking['statusPemesanan']),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Nama customer
              Text(
                booking['namaCustomer']?.toString() ?? '-',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              // Layanan
              detailText(
                Icons.content_cut,
                booking['namaLayanan']?.toString() ?? '-',
              ),

              const SizedBox(height: 6),

              // Barber
              detailText(
                Icons.person,
                booking['namaBarber']?.toString() ?? '-',
              ),

              const SizedBox(height: 6),

              // Tanggal
              detailText(
                Icons.calendar_today,
                booking['tanggalPemesanan']?.toString() ?? '-',
              ),

              const SizedBox(height: 6),

              // Jam booking
              detailText(
                Icons.access_time,
                '${booking['jamMulai'] ?? '-'} - ${booking['jamSelesai'] ?? '-'}',
              ),

              const SizedBox(height: 12),

              const Divider(color: Colors.white24),

              // Harga dan petunjuk
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Rp ${booking['hargaLayanan'] ?? 0}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const Row(
                    children: [
                      Text(
                        'view details',
                        style: TextStyle(color: yellow, fontSize: 12),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.arrow_forward_ios, color: yellow, size: 12),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget detailText(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: Colors.white54, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(value, style: const TextStyle(color: Colors.white70)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayedBookings = filteredBookings;

    return Scaffold(
      backgroundColor: dark,
      appBar: AppBar(
        backgroundColor: dark,
        foregroundColor: Colors.white,
        title: const Text(
          'Booking Data',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: [
          IconButton(
            onPressed: fetchBookings,
            icon: const Icon(Icons.refresh, color: Colors.white),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: yellow))
          : errorMessage != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: Colors.redAccent,
                    size: 40,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    errorMessage!,
                    style: const TextStyle(color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: fetchBookings,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              color: yellow,
              backgroundColor: const Color(0xFF1E1E1E),
              onRefresh: fetchBookings,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    'Total Bookings: ${bookings.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 16),

                  SizedBox(
                    height: 42,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: filters.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final filter = filters[index];
                        final isSelected = selectedFilter == filter;

                        return ChoiceChip(
                          label: Text(filter),
                          selected: isSelected,
                          onSelected: (_) {
                            setState(() {
                              selectedFilter = filter;
                            });
                          },
                          selectedColor: yellow,
                          backgroundColor: const Color(0xFF2A2A2A),
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.black : Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 20),

                  if (displayedBookings.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(30),
                      child: Center(
                        child: Text(
                          'Tidak ada booking pada kategori ini.',
                          style: TextStyle(color: Colors.white70),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  else
                    ...displayedBookings.map(bookingCard),
                ],
              ),
            ),
    );
  }
}
