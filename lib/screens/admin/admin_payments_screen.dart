import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../config/api_config.dart';
import '../../models/payment_model.dart';
import '../../services/api_service.dart';
import '../../services/payment_service.dart';

class AdminPaymentsScreen extends StatefulWidget {
  const AdminPaymentsScreen({super.key});

  @override
  State<AdminPaymentsScreen> createState() => _AdminPaymentsScreenState();
}

class _AdminPaymentsScreenState extends State<AdminPaymentsScreen> {
  final PaymentService _service = PaymentService();
  final ApiService _apiService = ApiService();
  List<Payment> _payments = [];
  bool _isLoading = true;
  String? _error;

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
      final payments = await _service.getAllPayments();
      if (!mounted) return;
      setState(() {
        _payments = payments;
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

  Future<void> _verify(Payment payment, bool approve) async {
    final note = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(approve ? 'Setujui pembayaran?' : 'Tolak pembayaran?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pesanan #${payment.rentalId}'),
            const SizedBox(height: 12),
            TextField(
              controller: note,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: approve
                ? null
                : FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            child: Text(approve ? 'Setujui' : 'Tolak'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      try {
        await _service.verifyPayment(
          id: payment.id,
          approve: approve,
          catatan: note.text.trim().isEmpty ? null : note.text.trim(),
        );
        _showMessage(
          approve ? 'Pembayaran berhasil disetujui.' : 'Pembayaran ditolak.',
        );
        await _load();
      } catch (error) {
        _showMessage(error.toString().replaceFirst('Exception: ', ''));
      }
    }
    note.dispose();
  }

  Future<void> _showProof(Payment payment) async {
    final token = await _apiService.getToken();
    if (!mounted) return;
    final url = '${ApiConfig.payments}/${payment.id}/proof';
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Bukti pembayaran #${payment.id}'),
        content: SizedBox(
          width: 520,
          height: 480,
          child: Image.network(
            url,
            headers: token == null ? null : {'Authorization': 'Bearer $token'},
            fit: BoxFit.contain,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return const Center(child: CircularProgressIndicator());
            },
            errorBuilder: (_, __, ___) =>
                const Center(child: Text('Bukti pembayaran tidak tersedia.')),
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

  Color _statusColor(String status) {
    switch (status) {
      case 'disetujui':
        return const Color(0xFF2D6A4F);
      case 'ditolak':
        return Colors.red.shade700;
      default:
        return const Color(0xFFAD772A);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F4F0),
      appBar: AppBar(
        title: const Text('Verifikasi pembayaran'),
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
          ? _PaymentError(message: _error!, onRetry: _load)
          : RefreshIndicator(
              onRefresh: _load,
              child: _payments.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 100),
                        Center(child: Text('Belum ada pembayaran.')),
                      ],
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _payments.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final payment = _payments[index];
                        final pending = payment.statusPembayaran == 'menunggu';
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
                                      Icons.payments_outlined,
                                      color: Color(0xFF38634F),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        'Pembayaran #${payment.id} · Pesanan #${payment.rentalId}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    _PaymentStatus(
                                      label: payment.statusText,
                                      color: _statusColor(
                                        payment.statusPembayaran,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 9),
                                Text('Metode: ${payment.metodePembayaran}'),
                                if (payment.userName?.isNotEmpty == true)
                                  Text('Pelanggan: ${payment.userName}'),
                                if (payment.totalHarga != null)
                                  Text(
                                    'Tagihan: ${NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(payment.totalHarga)}',
                                  ),
                                Text(
                                  DateFormat(
                                    'd MMM yyyy, HH:mm',
                                  ).format(payment.tanggalPembayaran.toLocal()),
                                  style: const TextStyle(color: Colors.black54),
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    OutlinedButton.icon(
                                      onPressed: () => _showProof(payment),
                                      icon: const Icon(
                                        Icons.receipt_long_outlined,
                                      ),
                                      label: const Text('Lihat bukti'),
                                    ),
                                    if (pending) ...[
                                      OutlinedButton.icon(
                                        onPressed: () =>
                                            _verify(payment, false),
                                        icon: const Icon(Icons.close_rounded),
                                        label: const Text('Tolak'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.red.shade700,
                                        ),
                                      ),
                                      FilledButton.icon(
                                        onPressed: () => _verify(payment, true),
                                        icon: const Icon(Icons.check_rounded),
                                        label: const Text('Setujui'),
                                      ),
                                    ],
                                  ],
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

class _PaymentStatus extends StatelessWidget {
  const _PaymentStatus({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _PaymentError extends StatelessWidget {
  const _PaymentError({required this.message, required this.onRetry});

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
