import 'package:flutter/material.dart';
import 'package:frontend_asas/pages/admin/barber/barber_form_page.dart';
import 'package:frontend_asas/service/api.dart';

class BarberListPage extends StatefulWidget {
  const BarberListPage({super.key});

  @override
  State<BarberListPage> createState() => _BarberListPageState();
}

class _BarberListPageState extends State<BarberListPage> {
  static const Color primaryYellow = Color(0xFFEAB308);
  static const Color backgroundBlack = Color(0xFF121212);


  List<dynamic> barbers = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchBarbers();
  }

  Future<void> openAddForm() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const BarberFormPage(),
      ),
    );

    if (result == true) {
      fetchBarbers();
    }
  }

  Future<void> openEditForm(Map<String, dynamic> barber) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BarberFormPage(barber: barber),
      ),
    );

    if (result == true) {
      fetchBarbers();
    }
  }

  // Mengambil semua data barber dari backend
  Future<void> fetchBarbers() async {
    try {
      final response = await ApiService.getBarbersForAdmin();

      if (!mounted) return;

      setState(() {
        barbers = response['data'] ?? [];
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengambil data barber: $e')),
      );
    }
  }

  // Mengubah status aktif barber
  Future<void> toggleBarberStatus(Map<String, dynamic> barber) async {
    final int id = barber['idPegawai'];
    final int currentStatus = barber['statusAktif'] == 1 ? 1 : 0;
    final int newStatus = currentStatus == 1 ? 0 : 1;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: Text(
          newStatus == 1 ? 'Aktifkan Barber' : 'Nonaktifkan Barber',
          style: const TextStyle(
            color: primaryYellow,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          newStatus == 1
              ? 'Apakah kamu yakin ingin mengaktifkan barber ${barber['namaPegawai']}?'
              : 'Apakah kamu yakin ingin menonaktifkan barber ${barber['namaPegawai']}?',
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
              foregroundColor: backgroundBlack,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Ya, Lanjutkan',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await ApiService.patch(
        '/barbers/$id/status',
        body: {'statusAktif': newStatus},
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newStatus == 1
                ? 'Barber berhasil diaktifkan'
                : 'Barber berhasil dinonaktifkan',
          ),
        ),
      );

      await fetchBarbers();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengubah status barber: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundBlack,
      appBar: AppBar(
        backgroundColor: backgroundBlack,
        foregroundColor: Colors.white,
        title: const Text(
          'Manajemen Barber',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.amber),
            )
          : RefreshIndicator(
              onRefresh: fetchBarbers,
              color: Colors.amber,
              child: barbers.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 150),
                        Center(
                          child: Text(
                            'Belum ada data barber',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: barbers.length,
                      itemBuilder: (context, index) {
                        final barber =
                            Map<String, dynamic>.from(barbers[index]);

                        final bool isActive =
                            barber['statusAktif'] == 1;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFF222222),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Colors.white12,
                            ),
                          ),
                          child: Row(
                            children: [
                              // Foto barber
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: barber['fotoUrl'] != null &&
                                        barber['fotoUrl']
                                            .toString()
                                            .isNotEmpty
                                    ? Image.network(
                                        barber['fotoUrl'],
                                        width: 75,
                                        height: 75,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                          return _photoPlaceholder();
                                        },
                                      )
                                    : _photoPlaceholder(),
                              ),

                              const SizedBox(width: 14),

                              // Informasi barber
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      barber['namaPegawai'] ?? '-',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      barber['deskripsi'] ??
                                          'Tidak ada deskripsi',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white60,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 8),

                                    // Badge status
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isActive
                                            ? primaryYellow.withValues(alpha: 0.2)
                                            : Colors.red.withValues(alpha: 0.2),
                                        borderRadius:
                                            BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        isActive ? 'Aktif' : 'Nonaktif',
                                        style: TextStyle(
                                          color: isActive
                                              ? primaryYellow
                                              : Colors.redAccent,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: primaryYellow,
                                        width: 0.3
                                      ),
                                      color: Color(0xFF292929),
                                      shape: BoxShape.circle,
                                    ),
                                    child: IconButton(
                                      tooltip: 'Edit barber',
                                      onPressed: () => openEditForm(barber),
                                      icon: const Icon(
                                        Icons.edit,
                                        color: primaryYellow,
                                      ),
                                    ),
                                  ),
                                  
                                  IconButton(
                                    tooltip: isActive ? 'Nonaktifkan barber' : 'Aktifkan barber',
                                    onPressed: () => toggleBarberStatus(barber),
                                    icon: Icon(
                                      isActive ? Icons.toggle_on : Icons.toggle_off,
                                      color: isActive ? primaryYellow : Colors.redAccent,
                                      size: 50,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.amber,
        foregroundColor: backgroundBlack,
        onPressed: openAddForm,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _photoPlaceholder() {
    return Container(
      width: 75,
      height: 75,
      color: Colors.white10,
      child: const Icon(
        Icons.person,
        color: Colors.white54,
        size: 35,
      ),
    );
  }
}