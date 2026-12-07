import '../config/api_config.dart';

class Equipment {
  final int id;
  final String namaAlat;
  final String deskripsi;
  final double hargaSewa;
  final int stok;
  final String gambar;
  final int kategoriId;
  final String? namaKategori;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Equipment({
    required this.id,
    required this.namaAlat,
    required this.deskripsi,
    required this.hargaSewa,
    required this.stok,
    required this.gambar,
    required this.kategoriId,
    this.namaKategori,
    this.createdAt,
    this.updatedAt,
  });

  // Get image path - support both assets and backend URLs
  String get imageUrl {
    if (gambar.isEmpty) return '';

    // If it's HTTP URL, return as is
    if (gambar.startsWith('http')) {
      return gambar;
    }

    if (gambar.startsWith('/uploads/')) {
      return '${ApiConfig.baseUrl.replaceFirst(RegExp(r'/api/?$'), '')}$gambar';
    }

    // If it's already assets path, return as is
    if (gambar.startsWith('assets/')) {
      return gambar;
    }

    // Otherwise, assume it's a filename in assets/images/
    return 'assets/images/$gambar';
  }

  String? get imageAssetPath {
    final name = namaAlat.toLowerCase();

    if (name.contains('tenda')) {
      if (name.contains('keluarga') || name.contains('family')) {
        return 'assets/images/tenda_keluarga.png';
      }
      if (name.contains('tunnel')) return 'assets/images/tenda_tunnel.png';
      if (name.contains('bivvy')) return 'assets/images/tenda_orange.png';
      if (name.contains('dome')) return 'assets/images/tenda_dome.png';
      if (name.contains('ultralight')) return 'assets/images/tenda_yellow.png';
      if (name.contains('pop-up') || name.contains('popup')) {
        return 'assets/images/night_stars.png';
      }
      if (name.contains('hexagonal')) return 'assets/images/tenda_orange.png';
      if (name.contains('hammock')) return null;
      return 'assets/images/camping_site.png';
    }

    if (name.contains('sleeping bag')) {
      // These two uploaded filenames contain each other's product images.
      if (name.contains('kids') || name.contains('anak')) {
        return 'assets/images/sleeping_bag_winter.png';
      }
      if (name.contains('double')) return 'assets/images/sleeping_bag_open.png';
      if (name.contains('rectangular')) {
        return 'assets/images/sleeping_bag_rectangular.png';
      }
      if (name.contains('winter') || name.contains('extreme')) {
        return 'assets/images/sleeping_bag_kids.png';
      }
      return 'assets/images/sleeping_bag_mummy.png';
    }

    if (name.contains('kompor')) {
      return name.contains('alcohol')
          ? 'assets/images/kompor_silver.png'
          : 'assets/images/kompor_portable.png';
    }
    if (name.contains('dutch oven')) return 'assets/images/dutch_oven.png';
    // The uploaded grill and French press filenames are also swapped.
    if (name.contains('grill') || name.contains('bbq')) {
      return 'assets/images/french_press.png';
    }
    if (name.contains('french press')) {
      return 'assets/images/grill_bbq.png';
    }
    if (name.contains('cooking set') ||
        name.contains('cookware') ||
        name.contains('nesting') ||
        name.contains('peralatan masak')) {
      return 'assets/images/cookware_set.png';
    }

    if (name.contains('headlamp')) return 'assets/images/headlamp.png';
    if (name.contains('lantern') ||
        name.contains('lentera') ||
        name.contains('lampu camping')) {
      return 'assets/images/lantern_led.png';
    }
    if (name.contains('string light') || name.contains('lampu gantung solar')) {
      return 'assets/images/string_light_solar.png';
    }
    if (name.contains('power bank') ||
        name.contains('powerbank') ||
        name.contains('solar charger') ||
        name.contains('solar panel')) {
      return 'assets/images/powerbank_solar.png';
    }
    if (name.contains('emergency flare')) {
      return 'assets/images/flashlight_red.png';
    }
    if (name.contains('senter') || name.contains('tactical')) {
      return 'assets/images/senter_tactical.png';
    }

    if (name.contains('carrier') ||
        name.contains('daypack') ||
        name.contains('dry bag') ||
        name.contains('tas gunung')) {
      if (name.contains('baby') ||
          name.contains('toddler') ||
          name.contains('child seat')) {
        return 'assets/images/carrier_baby.png';
      }
      if (name.contains('daypack')) return 'assets/images/daypack_blue.png';
      if (name.contains('dry bag')) return 'assets/images/dry_bag_black.png';
      if (name.contains('women') || name.contains('ultralight')) {
        return 'assets/images/carrier_maroon.png';
      }
      if (name.contains('80l') || name.contains('expedition')) {
        return 'assets/images/carrier_red.png';
      }
      return 'assets/images/carrier_large_red.png';
    }

    return null;
  }

  factory Equipment.fromJson(Map<String, dynamic> json) {
    return Equipment(
      id: json['id'] ?? 0,
      namaAlat: json['nama_alat'] ?? '',
      deskripsi: json['deskripsi'] ?? '',
      hargaSewa: double.tryParse(json['harga_sewa'].toString()) ?? 0.0,
      stok: json['stok'] ?? 0,
      gambar: json['gambar'] ?? '',
      kategoriId: json['kategori_id'] ?? 0,
      namaKategori: json['nama_kategori'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama_alat': namaAlat,
      'deskripsi': deskripsi,
      'harga_sewa': hargaSewa,
      'stok': stok,
      'gambar': gambar,
      'kategori_id': kategoriId,
      'nama_kategori': namaKategori,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  bool get isAvailable => stok > 0;
}
