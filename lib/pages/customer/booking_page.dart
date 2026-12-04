
import 'package:flutter/material.dart';
import 'package:frontend_asas/pages/customer/payment_page.dart';
import '../../service/api.dart';

class BookingPage extends StatefulWidget {
  final Map<String, dynamic> service;

  const BookingPage({
    super.key,
    required this.service,
  });

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  // Warna aplikasi
  static const Color backgroundColor = Color(0xFF080808);
  static const Color cardColor = Color(0xFF191919);
  static const Color accentColor = Color(0xFFEAB308);
  static const Color primaryText = Color(0xFFF5F5F5);
  static const Color secondaryText = Color(0xFF999999);

  // Data barber
  List<Map<String, dynamic>> barbers = [];
  int? selectedBarberId;

  bool isLoadingBarbers = true;
  String? barberError;

  // Data tanggal dan jam
  DateTime? selectedDate;
  String? selectedTime;

  List<Map<String, dynamic>> availableSlots = [];

  bool isLoadingSlots = false;
  String? slotError;

  // Status proses booking
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    getBarbers();
  }

  // Mengambil daftar barber dari backend
  Future<void> getBarbers() async {
    try {
      final response = await ApiService.get('/barbers');

      final List data = response['data'];

      final result = data
          .map((item) => Map<String, dynamic>.from(item))
          .where((barber) => barber['statusAktif'] == 1)
          .toList();

      if (!mounted) return;

      setState(() {
        barbers = result;
        isLoadingBarbers = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingBarbers = false;
        barberError = e.toString();
      });
    }
  }

  // Memilih tanggal booking
  Future<void> selectDate() async {
    final today = DateTime.now();

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? today,
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: today.add(const Duration(days: 30)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: accentColor,
              surface: cardColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate == null || !mounted) return;

    setState(() {
      selectedDate = pickedDate;
      selectedTime = null;
      availableSlots = [];
      slotError = null;
    });

    await getAvailableSlots();
  }

  // Mengubah tanggal menjadi format yyyy-MM-dd
  String get formattedDate {
    if (selectedDate == null) return '';

    final date = selectedDate!;

    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  // Mengambil jadwal tersedia dari backend
  Future<void> getAvailableSlots() async {
    if (selectedBarberId == null || selectedDate == null) {
      return;
    }

    setState(() {
      isLoadingSlots = true;
      slotError = null;
      selectedTime = null;
      availableSlots = [];
    });

    try {
      final response = await ApiService.get(
        '/bookings/available-slots'
        '?idPegawai=$selectedBarberId'
        '&idLayanan=${widget.service['idLayanan']}'
        '&tanggal=$formattedDate',
      );

      final List slots = response['data']['slots'];

      final result = slots
          .map((slot) => Map<String, dynamic>.from(slot))
          .where((slot) => slot['tersedia'] == true)
          .toList();

      if (!mounted) return;

      setState(() {
        availableSlots = result;
        isLoadingSlots = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingSlots = false;
        slotError = e.toString();
      });
    }
  }

  // Memilih barber
  void selectBarber(int barberId) {
    setState(() {
      selectedBarberId = barberId;
      selectedTime = null;
      availableSlots = [];
      slotError = null;
    });

    if (selectedDate != null) {
      getAvailableSlots();
    }
  }

  // Mengirim booking ke backend
  Future<void> submitBooking() async {
    if (selectedBarberId == null ||
        selectedDate == null ||
        selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih barber, tanggal, dan jam terlebih dahulu.'),
        ),
      );
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    try {
      final response = await ApiService.post(
        '/bookings',
        body: {
          'idPegawai': selectedBarberId,
          'idLayanan': widget.service['idLayanan'],
          'tanggalPemesanan': formattedDate,
          'jamMulai': selectedTime,
        },
      );

      if (!mounted) return;

      final bookingData = Map<String, dynamic>.from(response['data']);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => PaymentPage(
            booking: bookingData,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Booking gagal: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  // Format harga menjadi Rupiah
  String formatRupiah(dynamic price) {
    final number = double.tryParse(price.toString()) ?? 0;
    final formatted = number.toInt().toString();

    final result = formatted.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp$result';
  }

  // Bagian informasi layanan
  Widget buildServiceCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'SELECTED SERVICE',
            style: TextStyle(
              color: accentColor,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            widget.service['namaLayanan']?.toString() ?? '-',
            style: const TextStyle(
              color: primaryText,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.access_time,
                color: secondaryText,
                size: 17,
              ),
              const SizedBox(width: 6),
              Text(
                '${widget.service['durasiMenit']} menit',
                style: const TextStyle(color: secondaryText),
              ),
              const SizedBox(width: 20),
              const Icon(
                Icons.payments_outlined,
                color: secondaryText,
                size: 17,
              ),
              const SizedBox(width: 6),
              Text(
                formatRupiah(widget.service['harga']),
                style: const TextStyle(
                  color: primaryText,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Bagian daftar barber
  Widget buildBarberList() {
    if (isLoadingBarbers) {
      return const Center(
        child: CircularProgressIndicator(color: accentColor),
      );
    }

    if (barberError != null) {
      return Text(
        'Gagal mengambil data barber: $barberError',
        style: const TextStyle(color: Colors.red),
      );
    }

    if (barbers.isEmpty) {
      return const Text(
        'Belum ada barber yang tersedia.',
        style: TextStyle(color: secondaryText),
      );
    }

    return Column(
      children: barbers.map((barber) {
        final barberId = barber['idPegawai'];
        final isSelected = selectedBarberId == barberId;
        final photoUrl = barber['fotoUrl']?.toString();

        return GestureDetector(
          onTap: () => selectBarber(barberId),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected ? accentColor : Colors.transparent,
                width: 2,
              ),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: photoUrl != null && photoUrl.isNotEmpty
                      ? Image.network(
                          photoUrl,
                          width: 65,
                          height: 65,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return barberPlaceholder();
                          },
                        )
                      : barberPlaceholder(),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        barber['namaPegawai']?.toString() ?? '-',
                        style: const TextStyle(
                          color: primaryText,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        barber['deskripsi']?.toString() ??
                            'Barber CukurIn',
                        style: const TextStyle(
                          color: secondaryText,
                          fontSize: 12,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Icon(
                  isSelected
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: isSelected ? accentColor : secondaryText,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // Foto pengganti jika foto barber tidak tersedia
  Widget barberPlaceholder() {
    return Container(
      width: 65,
      height: 65,
      color: Colors.grey.shade800,
      child: const Icon(
        Icons.person,
        color: secondaryText,
        size: 35,
      ),
    );
  }

  // Tombol memilih tanggal
  Widget buildDatePicker() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: selectDate,
        icon: const Icon(
          Icons.calendar_month,
          color: accentColor,
        ),
        label: Text(
          selectedDate == null
              ? 'Choose Date'
              : '${selectedDate!.day.toString().padLeft(2, '0')}/'
                  '${selectedDate!.month.toString().padLeft(2, '0')}/'
                  '${selectedDate!.year}',
          style: const TextStyle(color: primaryText),
        ),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          side: const BorderSide(color: accentColor),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  // Daftar pilihan jam tersedia
  Widget buildTimeSlots() {
    if (selectedBarberId == null) {
      return const Text(
        'Pilih barber terlebih dahulu.',
        style: TextStyle(color: secondaryText),
      );
    }

    if (selectedDate == null) {
      return const Text(
        'Pilih tanggal terlebih dahulu.',
        style: TextStyle(color: secondaryText),
      );
    }

    if (isLoadingSlots) {
      return const Center(
        child: CircularProgressIndicator(color: accentColor),
      );
    }

    if (slotError != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Gagal mengambil jadwal: $slotError',
            style: const TextStyle(color: Colors.red),
          ),
          TextButton(
            onPressed: getAvailableSlots,
            child: const Text(
              'Coba lagi',
              style: TextStyle(color: accentColor),
            ),
          ),
        ],
      );
    }

    if (availableSlots.isEmpty) {
      return const Text(
        'Tidak ada jadwal tersedia pada tanggal ini.',
        style: TextStyle(color: secondaryText),
      );
    }

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: availableSlots.map((slot) {
        final time = slot['jamMulai'].toString();
        final isSelected = selectedTime == time;

        return ChoiceChip(
          label: Text(time),
          selected: isSelected,
          onSelected: (selected) {
            setState(() {
              selectedTime = selected ? time : null;
            });
          },
          selectedColor: accentColor,
          backgroundColor: cardColor,
          labelStyle: TextStyle(
            color: isSelected ? Colors.black : primaryText,
            fontWeight: FontWeight.bold,
          ),
          side: BorderSide(
            color: isSelected ? accentColor : Colors.grey.shade800,
          ),
        );
      }).toList(),
    );
  }

  // Judul setiap bagian
  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Text(
        title,
        style: const TextStyle(
          color: primaryText,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        foregroundColor: primaryText,
        elevation: 0,
        title: const Text(
          'Book Appointment',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildServiceCard(),

            const SizedBox(height: 28),

            sectionTitle('SELECT BARBER'),
            buildBarberList(),

            const SizedBox(height: 20),

            sectionTitle('SELECT DATE'),
            buildDatePicker(),

            const SizedBox(height: 24),

            sectionTitle('SELECT TIME'),
            buildTimeSlots(),

            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: isSubmitting ? null : submitBooking,
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentColor,
                  foregroundColor: Colors.black,
                  disabledBackgroundColor: Colors.grey.shade700,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: isSubmitting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          color: Colors.black,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'CONFIRM BOOKING',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
