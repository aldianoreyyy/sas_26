import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../models/category_model.dart';
import '../../models/equipment_model.dart';
import '../../services/equipment_service.dart';

class AdminEquipmentScreen extends StatefulWidget {
  const AdminEquipmentScreen({super.key});

  @override
  State<AdminEquipmentScreen> createState() => _AdminEquipmentScreenState();
}

class _AdminEquipmentScreenState extends State<AdminEquipmentScreen> {
  final EquipmentService _service = EquipmentService();
  final ImagePicker _imagePicker = ImagePicker();
  List<Equipment> _equipment = [];
  List<Category> _categories = [];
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
      final results = await Future.wait([
        _service.getAllEquipment(),
        _service.getAllCategories(),
      ]);
      if (!mounted) return;
      setState(() {
        _equipment = results[0] as List<Equipment>;
        _categories = results[1] as List<Category>;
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

  Future<void> _editEquipment([Equipment? existing]) async {
    if (_categories.isEmpty) {
      _showMessage('Buat kategori terlebih dahulu sebelum menambah alat.');
      return;
    }

    final formKey = GlobalKey<FormState>();
    final name = TextEditingController(text: existing?.namaAlat ?? '');
    final description = TextEditingController(text: existing?.deskripsi ?? '');
    final price = TextEditingController(
      text: existing == null ? '' : existing.hargaSewa.toStringAsFixed(0),
    );
    final stock = TextEditingController(
      text: existing == null ? '0' : existing.stok.toString(),
    );
    int categoryId =
        _categories.any((category) => category.id == existing?.kategoriId)
        ? existing!.kategoriId
        : _categories.first.id;
    XFile? image;

    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'Tambah alat' : 'Edit alat'),
          content: SizedBox(
            width: 440,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: name,
                      decoration: const InputDecoration(labelText: 'Nama alat'),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Nama alat wajib diisi'
                          : null,
                    ),
                    TextFormField(
                      controller: description,
                      decoration: const InputDecoration(labelText: 'Deskripsi'),
                      maxLines: 3,
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Deskripsi wajib diisi'
                          : null,
                    ),
                    TextFormField(
                      controller: price,
                      decoration: const InputDecoration(
                        labelText: 'Harga sewa per hari',
                        prefixText: 'Rp ',
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      ],
                      validator: (value) {
                        final amount = double.tryParse(value ?? '');
                        return amount == null || amount <= 0
                            ? 'Masukkan harga yang valid'
                            : null;
                      },
                    ),
                    TextFormField(
                      controller: stock,
                      decoration: const InputDecoration(labelText: 'Stok'),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (value) {
                        final amount = int.tryParse(value ?? '');
                        return amount == null || amount < 0
                            ? 'Masukkan stok yang valid'
                            : null;
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      value: categoryId,
                      decoration: const InputDecoration(labelText: 'Kategori'),
                      items: _categories
                          .map(
                            (category) => DropdownMenuItem(
                              value: category.id,
                              child: Text(category.namaKategori),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => categoryId = value);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await _imagePicker.pickImage(
                          source: ImageSource.gallery,
                          imageQuality: 85,
                        );
                        if (picked != null) {
                          setDialogState(() => image = picked);
                        }
                      },
                      icon: const Icon(Icons.image_outlined),
                      label: Text(image?.name ?? 'Pilih gambar alat'),
                    ),
                    if (existing != null && image == null)
                      const Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: Text(
                          'Kosongkan pilihan gambar untuk mempertahankan gambar saat ini.',
                          style: TextStyle(fontSize: 12, color: Colors.black54),
                        ),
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
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    if (submitted == true) {
      try {
        final namaAlat = name.text.trim();
        final deskripsi = description.text.trim();
        final hargaSewa = double.parse(price.text);
        final jumlahStok = int.parse(stock.text);
        if (existing == null) {
          await _service.createEquipment(
            namaAlat: namaAlat,
            deskripsi: deskripsi,
            hargaSewa: hargaSewa,
            stok: jumlahStok,
            kategoriId: categoryId,
            gambar: image,
          );
        } else {
          await _service.updateEquipment(
            id: existing.id,
            namaAlat: namaAlat,
            deskripsi: deskripsi,
            hargaSewa: hargaSewa,
            stok: jumlahStok,
            kategoriId: categoryId,
            gambar: image,
          );
        }
        _showMessage(
          existing == null
              ? 'Alat berhasil ditambahkan.'
              : 'Alat berhasil diperbarui.',
        );
        await _load();
      } catch (error) {
        _showMessage(error.toString().replaceFirst('Exception: ', ''));
      }
    }

    name.dispose();
    description.dispose();
    price.dispose();
    stock.dispose();
  }

  Future<void> _deleteEquipment(Equipment equipment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus alat?'),
        content: Text(
          'Alat "${equipment.namaAlat}" akan dihapus. Alat yang memiliki riwayat rental tidak dapat dihapus agar catatan transaksi tetap utuh.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _service.deleteEquipment(equipment.id);
      _showMessage('Alat berhasil dihapus.');
      await _load();
    } catch (error) {
      _showMessage(error.toString().replaceFirst('Exception: ', ''));
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _equipmentImage(Equipment equipment) {
    final url = equipment.imageUrl;
    if (url.startsWith('http')) {
      return Image.network(
        url,
        width: 64,
        height: 64,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _imagePlaceholder(),
      );
    }
    final asset = equipment.imageAssetPath;
    if (asset != null) {
      return Image.asset(
        asset,
        width: 64,
        height: 64,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _imagePlaceholder(),
      );
    }
    return _imagePlaceholder();
  }

  Widget _imagePlaceholder() => Container(
    width: 64,
    height: 64,
    color: const Color(0xFFEAF0EB),
    child: const Icon(Icons.forest_outlined, color: Color(0xFF527A62)),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F4F0),
      appBar: AppBar(
        title: const Text('Inventaris alat'),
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
        onPressed: _isLoading ? null : () => _editEquipment(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah alat'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? _ErrorState(message: _error!, onRetry: _load)
          : RefreshIndicator(
              onRefresh: _load,
              child: _equipment.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 100),
                        Center(child: Text('Belum ada alat inventaris.')),
                      ],
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                      itemCount: _equipment.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final equipment = _equipment[index];
                        return Card(
                          color: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: const BorderSide(color: Color(0xFFE8E9E3)),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(12),
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: _equipmentImage(equipment),
                            ),
                            title: Text(
                              equipment.namaAlat,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 5),
                              child: Text(
                                '${equipment.namaKategori ?? 'Tanpa kategori'} · Stok ${equipment.stok}\n${NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(equipment.hargaSewa)} / hari',
                              ),
                            ),
                            isThreeLine: true,
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'edit') {
                                  _editEquipment(equipment);
                                } else {
                                  _deleteEquipment(equipment);
                                }
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Hapus'),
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

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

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
            const Icon(Icons.cloud_off_rounded, size: 40, color: Colors.grey),
            const SizedBox(height: 12),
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
