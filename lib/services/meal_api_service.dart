import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/meal.dart';

class _IndoRecipeSeed {
  final String id;
  final String title;
  final String wikiSlug;
  final String category;
  final String area;
  final List<MealIngredient> ingredients;
  final String instructions;

  const _IndoRecipeSeed({
    required this.id,
    required this.title,
    required this.wikiSlug,
    required this.category,
    required this.area,
    required this.ingredients,
    required this.instructions,
  });
}

class MealApiService {
  static const String _wikiBase =
      'https://id.wikipedia.org/api/rest_v1/page/summary';
  static const Duration _timeout = Duration(seconds: 12);

  static const List<_IndoRecipeSeed> _seeds = [
    _IndoRecipeSeed(
      id: 'id-rendang',
      title: 'Rendang Daging',
      wikiSlug: 'Rendang',
      category: 'Lauk Utama',
      area: 'Sumatera Barat',
      ingredients: [
        MealIngredient(name: 'Daging sapi has dalam', measure: '500 gr'),
        MealIngredient(name: 'Santan kental', measure: '500 ml'),
        MealIngredient(name: 'Serai & daun jeruk', measure: '2 btg / 4 lbr'),
        MealIngredient(name: 'Bawang merah & putih', measure: '8 / 4 siung'),
        MealIngredient(name: 'Cabai merah keriting', measure: '10 buah'),
        MealIngredient(name: 'Lengkuas, jahe, kunyit', measure: '1 ruas'),
      ],
      instructions:
          '1. Haluskan bawang merah, bawang putih, cabai, jahe, dan kunyit.\n'
          '2. Masak santan bersama bumbu halus, serai, daun jeruk, dan lengkuas hingga mendidih.\n'
          '3. Masukkan potongan daging sapi, masak dengan api kecil sambil sesekali diaduk hingga santan menyusut, berminyak, dan bumbu meresap kecokelatan.',
    ),
    _IndoRecipeSeed(
      id: 'id-nasgor',
      title: 'Nasi Goreng Kampung',
      wikiSlug: 'Nasi_goreng',
      category: 'Nasi & Mie',
      area: 'Nusantara',
      ingredients: [
        MealIngredient(name: 'Nasi putih dingin', measure: '2 piring'),
        MealIngredient(name: 'Telur ayam', measure: '2 butir'),
        MealIngredient(name: 'Kecap manis', measure: '2 sdm'),
        MealIngredient(name: 'Bawang merah & putih', measure: '5 / 3 siung'),
        MealIngredient(name: 'Cabai rawit & terasi', measure: 'Secukupnya'),
      ],
      instructions:
          '1. Tumis bumbu halus (bawang merah, bawang putih, cabai, terasi) hingga harum.\n'
          '2. Sisihkan bumbu, buat telur orak-arik di wajan yang sama.\n'
          '3. Masukkan nasi putih, kecap manis, garam, dan kaldu. Aduk cepat dengan api besar hingga berasap dan merata.',
    ),
    _IndoRecipeSeed(
      id: 'id-soto',
      title: 'Soto Ayam Lamongan',
      wikiSlug: 'Soto_ayam',
      category: 'Berkuah & Soto',
      area: 'Jawa Timur',
      ingredients: [
        MealIngredient(name: 'Ayam kampung', measure: '500 gr'),
        MealIngredient(name: 'Soun & taoge', measure: '100 gr'),
        MealIngredient(name: 'Kunyit bakar & kemiri', measure: '2 ruas / 4 btr'),
        MealIngredient(name: 'Serai & daun salam', measure: '2 btg / 3 lbr'),
        MealIngredient(name: 'Telur rebus & koya', measure: 'Pelengkap'),
      ],
      instructions:
          '1. Rebus ayam hingga empuk, angkat lalu suwir dagingnya.\n'
          '2. Tumis bumbu halus (bawang, kunyit, kemiri, jahe) bersama serai dan daun salam, lalu masukkan ke kaldu ayam.\n'
          '3. Sajikan suwiran ayam bersama soun, taoge, telur rebus, siram kuah panas, dan taburi koya.',
    ),
    _IndoRecipeSeed(
      id: 'id-rawon',
      title: 'Rawon Daging Surabaya',
      wikiSlug: 'Rawon',
      category: 'Berkuah & Soto',
      area: 'Jawa Timur',
      ingredients: [
        MealIngredient(name: 'Daging sapi sandung lamur', measure: '500 gr'),
        MealIngredient(name: 'Kluwek (ambil isinya)', measure: '4 buah'),
        MealIngredient(name: 'Bawang merah & putih', measure: '8 / 4 siung'),
        MealIngredient(name: 'Taoge pendek & telur asin', measure: 'Pelengkap'),
      ],
      instructions:
          '1. Haluskan kluwek bersama bawang merah, bawang putih, ketumbar, dan kunyit.\n'
          '2. Tumis bumbu halus dengan serai dan daun jeruk hingga harum.\n'
          '3. Masukkan ke rebusan daging sapi, masak hingga daging empuk dan kuah hitam pekat. Sajikan dengan taoge pendek dan sambal terasi.',
    ),
    _IndoRecipeSeed(
      id: 'id-sate',
      title: 'Sate Ayam Madura',
      wikiSlug: 'Sate_ayam',
      category: 'Sate & Bakar',
      area: 'Jawa Timur',
      ingredients: [
        MealIngredient(name: 'Dada ayam fillet', measure: '400 gr'),
        MealIngredient(name: 'Kacang tanah goreng', measure: '150 gr'),
        MealIngredient(name: 'Kecap manis', measure: '4 sdm'),
        MealIngredient(name: 'Bawang putih & kemiri', measure: '3 siung / 2 btr'),
      ],
      instructions:
          '1. Potong dadu daging ayam, tusuk dengan tusuk sate.\n'
          '2. Haluskan kacang goreng, bawang putih, kemiri, gula merah, dan air lalu masak hingga bumbu kacang mengental.\n'
          '3. Bakar sate sambil diolesi campuran kecap dan sedikit bumbu kacang hingga matang kecokelatan.',
    ),
    _IndoRecipeSeed(
      id: 'id-gadogado',
      title: 'Gado-Gado Betawi',
      wikiSlug: 'Gado-gado',
      category: 'Lauk Utama',
      area: 'DKI Jakarta',
      ingredients: [
        MealIngredient(name: 'Kangkung, kacang panjang, taoge', measure: '1 ikat'),
        MealIngredient(name: 'Tahu, tempe, telur rebus', measure: 'Secukupnya'),
        MealIngredient(name: 'Kacang tanah goreng', measure: '150 gr'),
        MealIngredient(name: 'Gula merah & air asam jawa', measure: '2 sdm / 1 sdm'),
      ],
      instructions:
          '1. Rebus sayuran hingga matang segar, goreng tahu dan tempe.\n'
          '2. Ulek kacang tanah goreng bersama cabai, bawang putih, terasi, gula merah, garam, dan air asam jawa hingga halus.\n'
          '3. Siram saus kacang di atas sayuran, tahu, tempe, dan lontong. Taburi kerupuk dan bawang goreng.',
    ),
    _IndoRecipeSeed(
      id: 'id-gudeg',
      title: 'Gudeg Nangka Jogja',
      wikiSlug: 'Gudeg',
      category: 'Lauk Utama',
      area: 'DI Yogyakarta',
      ingredients: [
        MealIngredient(name: 'Nangka muda potong kecil', measure: '500 gr'),
        MealIngredient(name: 'Santan kelapa', measure: '500 ml'),
        MealIngredient(name: 'Gula merah sisir', measure: '100 gr'),
        MealIngredient(name: 'Daun jati / teh celup', measure: '2 lbr'),
      ],
      instructions:
          '1. Tata nangka muda, daun salam, lengkuas, dan bumbu halus di panci bersama daun jati.\n'
          '2. Tuang santan dan gula merah, masak dengan api sangat kecil hingga kuah menyusut dan nangka berwarna cokelat kemerahan.\n'
          '3. Sajikan bersama nasi hangat, opor ayam, dan sambal goreng krecek.',
    ),
    _IndoRecipeSeed(
      id: 'id-bakso',
      title: 'Bakso Sapi Kuah',
      wikiSlug: 'Bakso',
      category: 'Berkuah & Soto',
      area: 'Nusantara',
      ingredients: [
        MealIngredient(name: 'Bakso sapi siap saji', measure: '12 butir'),
        MealIngredient(name: 'Mie kuning & bihun', measure: '100 gr'),
        MealIngredient(name: 'Tulang sapi untuk kaldu', measure: '300 gr'),
        MealIngredient(name: 'Bawang putih goreng & seledri', measure: 'Secukupnya'),
      ],
      instructions:
          '1. Rebus tulang sapi bersama bawang putih geprek, merica, dan garam hingga kaldu gurih.\n'
          '2. Masukkan bakso sapi hingga mengapung.\n'
          '3. Tata mie kuning, bihun, dan sawi di mangkuk, siram kuah bakso panas, lalu beri bawang goreng dan seledri.',
    ),
    _IndoRecipeSeed(
      id: 'id-pempek',
      title: 'Pempek Kapal Selam',
      wikiSlug: 'Pempek',
      category: 'Jajanan & Kue',
      area: 'Sumatera Selatan',
      ingredients: [
        MealIngredient(name: 'Ikan tenggiri giling', measure: '300 gr'),
        MealIngredient(name: 'Tepung sagu tani', measure: '250 gr'),
        MealIngredient(name: 'Telur ayam (isian)', measure: '3 butir'),
        MealIngredient(name: 'Gula aren, asam jawa, cabai (cuko)', measure: 'Secukupnya'),
      ],
      instructions:
          '1. Campur ikan tenggiri giling, air es, garam, lalu masukkan tepung sagu perlahan hingga kalis.\n'
          '2. Bentuk kantung, isi dengan kocokan telur, rapatkan lalu rebus di air mendidih hingga mengapung.\n'
          '3. Goreng pempek hingga keemasan dan sajikan bersama kuah cuko serta potongan timun.',
    ),
    _IndoRecipeSeed(
      id: 'id-klepon',
      title: 'Klepon Pandan Gula Merah',
      wikiSlug: 'Klepon',
      category: 'Jajanan & Kue',
      area: 'Jawa Tengah',
      ingredients: [
        MealIngredient(name: 'Tepung ketan putih', measure: '200 gr'),
        MealIngredient(name: 'Air perasan daun pandan', measure: '150 ml'),
        MealIngredient(name: 'Gula merah sisir halus', measure: '100 gr'),
        MealIngredient(name: 'Kelapa parut kukus + garam', measure: '100 gr'),
      ],
      instructions:
          '1. Uleni tepung ketan dengan air pandan hangat hingga adonan bisa dipulung.\n'
          '2. Pipihkan adonan, isi dengan gula merah sisir, bulatkan rapat.\n'
          '3. Rebus di air mendidih hingga mengapung, tiriskan, lalu gulingkan di atas kelapa parut kukus.',
    ),
  ];

