import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/rental_model.dart';
import '../../services/rental_service.dart';

class AdminRentalsScreen extends StatefulWidget {
  const AdminRentalsScreen({super.key});

  @override
  State<AdminRentalsScreen> createState() => _AdminRentalsScreenState();
}

class _AdminRentalsScreenState extends State<AdminRentalsScreen> {
  final RentalService _service = RentalService();
  List<Rental> _rentals = [];
  bool _isLoading = true;
  String? _error;

  static const _statuses = <String, String>{
    'menunggu_pembayaran': 'Menunggu pembayaran',
    'menunggu_verifikasi': 'Menunggu verifikasi',
    'dikonfirmasi': 'Dikonfirmasi',
    'sedang_disewa': 'Sedang disewa',
    'menunggu_pengembalian': 'Menunggu pengembalian',
    'selesai': 'Selesai',
    'dibatalkan': 'Dibatalkan',
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final rentals = await _service.getAllRentals();
      if (!mounted) return;
      setState(() {
        _rentals = rentals;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _changeStatus(Rental rental, String status) async {
    if (rental.statusPesanan == status) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ubah status pesanan?'),
        content: Text(
          'Status pesanan #${rental.id} akan menjadi ${_statuses[status]}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ubah status'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _service.updateRentalStatus(rental.id, status);
      _showMessage('Status pesanan #${rental.id} diperbarui.');
      await _load();
    } catch (error) {
      _showMessage(error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _showDetails(Rental rental) async {
    final details = _service.getRentalDetails(rental.id);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Rincian pesanan #${rental.id}'),
        content: SizedBox(
          width: 440,
          child: FutureBuilder<List<RentalDetail>>(
            future: details,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const SizedBox(
                  height: 100,
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (snapshot.hasError) {
                return Text(
                  snapshot.error.toString().replaceFirst('Exception: ', ''),
                );
              }
              final items = snapshot.data ?? [];
              if (items.isEmpty) {
                return const Text('Rincian item tidak tersedia.');
              }
              return ListView.separated(
                shrinkWrap: true,
                itemCount: items.length,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(item.namaAlat ?? 'Alat #${item.equipmentId}'),
                    subtitle: Text(
                      '${item.jumlah} × ${NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(item.hargaSewa)}',
                    ),
                    trailing: Text(
                      NumberFormat.currency(
                        locale: 'id_ID',
                        symbol: 'Rp ',
                        decimalDigits: 0,
                      ).format(item.subtotal),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  );
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F4F0),
      appBar: AppBar(
        title: const Text('Pesanan penyewaan'),
        backgroundColor: const Color(0xFFF5F4F0),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: _isLoading ? null : _load,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? _RentalError(message: _error!, onRetry: _load)
          : RefreshIndicator(
              onRefresh: _load,
              child: _rentals.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 100),
                        Center(child: Text('Belum ada pesanan penyewaan.')),
                      ],
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _rentals.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final rental = _rentals[index];
                        final customer = rental.userName?.trim();
                        return Card(
                          color: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: const BorderSide(color: Color(0xFFE8E9E3)),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.receipt_long_rounded,
                                      color: Color(0xFF38634F),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        'Pesanan #${rental.id}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                    PopupMenuButton<String>(
                                      tooltip: 'Ubah status pesanan',
                                      onSelected: (status) =>
                                          _changeStatus(rental, status),
                                      itemBuilder: (_) => _statuses.entries
                                          .map(
                                            (entry) => PopupMenuItem(
                                              value: entry.key,
                                              child: Text(entry.value),
                                            ),
                                          )
                                          .toList(),
                                      child: Chip(
                                        label: Text(rental.statusText),
                                        avatar: const Icon(
                                          Icons.edit_outlined,
                                          size: 15,
                                        ),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  customer?.isNotEmpty == true
                                      ? customer!
                                      : 'Pelanggan #${rental.userId}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  '${DateFormat('d MMM yyyy').format(rental.tanggalMulai)} – ${DateFormat('d MMM yyyy').format(rental.tanggalSelesai)}',
                                  style: const TextStyle(color: Colors.black54),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  'Total: ${NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(rental.totalHarga)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF245744),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: TextButton.icon(
                                    onPressed: () => _showDetails(rental),
                                    icon: const Icon(Icons.list_alt_rounded),
                                    label: const Text('Lihat item pesanan'),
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

class _RentalError extends StatelessWidget {
  const _RentalError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
