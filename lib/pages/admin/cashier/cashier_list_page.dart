import 'package:flutter/material.dart';
import 'package:frontend_asas/service/api.dart';
import 'cashier_form_page.dart';

class CashierListPage extends StatefulWidget {
  const CashierListPage({super.key});

  @override
  State<CashierListPage> createState() => _CashierListPageState();
}

class _CashierListPageState extends State<CashierListPage> {
  static const Color primaryYellow = Color(0xFFEAB308);
  static const Color backgroundBlack = Color(0xFF121212);
  static const Color cardColor = Color(0xFF202020);

  List<dynamic> cashiers = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchCashiers();
  }

  Future<void> fetchCashiers() async {
    setState(() => isLoading = true);

    try {
      final response = await ApiService.getCashiers();

      if (!mounted) return;

      setState(() {
        cashiers = response['data'] ?? [];
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengambil data kasir: $e')),
      );
    }
  }

  Future<void> changeCashierStatus(Map<String, dynamic> cashier) async {
    final int id = int.parse(cashier['idUser'].toString());
    final bool isActive = cashier['statusAktif'] == 1;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cardColor,
          title: Text(
            isActive ? 'Nonaktifkan Akun?' : 'Aktifkan Akun?',
            style: const TextStyle(
              color: primaryYellow,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Apakah kamu yakin ingin ${isActive ? 'menonaktifkan' : 'mengaktifkan'} akun kasir ${cashier['name']}?',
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
      await ApiService.updateCashierStatus(
        id,
        isActive ? 0 : 1,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Status akun kasir berhasil diubah')),
      );

      fetchCashiers();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengubah status akun: $e')),
      );
    }
  }

  Future<void> openCashierForm() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const CashierFormPage(),
      ),
    );

    if (result == true) {
      fetchCashiers();
    }
  }

  Widget buildCashierCard(Map<String, dynamic> cashier) {
    final bool isActive = cashier['statusAktif'] == 1;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 55,
                height: 55,
                decoration: BoxDecoration(
                  color: primaryYellow.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.person,
                  color: primaryYellow,
                  size: 30,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cashier['name'] ?? '-',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      cashier['email'] ?? '-',
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: isActive
                      ? Colors.green.withOpacity(0.15)
                      : Colors.red.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isActive ? 'Aktif' : 'Nonaktif',
                  style: TextStyle(
                    color: isActive ? Colors.greenAccent : Colors.redAccent,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Telepon: ${cashier['no_telepon'] ?? '-'}',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
          ),

          const SizedBox(height: 14),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => changeCashierStatus(cashier),
              icon: Icon(
                isActive ? Icons.person_off : Icons.person,
                size: 18,
              ),
              label: Text(
                isActive ? 'Nonaktifkan Akun' : 'Aktifkan Akun',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryYellow,
                foregroundColor: Colors.black,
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
      backgroundColor: backgroundBlack,
      appBar: AppBar(
        backgroundColor: backgroundBlack,
        foregroundColor: Colors.white,
        title: const Text(
          'Manajemen Akun Kasir',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: primaryYellow,
        foregroundColor: Colors.black,
        onPressed: openCashierForm,
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: fetchCashiers,
        color: primaryYellow,
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(color: primaryYellow),
              )
            : cashiers.isEmpty
                ? ListView(
                    children: const [
                      SizedBox(height: 180),
                      Center(
                        child: Text(
                          'Belum ada akun kasir',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: cashiers.length,
                    itemBuilder: (context, index) {
                      return buildCashierCard(
                        Map<String, dynamic>.from(cashiers[index]),
                      );
                    },
                  ),
      ),
    );
  }
}