  Future<Meal> _hydrateFromApi(_IndoRecipeSeed seed) async {
    final uri = Uri.parse('$_wikiBase/${Uri.encodeComponent(seed.wikiSlug)}');
    try {
      final response = await http.get(uri).timeout(_timeout);
      String thumb = '';
      String extract = '';
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final thumbnailMap = data['thumbnail'] as Map<String, dynamic>?;
        thumb = thumbnailMap?['source']?.toString() ?? '';
        extract = data['extract']?.toString() ?? '';
      }
      final fullInstructions = extract.isNotEmpty
          ? '$extract\n\nCara Membuat:\n${seed.instructions}'
          : seed.instructions;
      return Meal(
        id: seed.id,
        name: seed.title,
        category: seed.category,
        area: seed.area,
        instructions: fullInstructions,
        thumbnail: thumb,
        ingredients: seed.ingredients,
      );
    } on TimeoutException {
      throw Exception('Koneksi timeout. Periksa jaringan internet Anda.');
    }
  }

  Future<List<Meal>> fetchMealsByCategory(String category) async {
    final filtered = category == 'Semua'
        ? _seeds
        : _seeds.where((s) => s.category == category).toList();
    try {
      return await Future.wait(filtered.map(_hydrateFromApi));
    } catch (e) {
      throw Exception('Gagal memuat resep Nusantara: $e');
    }
  }

  Future<List<Meal>> searchMeals(String query) async {
    final q = query.trim().toLowerCase();
    final matched = _seeds.where((s) {
      return s.title.toLowerCase().contains(q) ||
          s.category.toLowerCase().contains(q) ||
          s.area.toLowerCase().contains(q) ||
          s.ingredients.any((i) => i.name.toLowerCase().contains(q));
    }).toList();

    if (matched.isEmpty) return [];
    try {
      return await Future.wait(matched.map(_hydrateFromApi));
    } catch (e) {
      throw Exception('Gagal mencari resep: $e');
    }
  }

  Future<Meal> fetchMealDetail(String id) async {
    final seed = _seeds.firstWhere(
      (s) => s.id == id,
      orElse: () => throw Exception('Resep tidak ditemukan.'),
    );
    return _hydrateFromApi(seed);
  }
}
