import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kilatbon/data/preset_repository.dart';
import 'package:kilatbon/models/customer_preset.dart';
import 'package:kilatbon/models/item_preset.dart';
import 'package:kilatbon/models/preset_form.dart';
import 'package:kilatbon/widgets/preset_form_card.dart';

class PresetFormScreen extends StatefulWidget {
  final bool isFirstTab;
  // Tambahkan 2 properti opsional ini agar bisa menerima kiriman dari PresetManagerScreen
  final List<CustomerPreset>? initialCustomerPresets;
  final List<ItemPreset>? initialItemPresets;

  const PresetFormScreen({
    super.key,
    required this.isFirstTab,
    this.initialCustomerPresets,
    this.initialItemPresets,
  });

  @override
  State<PresetFormScreen> createState() => _PresetFormScreenState();
}

class _PresetFormScreenState extends State<PresetFormScreen> {
  final PresetRepository _presetRepo = PresetRepository();
  final List<BasePresetForm> _forms = [];
  int _initialCount = 0;

  @override
  void initState() {
    super.initState();

    if (widget.isFirstTab) {
      final existingCustomers = widget.initialCustomerPresets;
      if (existingCustomers != null && existingCustomers.isNotEmpty) {
        // Mode Edit: Isi form dengan data lama
        _forms.addAll(
          existingCustomers.map((preset) => CustomerSetForm(initialPreset: preset)),
        );
      } else {
        // Mode Tambah Baru: Buat 1 baris kosong
        _forms.add(CustomerSetForm());
      }
    } else {
      final existingItems = widget.initialItemPresets;
      if (existingItems != null && existingItems.isNotEmpty) {
        // Mode Edit: Isi form dengan data lama
        _forms.addAll(
          existingItems.map((preset) => ItemSetForm(initialPreset: preset)),
        );
      } else {
        // Mode Tambah Baru: Buat 1 baris kosong
        _forms.add(ItemSetForm());
      }
    }

    _initialCount = _forms.length;
  }

  void _addNewForm() {
    setState(() {
      if (widget.isFirstTab == true) {
        _forms.add(CustomerSetForm());
      } else {
        _forms.add(ItemSetForm());
      }
    });
  }

  void _removeForm(int index) {
    setState(() {
      _forms[index].dispose(); 
      _forms.removeAt(index);
    });
  }

  @override
  void dispose() {
    for (final form in _forms) {
      form.dispose();
    }
    super.dispose();
  }

  Future<void> _handleSave({bool shouldExit = false}) async {
    final changedForms = _forms.where((f) => f.hasChanged).toList();

    // Hanya simpan ke database JIKA memang ada perubahan baru
    if (changedForms.isNotEmpty) {
      if (widget.isFirstTab) {
        final customerForms = changedForms.whereType<CustomerSetForm>().toList();
        await _presetRepo.saveCustomerForms(customerForms);
      } else {
        final itemForms = changedForms.whereType<ItemSetForm>().toList();
        await _presetRepo.saveItemForms(itemForms);
      }

      if (!mounted) return;

      setState(() {
        _initialCount = _forms.length;
      });
    }

    if (!mounted) return;

    // Tetap jalankan navigasi keluar meskipun tidak ada perubahan baru
    if (shouldExit) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            changedForms.isNotEmpty
                ? 'Perubahan berhasil disimpan'
                : 'Tidak ada perubahan baru',
          ),
        ),
      );
    }
  }

  Future<bool> _showDiscardDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Buang perubahan?'),
        content: const Text(
          'Perubahan yang belum disimpan akan hilang jika kamu keluar dari halaman ini.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  bool get _isReady {
    return _forms.any((item) => item.hasAnyInput) && _forms.every((item) => item.hasAnyInput);
  }

  bool get _hasUnsavedChanges {
    if (_forms.length != _initialCount) return true;

    return _forms.any((item) => item.hasChanged);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        for (final item in _forms) item.listenable
      ]),
      builder: (context, child) {
        return PopScope(
          canPop: !_hasUnsavedChanges,
          onPopInvokedWithResult: (bool didPop, dynamic result) async {
            if (didPop) return;
        
            final shouldDiscard = await _showDiscardDialog();
            if (shouldDiscard && context.mounted) {
              Navigator.of(context).pop();
            }
          },
          child: child!,
        );
      },
      child: _mainContent(context),
    );
  }

  Scaffold _mainContent(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Preset Form ${widget.isFirstTab ? "Customer" : "Item"}'),),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _addNewForm();
        },
        child: Icon(Icons.add),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainer,
          ),
          height: 68,
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
          child: ListenableBuilder(
            listenable: Listenable.merge([
              for (final item in _forms) item.listenable,
            ]),
            builder: (context, _) {
              return Row(
                children: [
                  _buildActionButton(
                    label: "Simpan dan Keluar",
                    isPrimary: true, // Sangat mencolok (warna utama tema)
                    onTap: _isReady ? () => _handleSave(shouldExit: true) : null,
                  ),
                  const SizedBox(width: 8),
                  _buildActionButton(
                    label: "Simpan",
                    isPrimary: false, // Kontras lembut di atas surfaceContainer
                    onTap: _isReady ? () => _handleSave(shouldExit: false) : null,
                  ),
                ],
              );
            },
          ),
        ),
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            formCard()
          ],
        )
      ),
    );
  }

  SliverPadding formCard() {
    return SliverPadding(
      padding: EdgeInsets.all(16.0),
      sliver: SliverList.separated(
        itemCount: _forms.length,
        separatorBuilder: (BuildContext context, int index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final currentForm = _forms[index];

          if (currentForm is CustomerSetForm) {
            return PresetFormCard(
              key: ValueKey(currentForm),
              nameController: currentForm.nameController, 
              secondaryController: currentForm.addressController, 
              isFavoriteNotifier: currentForm.isFavorite, 
              nameLabel: "Nama cutomer ${index + 1}", 
              secondaryLabel: "Alamat", 
              onRemove: () => _removeForm(index)
            );
          } else if (currentForm is ItemSetForm) {
            return PresetFormCard(
              key: ValueKey(currentForm),
              nameController: currentForm.nameController, 
              secondaryController: currentForm.priceController, 
              isFavoriteNotifier: currentForm.isFavorite, 
              nameLabel: "Nama barang ${index + 1}", 
              secondaryLabel: "Harga",
              secondaryKeyboardType: TextInputType.number,
              secondaryInputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onRemove: () => _removeForm(index)
            );
          }
          return const SizedBox.shrink();
        }, 
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required VoidCallback? onTap,
    bool isPrimary = true,
  }) {
    final isEnabled = onTap != null;
    final colorScheme = Theme.of(context).colorScheme;

    final Color backgroundColor = !isEnabled
        ? colorScheme.surfaceContainerHighest
        : (isPrimary ? colorScheme.primary : colorScheme.secondaryContainer);

    final Color textColor = !isEnabled
        ? colorScheme.onSurfaceVariant.withValues(alpha: 0.5)
        : (isPrimary ? colorScheme.onPrimary : colorScheme.onSecondaryContainer);

    return Expanded(
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(100), // Bentuk kapsul/rounded penuh
        clipBehavior: Clip.antiAlias, // Memotong InkWell agar mengikuti lengkungan
        elevation: isEnabled ? 1 : 0, // Sedikit elevasi agar menonjol dari background
        child: InkWell(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            alignment: Alignment.center,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}