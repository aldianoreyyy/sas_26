import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/rental_model.dart';
import '../../models/return_model.dart';
import '../../services/rental_service.dart';
import '../../services/return_service.dart';

class AdminReturnsScreen extends StatefulWidget {
  const AdminReturnsScreen({super.key});

  @override
  State<AdminReturnsScreen> createState() => _AdminReturnsScreenState();
}

class _AdminReturnsScreenState extends State<AdminReturnsScreen> {
  final ReturnService _returnService = ReturnService();
  final RentalService _rentalService = RentalService();
  List<Return> _returns = [];
  List<Rental> _rentals = [];
  bool _isLoading = true;
  String? _error;

  List<Rental> get _eligibleRentals => _rentals
      .where(
        (rental) =>
            rental.statusPesanan == 'sedang_disewa' ||
            rental.statusPesanan == 'menunggu_pengembalian',
      )
      .where((rental) => !_returns.any((entry) => entry.rentalId == rental.id))
      .toList();

  Rental? _findRental(int id) {
    for (final rental in _rentals) {
      if (rental.id == id) return rental;
    }
    return null;
  }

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
      final results = await Future.wait<Object>([
        _returnService.getAllReturns(),
        _rentalService.getAllRentals(),
      ]);
      if (!mounted) return;
      setState(() {
        _returns = results[0] as List<Return>;
        _rentals = results[1] as List<Rental>;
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

  Future<void> _recordReturn() async {
    final eligibleRentals = _eligibleRentals;
    if (eligibleRentals.isEmpty) {
      _showMessage('Tidak ada pesanan yang menunggu pengembalian.');
      return;
    }

    final formKey = GlobalKey<FormState>();
    final condition = TextEditingController();
    final notes = TextEditingController();
    int rentalId = eligibleRentals.first.id;
    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Catat pengembalian alat'),
          content: SizedBox(
            width: 440,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<int>(
                      value: rentalId,
                      decoration: const InputDecoration(
                        labelText: 'Pesanan rental',
                      ),
                      items: eligibleRentals
                          .map(
                            (rental) => DropdownMenuItem(
                              value: rental.id,
                              child: Text(
                                '#${rental.id} · ${rental.userName ?? 'Pelanggan ${rental.userId}'}',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => rentalId = value);
                        }
                      },
                    ),
                    TextFormField(
                      controller: condition,
                      decoration: const InputDecoration(
                        labelText: 'Kondisi alat',
                        hintText: 'Contoh: lengkap dan kondisi baik',
                      ),
                      maxLines: 3,
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Kondisi alat wajib diisi'
                          : null,
                    ),
                    TextFormField(
                      controller: notes,
                      decoration: const InputDecoration(
                        labelText: 'Catatan (opsional)',
                      ),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Simpan pengembalian'),
            ),
          ],
        ),
      ),
    );

    if (submitted == true) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Selesaikan pengembalian?'),
          content: const Text(
            'Pesanan akan ditandai selesai dan stok alat dikembalikan ke inventaris.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Periksa lagi'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Catat pengembalian'),
            ),
          ],
        ),
      );
      if (confirmed == true) {
        try {
          await _returnService.createReturn(
            rentalId: rentalId,
            kondisiAlat: condition.text.trim(),
            denda: 0,
            catatan: notes.text.trim().isEmpty ? null : notes.text.trim(),
          );
          _showMessage(
            'Pengembalian dicatat. Stok alat telah dikembalikan ke inventaris.',
          );
          await _load();
        } catch (error) {
          _showMessage(error.toString().replaceFirst('Exception: ', ''));
        }
      }
    }
    condition.dispose();
    notes.dispose();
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
        title: const Text('Pengembalian'),
        backgroundColor: const Color(0xFFF5F4F0),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: _isLoading ? null : _load,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isLoading ? null : _recordReturn,
        icon: const Icon(Icons.assignment_returned_outlined),
        label: const Text('Catat pengembalian'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? _ReturnError(message: _error!, onRetry: _load)
          : RefreshIndicator(
              onRefresh: _load,
              child: _returns.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 100),
                        Center(child: Text('Belum ada data pengembalian.')),
                      ],
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                      itemCount: _returns.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final entry = _returns[index];
                        final rental = _findRental(entry.rentalId);
                        return Card(
                          color: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: const BorderSide(color: Color(0xFFE8E9E3)),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(16),
                            leading: const CircleAvatar(
                              backgroundColor: Color(0xFFEAF0EB),
                              child: Icon(
                                Icons.assignment_returned_outlined,
                                color: Color(0xFF38634F),
                              ),
                            ),
                            title: Text(
                              'Pesanan #${entry.rentalId}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 5),
                              child: Text(
                                '${rental?.userName ?? 'Pelanggan'} · ${DateFormat('d MMM yyyy').format(entry.tanggalPengembalian.toLocal())}\n${entry.kondisiAlat}${entry.catatan?.isNotEmpty == true ? '\nCatatan: ${entry.catatan}' : ''}',
                              ),
                            ),
                            isThreeLine: true,
                            trailing: const Icon(
                              Icons.check_circle_outline_rounded,
                              color: Color(0xFF2D6A4F),
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}

class _ReturnError extends StatelessWidget {
  const _ReturnError({required this.message, required this.onRetry});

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
