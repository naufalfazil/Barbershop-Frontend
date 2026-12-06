import 'package:flutter/material.dart';
import 'package:frontend_asas/service/api.dart';
import 'service_form_page.dart';

class ServiceListPage extends StatefulWidget {
  const ServiceListPage({super.key});

  @override
  State<ServiceListPage> createState() => _ServiceListPageState();
}

class _ServiceListPageState extends State<ServiceListPage> {
  static const Color primaryYellow = Color(0xFFEAB308);
  static const Color backgroundBlack = Color(0xFF121212);
  static const Color cardColor = Color(0xFF202020);

  List<dynamic> services = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchServices();
  }

  Future<void> fetchServices() async {
    setState(() => isLoading = true);

    try {
      final response = await ApiService.getServicesForAdmin();

      if (!mounted) return;

      setState(() {
        services = response['data'] ?? [];
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengambil data layanan: $e')),
      );
    }
  }

  Future<void> changeServiceStatus(Map<String, dynamic> service) async {
    final int id = service['idLayanan'];
    final String currentStatus = service['status'];
    final bool isPublished = currentStatus == 'published';

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cardColor,
          title: Text(
            isPublished ? 'Sembunyikan Layanan?' : 'Publish Layanan?',
            style: const TextStyle(
              color: primaryYellow,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            isPublished
                ? 'Layanan "${service['namaLayanan']}" tidak akan ditampilkan kepada customer.'
                : 'Layanan "${service['namaLayanan']}" akan ditampilkan kepada customer.',
            style: const TextStyle(color: Colors.white),
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(
                side: const BorderSide(color: primaryYellow),
              ),
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text(
                'Kembali',
                style: TextStyle(
                  color: primaryYellow,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryYellow,
                foregroundColor: Colors.black,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Ya, Lanjutkan',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      final newStatus = isPublished ? 'unavailable' : 'published';

      await ApiService.updateServiceStatus(id, newStatus);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Status layanan berhasil diubah')),
      );

      fetchServices();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengubah status layanan: $e')),
      );
    }
  }

  Future<void> openServiceForm({Map<String, dynamic>? service}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ServiceFormPage(service: service),
      ),
    );

    if (result == true) {
      fetchServices();
    }
  }

  Widget _emptyServicePhoto() {
  return Container(
    color: const Color(0xFF303030),
    child: const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.content_cut,
            color: Colors.white38,
            size: 40,
          ),
        ],
      ),
    ),
  );
}

  Widget buildServiceCard(Map<String, dynamic> service) {
  final bool isPublished = service['status'] == 'published';
  final String? fotoUrl = service['fotoUrl']?.toString();

  return Container(
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: cardColor,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // FOTO LAYANAN DI SEBELAH KIRI
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 105,
                height: 105,
                child: fotoUrl != null && fotoUrl.isNotEmpty
                    ? Image.network(
                        fotoUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            _emptyServicePhoto(),
                      )
                    : _emptyServicePhoto(),
              ),
            ),

            const SizedBox(width: 14),

            // INFORMASI LAYANAN DI SEBELAH KANAN
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          service['namaLayanan'] ?? '-',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isPublished
                              ? Colors.green.withOpacity(0.15)
                              : Colors.red.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          isPublished ? 'Published' : 'Unavailable',
                          style: TextStyle(
                            color: isPublished
                                ? Colors.greenAccent
                                : Colors.redAccent,
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Rp ${service['harga'] ?? '0'}',
                    style: const TextStyle(
                      color: primaryYellow,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    'Durasi: ${service['durasiMenit'] ?? 0} menit',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),

                  if ((service['deskripsi'] ?? '').toString().isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      service['deskripsi'],
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // TOMBOL AKSI
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => openServiceForm(service: service),
                icon: const Icon(Icons.edit, size: 18),
                label: const Text('Edit', style: TextStyle(fontWeight: FontWeight.bold),),
                style: OutlinedButton.styleFrom(
                  foregroundColor: primaryYellow,
                  side: const BorderSide(color: primaryYellow),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => changeServiceStatus(service),
                icon: Icon(
                  isPublished ? Icons.visibility_off : Icons.visibility,
                  size: 18,
                ),
                label: Text(isPublished ? 'Hide' : 'Publish', style: TextStyle(fontWeight: FontWeight.bold),),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryYellow,
                  foregroundColor: Colors.black,
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundBlack,
      appBar: AppBar(
        backgroundColor: backgroundBlack,
        foregroundColor: Colors.white,
        title: const Text(
          'Manajemen Layanan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: primaryYellow,
        foregroundColor: Colors.black,
        onPressed: () => openServiceForm(),
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: fetchServices,
        color: primaryYellow,
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(color: primaryYellow),
              )
            : services.isEmpty
                ? ListView(
                    children: const [
                      SizedBox(height: 180),
                      Center(
                        child: Text(
                          'Belum ada layanan',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: services.length,
                    itemBuilder: (context, index) {
                      return buildServiceCard(
                        Map<String, dynamic>.from(services[index]),
                      );
                    },
                  ),
      ),
    );
  }
}