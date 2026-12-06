
import 'package:flutter/material.dart';
import 'package:frontend_asas/pages/admin/barber/barber_list_page.dart';
import 'package:frontend_asas/pages/admin/cashier/cashier_list_page.dart';
import 'package:frontend_asas/pages/admin/service/service_list_page.dart';
import 'package:frontend_asas/pages/login_page.dart';
import 'package:frontend_asas/service/api.dart';

class AdminHomePage extends StatefulWidget {
  final String userName;

  const AdminHomePage({
    super.key,
    required this.userName,
  });

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  static const Color primaryYellow = Color(0xFFEAB308);
  static const Color backgroundBlack = Color(0xFF121212);
  static const Color cardColor = Color(0xFF202020);

  bool isLoading = true;
  String? errorMessage;
  Map<String, dynamic> dashboardData = {};

  @override
  void initState() {
    super.initState();
    fetchDashboard();
  }

  Future<void> fetchDashboard() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await ApiService.getAdminDashboard();

      if (!mounted) return;

      if (response is! Map || response['data'] is! Map) {
        throw Exception('Format data dashboard tidak valid.');
      }

      setState(() {
        dashboardData =
            Map<String, dynamic>.from(response['data']);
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

  int getStat(String key) {
    return int.tryParse('${dashboardData[key] ?? 0}') ?? 0;
  }

  String getRevenue() {
    final value = double.tryParse(
          '${dashboardData['totalPendapatan'] ?? 0}',
        ) ??
        0;

    return 'Rp ${value.toStringAsFixed(0)}';
  }

  Future<void> handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF242424),
        title: const Text(
          'Konfirmasi Logout',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Apakah kamu yakin ingin keluar dari akun admin?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Logout',
              style: TextStyle(
                color: primaryYellow,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    try {
      await ApiService.logout();

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => LoginPage(),
        ),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal logout. Silakan coba lagi.'),
        ),
      );
    }
  }

  Widget buildStatCard({
    required String title,
    required String value,
    required String status,
    required IconData icon,
    bool highlight = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: highlight
              ? primaryYellow.withOpacity(0.65)
              : Colors.white12,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: primaryYellow.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  icon,
                  color: primaryYellow,
                  size: 21,
                ),
              ),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: highlight
                        ? primaryYellow.withOpacity(0.18)
                        : Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: highlight
                          ? primaryYellow
                          : Colors.white70,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildMenuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      color: cardColor,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Colors.white12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 8,
        ),
        leading: Container(
          width: 43,
          height: 43,
          decoration: BoxDecoration(
            color: primaryYellow.withOpacity(0.17),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: primaryYellow,
            size: 23,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: Colors.white70,
          size: 23,
        ),
        onTap: onTap,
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
        elevation: 0,
        title: const Text(
          'CukurIn - Admin',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Container(
              decoration: BoxDecoration(
                color: Color(0xFF292929),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                onPressed: handleLogout,
                icon: const Icon(Icons.logout,
                size: 19,),
                tooltip: 'Logout',
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: primaryYellow,
        backgroundColor: cardColor,
        onRefresh: fetchDashboard,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Halo, ${widget.userName}!',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Selamat datang di Dashboard Admin.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 25),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Ringkasan Dashboard',
                    style: TextStyle(
                      color: primaryYellow,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      color: Color(0xFF292929),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      onPressed: fetchDashboard,
                      icon: const Icon(
                        Icons.refresh,
                        color: primaryYellow,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              if (isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(30),
                    child: CircularProgressIndicator(
                      color: primaryYellow,
                    ),
                  ),
                )
              else if (errorMessage != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.redAccent,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Gagal memuat dashboard',
                        style: TextStyle(color: Colors.white),
                      ),
                      TextButton(
                        onPressed: fetchDashboard,
                        child: const Text(
                          'Coba Lagi',
                          style: TextStyle(color: primaryYellow),
                        ),
                      ),
                    ],
                  ),
                )
              else
                GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.60,
                  children: [
                    buildStatCard(
                      title: 'Total Booking',
                      value: '${getStat('totalBooking')}',
                      status: 'Semua',
                      icon: Icons.calendar_month,
                    ),
                    buildStatCard(
                      title: 'Booking Hari Ini',
                      value: '${getStat('bookingHariIni')}',
                      status: 'Hari Ini',
                      icon: Icons.event_available,
                    ),
                    buildStatCard(
                      title: 'Total Pendapatan',
                      value: getRevenue(),
                      status: 'Approved',
                      icon: Icons.account_balance_wallet,
                      highlight: true,
                    ),
                    buildStatCard(
                      title: 'Jumlah Customer',
                      value: '${getStat('totalCustomer')}',
                      status: 'Terdaftar',
                      icon: Icons.people,
                    ),
                    buildStatCard(
                      title: 'Jumlah Barber',
                      value: '${getStat('totalBarber')}',
                      status: 'Aktif',
                      icon: Icons.content_cut,
                    ),
                    buildStatCard(
                      title: 'Jumlah Layanan',
                      value: '${getStat('totalLayanan')}',
                      status: 'Published',
                      icon: Icons.spa,
                    ),
                  ],
                ),

              const SizedBox(height: 25),

              const Text(
                'Menu Admin',
                style: TextStyle(
                  color: primaryYellow,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),

              buildMenuCard(
                icon: Icons.content_cut,
                title: 'Manajemen Barber',
                subtitle: 'Kelola data dan status barber',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const BarberListPage(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),

              buildMenuCard(
                icon: Icons.spa,
                title: 'Manajemen Layanan',
                subtitle: 'Kelola nama, harga, dan durasi layanan',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ServiceListPage(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),

              buildMenuCard(
                icon: Icons.manage_accounts,
                title: 'Manajemen Akun Kasir',
                subtitle: 'Kelola akun dan status kasir',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CashierListPage(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
