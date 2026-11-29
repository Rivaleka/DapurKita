import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/local_storage_service.dart';
import '../services/meal_api_service.dart';

class DetailScreen extends StatefulWidget {
  final String mealId;
  final Meal? initialMeal;

  const DetailScreen({
    super.key,
    required this.mealId,
    this.initialMeal,
  });

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final MealApiService _apiService = MealApiService();
  final LocalStorageService _storageService = LocalStorageService();
  final TextEditingController _noteController = TextEditingController();

  Meal? _meal;
  bool _isLoading = true;
  bool _isFavorite = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      Meal detail;
      if (widget.initialMeal != null &&
          widget.initialMeal!.instructions.isNotEmpty) {
        detail = widget.initialMeal!;
      } else {
        detail = await _apiService.fetchMealDetail(widget.mealId);
      }

      final fav = await _storageService.isFavorite(detail.id);
      final savedNote = await _storageService.getPersonalNote(detail.id);

      if (mounted) {
        setState(() {
          _meal = detail.copyWith(personalNote: savedNote);
          _noteController.text = savedNote;
          _isFavorite = fav;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _toggleFavorite() async {
    if (_meal == null) return;
    final status = await _storageService.toggleFavorite(
      _meal!.copyWith(personalNote: _noteController.text),
    );
    if (!mounted) return;
    setState(() => _isFavorite = status);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          status
              ? 'Resep disimpan ke Favorit lokal.'
              : 'Resep dihapus dari Favorit.',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _saveNote() async {
    if (_meal == null) return;
    await _storageService.savePersonalNote(_meal!, _noteController.text);
    if (!mounted) return;
    setState(() => _isFavorite = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Catatan masak pribadi tersimpan ke penyimpanan lokal.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_meal?.name ?? 'Detail Resep'),
        actions: [
          if (_meal != null)
            IconButton(
              icon: Icon(
                _isFavorite ? Icons.bookmark : Icons.bookmark_border,
                color:
                    _isFavorite ? Theme.of(context).colorScheme.primary : null,
              ),
              tooltip: 'Simpan Favorit',
              onPressed: _toggleFavorite,
            ),
        ],
      ),
      body: _buildContent(),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null || _meal == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline,
                  size: 48, color: Colors.redAccent),
              const SizedBox(height: 12),
              Text(_errorMessage ?? 'Data tidak tersedia.',
                  textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _loadDetail,
                child: const Text('Muat Ulang'),
              ),
            ],
          ),
        ),
      );
    }

    final meal = _meal!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: meal.thumbnail.isNotEmpty
                ? Image.network(
                    meal.thumbnail,
                    width: double.infinity,
                    height: 230,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox(
                      height: 200,
                      child: Center(child: Icon(Icons.restaurant, size: 50)),
                    ),
                  )
                : const SizedBox(
                    height: 200,
                    child: Center(child: Icon(Icons.restaurant, size: 50)),
                  ),
          ),
          const SizedBox(height: 16),
          Text(
            meal.name,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              Chip(
                avatar: const Icon(Icons.category, size: 16),
                label: Text(meal.category),
              ),
              Chip(
                avatar: const Icon(Icons.public, size: 16),
                label: Text(meal.area),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'Catatan Masak Pribadi (Lokal)',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _noteController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText:
                  'Tulis catatan pribadi (misal: kurangi garam, tambah cabai)...',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: _saveNote,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Simpan Catatan'),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Bahan & Takaran',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: meal.ingredients
                    .map(
                      (ing) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                ing.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w500),
                              ),
                            ),
                            Text(
                              ing.measure,
                              style: const TextStyle(color: Colors.black54),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Deskripsi & Langkah Memasak',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                meal.instructions,
                style: const TextStyle(height: 1.55),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
