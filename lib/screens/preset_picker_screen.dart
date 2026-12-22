import 'package:flutter/material.dart';
import 'package:kilatbon/models/customer_preset.dart';
import 'package:kilatbon/models/item_preset.dart';
import 'package:kilatbon/utils/rupiah_formatter.dart';

class PresetPickerScreen extends StatefulWidget {
  final List<CustomerPreset>? customerSet;
  final List<ItemPreset>? itemSet;
  final List<String> alreadySelectedItemNames;

  const PresetPickerScreen({
    super.key,
    this.customerSet,
    this.itemSet,
    this.alreadySelectedItemNames = const [],
  }) : assert(
          (customerSet != null) ^ (itemSet != null),
          'Isi salah satu saja: customerSet atau itemSet',
        );

  @override
  State<PresetPickerScreen> createState() => _PresetPickerScreenState();
}

class _PresetPickerScreenState extends State<PresetPickerScreen> {
  // Menyimpan item yang dipilih pengguna di layar picker ini
  final Set<ItemPreset> _selectedItems = {};
  String _searchQuery = '';

  bool get _isCustomerMode => widget.customerSet != null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isCustomerMode ? 'Pilih Pelanggan' : 'Pilih Barang Preset'),
      ),
      body: Column(
        children: [
          // 1. Kolom Pencarian agar cepat menemukan preset jika datanya banyak
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
              decoration: InputDecoration(
                hintText: _isCustomerMode ? 'Cari nama pelanggan...' : 'Cari nama barang...',
                prefixIcon: const Icon(Icons.search),
                isDense: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),

          // 2. REMINDER: Tampilkan Chip item yang sedang dipilih (Khusus Mode Item)
          if (!_isCustomerMode && _selectedItems.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Terpilih (${_selectedItems.length} item):',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _selectedItems.map((item) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: InputChip(
                            label: Text(item.name, style: const TextStyle(fontSize: 12)),
                            onDeleted: () {
                              setState(() => _selectedItems.remove(item));
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),

          // 3. Daftar Pilihan (Single Select vs Multi Select)
          Expanded(
            child: _isCustomerMode ? _buildCustomerList() : _buildItemList(),
          ),
        ],
      ),

      // 4. Tombol Konfirmasi di Bawah (Khusus Mode Multi-Select Item)
      bottomNavigationBar: !_isCustomerMode
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(
                  onPressed: _selectedItems.isNotEmpty
                      ? () => Navigator.of(context).pop(_selectedItems.toList())
                      : null,
                  child: Text(
                    _selectedItems.isEmpty
                        ? 'Pilih minimal 1 barang'
                        : 'Tambahkan (${_selectedItems.length} Barang)',
                  ),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildCustomerList() {
    final filtered = widget.customerSet!
        .where((c) => c.name.toLowerCase().contains(_searchQuery))
        .toList();

    if (filtered.isEmpty) {
      return const Center(child: Text('Pelanggan tidak ditemukan'));
    }

    return ListView.separated(
      itemCount: filtered.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final customer = filtered[index];
        return ListTile(
          leading: const CircleAvatar(child: Icon(Icons.person_outline)),
          title: Text(customer.name, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(customer.address ?? 'Tanpa alamat'),
          // Single select: Ketuk langsung kembali membawa data CustomerPreset
          onTap: () => Navigator.of(context).pop(customer),
        );
      },
    );
  }

  Widget _buildItemList() {
    final filtered = widget.itemSet!
        .where((item) => item.name.toLowerCase().contains(_searchQuery))
        .toList();

    if (filtered.isEmpty) {
      return const Center(child: Text('Barang tidak ditemukan'));
    }

    return ListView.separated(
      itemCount: filtered.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final item = filtered[index];
        final isChecked = _selectedItems.contains(item);
        final isAlreadyInForm = widget.alreadySelectedItemNames.contains(item.name);

        return CheckboxListTile(
          value: isChecked,
          onChanged: (checked) {
            setState(() {
              if (checked == true) {
                _selectedItems.add(item);
              } else {
                _selectedItems.remove(item);
              }
            });
          },
          title: Row(
            children: [
              Expanded(
                child: Text(
                  item.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              // Reminder kecil jika item ini sebelumnya sudah ada di form order
              if (isAlreadyInForm)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade100,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'Sudah ada di nota',
                    style: TextStyle(fontSize: 11, color: Colors.amber.shade900),
                  ),
                ),
            ],
          ),
          subtitle: Text(RupiahFormatter.format(item.defaultPrice)),
        );
      },
    );
  }
}