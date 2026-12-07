import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/equipment_model.dart';
import '../../models/rental_model.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/equipment_service.dart';
import '../../services/rental_service.dart';
import 'admin_categories_screen.dart';
import 'admin_customers_screen.dart';
import 'admin_equipment_screen.dart';
import 'admin_payments_screen.dart';
import 'admin_rentals_screen.dart';
import 'admin_returns_screen.dart';
import '../../utils/app_theme.dart';
import '../auth/login_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final AuthService _authService = AuthService();
  final EquipmentService _equipmentService = EquipmentService();
  final RentalService _rentalService = RentalService();

  User? _user;
  List<Rental> _rentals = [];
  int _equipmentCount = 0;
  bool _isLoading = true;
  bool _hasLoadedData = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final results = await Future.wait<Object?>([
        _authService.getUserData(),
        _rentalService.getAllRentals(),
        _equipmentService.getAllEquipment(),
      ]);

      if (!mounted) return;
      setState(() {
        _user = results[0] as User?;
        _rentals = results[1] as List<Rental>;
        _equipmentCount = (results[2] as List<Equipment>).length;
        _isLoading = false;
        _hasLoadedData = true;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text('Sesi admin kamu akan diakhiri.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: AppTheme.errorColor),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirm != true) return;
    await _authService.logout();
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  int get _pendingCount => _rentals
      .where(
        (rental) =>
            rental.statusPesanan == 'menunggu_verifikasi' ||
            rental.statusPesanan == 'menunggu_pembayaran',
      )
      .length;

  int get _activeRentalCount => _rentals
      .where((rental) => rental.statusPesanan == 'sedang_disewa')
      .length;

  List<Rental> get _recentRentals {
    final rentals = [..._rentals];
    rentals.sort(
      (a, b) => (b.createdAt ?? b.tanggalMulai).compareTo(
        a.createdAt ?? a.tanggalMulai,
      ),
    );
    return rentals.take(4).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && !_hasLoadedData) {
      return const Scaffold(
        backgroundColor: Color(0xFFF5F4F0),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF245744)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F4F0),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final horizontalPadding = constraints.maxWidth < 500 ? 20.0 : 32.0;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    18,
                    horizontalPadding,
                    36,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 24),
                      _buildHero(),
                      const SizedBox(height: 30),
                      _buildSectionHeading(
                        'Ringkasan operasional',
                        'Pantau aktivitas penyewaan hari ini.',
                      ),
                      const SizedBox(height: 16),
                      _buildMetrics(constraints.maxWidth),
                      if (_loadError != null) ...[
                        const SizedBox(height: 16),
                        _buildErrorCard(),
                      ],
                      const SizedBox(height: 30),
                      _buildSectionHeading(
                        'Pesanan terbaru',
                        'Aktivitas penyewaan yang baru masuk.',
                      ),
                      const SizedBox(height: 16),
                      _buildRecentOrders(),
                      const SizedBox(height: 30),
                      _buildSectionHeading(
                        'Kelola sistem',
                        'Atur inventaris, pesanan, pembayaran, dan pelanggan.',
                      ),
                      const SizedBox(height: 16),
                      _buildManagementMenu(constraints.maxWidth),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final firstName = _user?.nama.trim().split(' ').first;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: Color(0xFFB88A4A),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'CAMP HUB  /  ADMIN',
                    style: AppTheme.labelText.copyWith(
                      color: const Color(0xFF8A7659),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              Text(
                'Dashboard',
                style: AppTheme.heading2.copyWith(
                  fontSize: 28,
                  color: const Color(0xFF182A23),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Selamat datang kembali, ${firstName == null || firstName.isEmpty ? 'Admin' : firstName}.',
                style: AppTheme.bodyMedium.copyWith(
                  color: const Color(0xFF78827D),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        _HeaderIconButton(
          tooltip: 'Muat ulang dashboard',
          icon: _isLoading
              ? Icons.hourglass_top_rounded
              : Icons.refresh_rounded,
          onPressed: _isLoading ? null : _loadDashboard,
        ),
        const SizedBox(width: 8),
        _HeaderIconButton(
          tooltip: 'Keluar',
          icon: Icons.logout_rounded,
          onPressed: _handleLogout,
        ),
      ],
    );
  }

  Widget _buildHero() {
    final name = _user?.nama.trim().split(' ').first;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF245744), Color(0xFF173B30)],
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF173B30).withValues(alpha: 0.18),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          children: [
            Positioned(
              right: -42,
              top: -88,
              child: _HeroOrb(size: 220, opacity: 0.06),
            ),
            Positioned(
              right: 56,
              bottom: -112,
              child: _HeroOrb(size: 190, opacity: 0.05),
            ),
            Padding(
              padding: const EdgeInsets.all(26),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.09),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.12),
                            ),
                          ),
                          child: Text(
                            'RUANG KENDALI',
                            style: AppTheme.captionText.copyWith(
                              color: const Color(0xFFE6D2A9),
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.3,
                            ),
                          ),
                        ),
                        const SizedBox(height: 17),
                        Text(
                          'Siap berpetualang,\n${name == null || name.isEmpty ? 'Admin' : name}.',
                          style: AppTheme.heading2.copyWith(
                            color: Colors.white,
                            fontSize: 25,
                            height: 1.15,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Kelola rental dan inventaris dalam satu tempat.',
                          style: AppTheme.bodySmall.copyWith(
                            color: Colors.white.withValues(alpha: 0.72),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE6D2A9).withValues(alpha: 0.13),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFE6D2A9).withValues(alpha: 0.35),
                      ),
                    ),
                    child: const Icon(
                      Icons.terrain_rounded,
                      color: Color(0xFFE6D2A9),
                      size: 31,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeading(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTheme.heading3.copyWith(
            color: const Color(0xFF21342C),
            fontSize: 20,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: AppTheme.bodySmall.copyWith(
            color: const Color(0xFF7E8882),
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildMetrics(double screenWidth) {
    final crossAxisCount = screenWidth >= 720 ? 4 : 2;
    final cards = [
      _MetricData(
        label: 'Total pesanan',
        value: _hasLoadedData ? '${_rentals.length}' : '—',
        icon: Icons.receipt_long_rounded,
        color: const Color(0xFF2D6A4F),
        note: 'Semua waktu',
      ),
      _MetricData(
        label: 'Perlu ditinjau',
        value: _hasLoadedData ? '$_pendingCount' : '—',
        icon: Icons.pending_actions_rounded,
        color: const Color(0xFFB88A4A),
        note: 'Menunggu proses',
      ),
      _MetricData(
        label: 'Sedang disewa',
        value: _hasLoadedData ? '$_activeRentalCount' : '—',
        icon: Icons.hiking_rounded,
        color: const Color(0xFF527A9A),
        note: 'Rental aktif',
      ),
      _MetricData(
        label: 'Jenis inventaris',
        value: _hasLoadedData ? '$_equipmentCount' : '—',
        icon: Icons.inventory_2_rounded,
        color: const Color(0xFF94725C),
        note: 'Peralatan tersedia',
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: cards.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: crossAxisCount == 4 ? 1.42 : 1.48,
      ),
      itemBuilder: (context, index) => _MetricCard(data: cards[index]),
    );
  }

  Widget _buildErrorCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8EE),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEED8B5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, color: Color(0xFF9B6A2F)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ringkasan belum bisa dimuat',
                  style: AppTheme.bodyMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF6D4A25),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _loadError ?? 'Periksa koneksi, lalu coba lagi.',
                  style: AppTheme.bodySmall.copyWith(
                    color: const Color(0xFF806B53),
                  ),
                ),
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: _isLoading ? null : _loadDashboard,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(_isLoading ? 'Memuat...' : 'Coba lagi'),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentOrders() {
    if (_loadError != null && !_hasLoadedData) {
      return _EmptyPanel(
        icon: Icons.cloud_off_rounded,
        title: 'Data belum tersedia',
        subtitle: 'Coba muat ulang untuk melihat pesanan terbaru.',
      );
    }

    final recentRentals = _recentRentals;
    if (recentRentals.isEmpty) {
      return _EmptyPanel(
        icon: Icons.inbox_rounded,
        title: 'Belum ada pesanan',
        subtitle: 'Pesanan baru akan muncul di sini.',
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE9E9E3)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF20352B).withValues(alpha: 0.035),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          for (var index = 0; index < recentRentals.length; index++)
            _RecentOrderTile(
              rental: recentRentals[index],
              isLast: index == recentRentals.length - 1,
            ),
        ],
      ),
    );
  }

  Widget _buildManagementMenu(double screenWidth) {
    final items = [
      (
        'Inventaris alat',
        'Tambah, edit, dan hapus alat',
        Icons.inventory_2_outlined,
        const AdminEquipmentScreen(),
      ),
      (
        'Kategori',
        'Atur kelompok peralatan',
        Icons.category_outlined,
        const AdminCategoriesScreen(),
      ),
      (
        'Pesanan',
        'Pantau dan ubah status rental',
        Icons.receipt_long_outlined,
        const AdminRentalsScreen(),
      ),
      (
        'Pembayaran',
        'Periksa bukti dan verifikasi',
        Icons.payments_outlined,
        const AdminPaymentsScreen(),
      ),
      (
        'Pelanggan',
        'Lihat data dan kontak pelanggan',
        Icons.people_outline_rounded,
        const AdminCustomersScreen(),
      ),
      (
        'Pengembalian',
        'Catat kondisi alat dan pulihkan stok',
        Icons.assignment_returned_outlined,
        const AdminReturnsScreen(),
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: screenWidth >= 760 ? 3 : 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: screenWidth >= 760 ? 2.25 : 1.7,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return _ManagementMenuCard(
          title: item.$1,
          subtitle: item.$2,
          icon: item.$3,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => item.$4),
          ),
        );
      },
    );
  }
}

