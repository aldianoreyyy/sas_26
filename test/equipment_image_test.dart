import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';
import 'package:camp/models/equipment_model.dart';
import 'package:camp/widgets/equipment_image.dart';

void main() {
  Equipment equipmentNamed(String name) => Equipment(
    id: 1,
    namaAlat: name,
    deskripsi: '',
    hargaSewa: 0,
    stok: 1,
    gambar: '',
    kategoriId: 1,
  );

  test('matches images to products when uploaded filenames are swapped', () {
    expect(
      equipmentNamed('Sleeping Bag Kids Karakter').imageAssetPath,
      'assets/images/sleeping_bag_winter.png',
    );
    expect(
      equipmentNamed('Sleeping Bag Extreme -15°C').imageAssetPath,
      'assets/images/sleeping_bag_kids.png',
    );
    expect(
      equipmentNamed('French Press Coffee Maker').imageAssetPath,
      'assets/images/grill_bbq.png',
    );
  });

  testWidgets('uses the matching local product image without stretching', (
    tester,
  ) async {
    final equipment = Equipment(
      id: 1,
      namaAlat: 'Portable Grill BBQ',
      deskripsi: '',
      hargaSewa: 0,
      stok: 1,
      gambar: 'https://example.com/old-image.jpg',
      kategoriId: 3,
    );

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          width: 200,
          height: 200,
          child: EquipmentImage(equipment: equipment),
        ),
      ),
    );

    final image = tester.widget<Image>(find.byType(Image));
    expect(image.image, const AssetImage('assets/images/french_press.png'));
    expect(image.fit, BoxFit.contain);
  });
}
