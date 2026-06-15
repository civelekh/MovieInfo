// Add / Edit Media Screen — form for creating and updating media items.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/media_provider.dart';
import '../models/media_item.dart';
import '../theme/app_theme.dart';

// Genres available in the dropdown
const List<String> kGenres = [
  'Action',
  'Adventure',
  'Animation',
  'Comedy',
  'Crime',
  'Documentary',
  'Drama',
  'Fantasy',
  'Horror',
  'Mystery',
  'Romance',
  'Sci-Fi',
  'Thriller',
  'Western',
];

class AddEditMediaScreen extends StatefulWidget {
  const AddEditMediaScreen({super.key});

  @override
  State<AddEditMediaScreen> createState() => _AddEditMediaScreenState();
}

class _AddEditMediaScreenState extends State<AddEditMediaScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _titleCtrl = TextEditingController();
  final _yearCtrl = TextEditingController();
  final _ratingCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  // Dropdown / toggle state
  String _mediaType = 'Movie';
  String _genre = kGenres.first;
  bool _isFavorite = false;
  bool _isWatched = false;

  // When editing an existing item this is non-null
  MediaItem? _existing;

  bool get _isEditing => _existing != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;

    if (args is MediaItem && _existing == null) {
      // Edit mode — populate fields
      _existing = args;
      _titleCtrl.text = args.title;
      _yearCtrl.text = args.releaseYear.toString();
      _ratingCtrl.text = args.rating.toString();
      _descCtrl.text = args.description;
      _mediaType = args.mediaType;
      _genre = args.genre;
      _isFavorite = args.isFavorite;
      _isWatched = args.isWatched;
    } else if (args is String && _existing == null) {
      // Pre-select type when navigating from movie/tv list
      _mediaType = args;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _yearCtrl.dispose();
    _ratingCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<MediaProvider>();
    final now = DateTime.now().toIso8601String();

    if (_isEditing) {
      final updated = _existing!.copyWith(
        title: _titleCtrl.text.trim(),
        mediaType: _mediaType,
        genre: _genre,
        releaseYear: int.parse(_yearCtrl.text.trim()),
        rating: double.parse(_ratingCtrl.text.trim()),
        description: _descCtrl.text.trim(),
        isFavorite: _isFavorite,
        isWatched: _isWatched,
        updatedAt: now,
      );
      final ok = await provider.editMedia(updated);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                ok ? 'Updated successfully!' : 'Failed to update'),
            backgroundColor: ok ? AppTheme.accent : Colors.redAccent,
          ),
        );
        if (ok) Navigator.pop(context);
      }
    } else {
      final newItem = MediaItem(
        title: _titleCtrl.text.trim(),
        mediaType: _mediaType,
        genre: _genre,
        releaseYear: int.parse(_yearCtrl.text.trim()),
        rating: double.parse(_ratingCtrl.text.trim()),
        description: _descCtrl.text.trim(),
        isFavorite: _isFavorite,
        isWatched: _isWatched,
        createdAt: now,
      );
      final ok = await provider.addMedia(newItem);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ok ? 'Added successfully!' : 'Failed to add'),
            backgroundColor: ok ? AppTheme.accent : Colors.redAccent,
          ),
        );
        if (ok) Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Item' : 'Add New Item'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // ── Title ──────────────────────────────────────────────────────
            _SectionLabel('Title'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _titleCtrl,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: const InputDecoration(
                hintText: 'e.g. Inception',
                prefixIcon: Icon(Icons.title),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Title is required' : null,
            ),
            const SizedBox(height: 20),

            // ── Type toggle ─────────────────────────────────────────────────
            _SectionLabel('Type'),
            const SizedBox(height: 6),
            _TypeToggle(
              selected: _mediaType,
              onChanged: (v) => setState(() => _mediaType = v),
            ),
            const SizedBox(height: 20),

            // ── Genre ──────────────────────────────────────────────────────
            _SectionLabel('Genre'),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: _genre,
              dropdownColor: AppTheme.bgCard,
              style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: kGenres
                  .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                  .toList(),
              onChanged: (v) => setState(() => _genre = v!),
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Genre is required' : null,
            ),
            const SizedBox(height: 20),

            // ── Year + Rating ──────────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionLabel('Release Year'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _yearCtrl,
                        keyboardType: TextInputType.number,
                        style:
                            const TextStyle(color: AppTheme.textPrimary),
                        decoration: const InputDecoration(
                          hintText: '2024',
                          prefixIcon: Icon(Icons.calendar_today_outlined),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Required';
                          }
                          final y = int.tryParse(v.trim());
                          if (y == null || y < 1888 || y > 2100) {
                            return 'Invalid year';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionLabel('Rating (0-10)'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _ratingCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        style:
                            const TextStyle(color: AppTheme.textPrimary),
                        decoration: const InputDecoration(
                          hintText: '8.5',
                          prefixIcon: Icon(Icons.star_outline),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Required';
                          }
                          final r = double.tryParse(v.trim());
                          if (r == null || r < 0 || r > 10) {
                            return 'Must be 0–10';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // ── Description ────────────────────────────────────────────────
            _SectionLabel('Description'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _descCtrl,
              minLines: 3,
              maxLines: 6,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: const InputDecoration(
                hintText: 'Write a short description…',
                prefixIcon: Icon(Icons.notes),
                alignLabelWithHint: true,
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Description is required'
                  : null,
            ),
            const SizedBox(height: 24),

            // ── Toggles ────────────────────────────────────────────────────
            _ToggleRow(
              icon: Icons.favorite,
              activeColor: AppTheme.secondary,
              label: 'Favorite',
              value: _isFavorite,
              onChanged: (v) => setState(() => _isFavorite = v),
            ),
            const SizedBox(height: 10),
            _ToggleRow(
              icon: Icons.check_circle,
              activeColor: AppTheme.accent,
              label: 'Watched',
              value: _isWatched,
              onChanged: (v) => setState(() => _isWatched = v),
            ),
            const SizedBox(height: 32),

            // ── Submit ─────────────────────────────────────────────────────
            Consumer<MediaProvider>(
              builder: (ctx, provider, _) => SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: provider.isLoading ? null : _submit,
                  child: provider.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : Text(_isEditing ? 'Save Changes' : 'Add to Collection'),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// ── Helper widgets ────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppTheme.textSecondary,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    );
  }
}

class _TypeToggle extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;

  const _TypeToggle({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.bgCardLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.divider),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: ['Movie', 'TV Show'].map((type) {
          final isSelected = selected == type;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(type),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.primary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      type == 'Movie' ? '🎬' : '📺',
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      type,
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : AppTheme.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final IconData icon;
  final Color activeColor;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({
    required this.icon,
    required this.activeColor,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Row(
        children: [
          Icon(icon,
              color: value ? activeColor : AppTheme.textMuted, size: 20),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: activeColor,
          ),
        ],
      ),
    );
  }
}