class _ManagementMenuCard extends StatelessWidget {
  const _ManagementMenuCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE9E9E3)),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF0EB),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: const Color(0xFF38634F), size: 21),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF24362E),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF78827D),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF8A938D),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE7E8E2)),
      ),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        color: const Color(0xFF345747),
        padding: EdgeInsets.zero,
      ),
    );
  }
}

class _HeroOrb extends StatelessWidget {
  const _HeroOrb({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: opacity),
          width: 28,
        ),
      ),
    );
  }
}

class _MetricData {
  const _MetricData({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.note,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final String note;
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.data});

  final _MetricData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE9E9E3)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF20352B).withValues(alpha: 0.035),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: data.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(data.icon, color: data.color, size: 20),
              ),
              const Spacer(),
              Text(
                data.value,
                style: AppTheme.heading3.copyWith(
                  fontSize: 25,
                  color: const Color(0xFF1E3028),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            data.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.bodyMedium.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF293A32),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            data.note,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.captionText.copyWith(
              color: const Color(0xFF8B938E),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentOrderTile extends StatelessWidget {
  const _RecentOrderTile({required this.rental, required this.isLast});

  final Rental rental;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(rental.statusPesanan);
    final customerName = rental.userName?.trim().isNotEmpty == true
        ? rental.userName!.trim()
        : 'Pelanggan #${rental.userId}';
    final date = rental.createdAt ?? rental.tanggalMulai;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F4F0),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.local_mall_outlined,
                  color: Color(0xFF38634F),
                  size: 21,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.bodyMedium.copyWith(
                        color: const Color(0xFF26362F),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Pesanan #${rental.id}  ·  ${DateFormat('d MMM yyyy').format(date)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.captionText.copyWith(
                        color: const Color(0xFF818B85),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _StatusBadge(label: rental.statusText, color: statusColor),
            ],
          ),
          if (!isLast) ...[
            const SizedBox(height: 15),
            const Divider(height: 1, color: Color(0xFFF0F0EB)),
          ],
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'menunggu_pembayaran':
      case 'menunggu_verifikasi':
        return const Color(0xFFAD772A);
      case 'dikonfirmasi':
      case 'sedang_disewa':
        return const Color(0xFF2D6A4F);
      case 'selesai':
        return const Color(0xFF527A9A);
      case 'dibatalkan':
        return const Color(0xFFB34E4E);
      default:
        return const Color(0xFF707A74);
    }
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 132),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTheme.captionText.copyWith(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE9E9E3)),
      ),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFFF0F4F0),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: const Color(0xFF557765), size: 25),
          ),
          const SizedBox(height: 13),
          Text(
            title,
            style: AppTheme.bodyMedium.copyWith(
              fontWeight: FontWeight.w700,
              color: const Color(0xFF293A32),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppTheme.bodySmall.copyWith(color: const Color(0xFF828C86)),
          ),
        ],
      ),
    );
  }
}
