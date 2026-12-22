import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PresetFormCard extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController secondaryController;
  final ValueNotifier<bool> isFavoriteNotifier;
  final String nameLabel;
  final String secondaryLabel;
  final TextInputType secondaryKeyboardType;
  final List<TextInputFormatter>? secondaryInputFormatters;
  final VoidCallback onRemove;

  const PresetFormCard({
    super.key,
    required this.nameController,
    required this.secondaryController,
    required this.isFavoriteNotifier,
    required this.nameLabel,
    required this.secondaryLabel,
    required this.onRemove,
    // Nilai default jika tidak diisi (cocok untuk teks biasa seperti Alamat)
    this.secondaryKeyboardType = TextInputType.text,
    this.secondaryInputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: nameLabel,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                  onPressed: onRemove,
                  tooltip: "Hapus item",
                ),
              ],
            ),
            const Divider(),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: secondaryController,
                    keyboardType: secondaryKeyboardType,
                    inputFormatters: secondaryInputFormatters,
                    decoration: InputDecoration(
                      labelText: secondaryLabel,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                _FavoriteToggleChip(isFavoriteNotifier: isFavoriteNotifier),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoriteToggleChip extends StatelessWidget {
  final ValueNotifier<bool> isFavoriteNotifier;
  const _FavoriteToggleChip({required this.isFavoriteNotifier});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isFavoriteNotifier,
      builder: (context, isFavorite, _) {
        final activeColor = Colors.amber.shade800; 
        const inactiveColor = Colors.grey;

        return Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(100),
            onTap: () => isFavoriteNotifier.value = !isFavorite,
            child: Ink(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: isFavorite
                    ? Colors.amber.withValues(alpha: 0.15)
                    : const Color.fromARGB(36, 158, 158, 158),
                borderRadius: BorderRadius.circular(100),
                border: Border.all(
                  color: isFavorite ? activeColor : inactiveColor,
                  width: 1.5,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
                    color: isFavorite ? Colors.amber.shade700 : inactiveColor,
                    size: 20,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    "Favorit", // Bisa disesuaikan Bahasa Indonesia agar seragam dengan tooltip
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: isFavorite ? activeColor : inactiveColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}