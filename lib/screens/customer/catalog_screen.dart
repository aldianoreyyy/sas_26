import 'package:flutter/material.dart';
import '../../models/equipment_model.dart';
import '../../models/category_model.dart';
import '../../services/equipment_service.dart';
import '../../widgets/equipment_card.dart';
import 'detail_screen.dart';

class CatalogScreen extends StatefulWidget {
  final int? initialCategoryId;
  
  const CatalogScreen({super.key, this.initialCategoryId});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
  
  // Static method untuk navigasi dengan kategori
  static void navigateWithCategory(BuildContext context, int categoryId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CatalogScreen(initialCategoryId: categoryId),
      ),
    );
  }
}

class _CatalogScreenState extends State<CatalogScreen> {
  final EquipmentService _equipmentService = EquipmentService();
  final TextEditingController _searchController = TextEditingController();
  
  List<Equipment> _allEquipment = [];
  List<Equipment> _filteredEquipment = [];
  List<Category> _categories = [];
  int? _selectedCategoryId;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    try {
      final equipment = await _equipmentService.getAllEquipment();
      final categories = await _equipmentService.getAllCategories();
      
      setState(() {
        _allEquipment = equipment;
        _filteredEquipment = equipment;
        _categories = categories;
        
        // Set initial category if provided
        if (widget.initialCategoryId != null) {
          _selectedCategoryId = widget.initialCategoryId;
          _filterEquipment();
        }
        
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  void _filterEquipment() {
    setState(() {
      _filteredEquipment = _allEquipment.where((equipment) {
        final matchesSearch = equipment.namaAlat
            .toLowerCase()
            .contains(_searchController.text.toLowerCase());
        final matchesCategory = _selectedCategoryId == null ||
            equipment.kategoriId == _selectedCategoryId;
        return matchesSearch && matchesCategory;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Katalog Alat'),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari alat camping...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
              onChanged: (value) => _filterEquipment(),
            ),
          ),

          // Category filter
          if (_categories.isNotEmpty)
            SizedBox(
              height: 50,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: const Text('Semua'),
                      selected: _selectedCategoryId == null,
                      onSelected: (selected) {
                        setState(() {
                          _selectedCategoryId = null;
                          _filterEquipment();
                        });
                      },
                    ),
                  ),
                  ..._categories.map((category) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(category.namaKategori),
                          selected: _selectedCategoryId == category.id,
                          onSelected: (selected) {
                            setState(() {
                              _selectedCategoryId = selected ? category.id : null;
                              _filterEquipment();
                            });
                          },
                        ),
                      )),
                ],
              ),
            ),

          const SizedBox(height: 8),

          // Equipment grid
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredEquipment.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
                            const SizedBox(height: 16),
                            Text(
                              'Tidak ada alat ditemukan',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadData,
                        child: GridView.builder(
                          padding: const EdgeInsets.all(16),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.7,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                          ),
                          itemCount: _filteredEquipment.length,
                          itemBuilder: (context, index) {
                            return EquipmentCard(
                              equipment: _filteredEquipment[index],
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => DetailScreen(
                                      equipment: _filteredEquipment[index],
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
