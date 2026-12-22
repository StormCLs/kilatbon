import 'package:flutter/material.dart';
import 'package:kilatbon/models/customer_preset.dart';
import 'package:kilatbon/models/order_form_draft.dart';
import 'package:kilatbon/screens/preset_picker_screen.dart'; 

class CustomerHeaderDelegate extends SliverPersistentHeaderDelegate {
  final CustomerFormDraft _customerFormDraft;
  final List<CustomerPreset> customerPresets;

  CustomerHeaderDelegate(
    this._customerFormDraft, {
    required this.customerPresets,
  });
  @override
  double get minExtent => 164;

  @override
  double get maxExtent => 164;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: colorScheme.surface,
      elevation: overlapsContent ? 2 : 0,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: Colors.grey.shade300),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _customerFormDraft.nameController,
              decoration: InputDecoration(
                labelText: 'Nama Pelanggan',
                isDense: true,
                // Tombol untuk membuka PresetPickerScreen khusus customer
                suffixIcon: IconButton(
                  icon: const Icon(Icons.person_search_outlined),
                  tooltip: 'Pilih dari Preset Pelanggan',
                  onPressed: customerPresets.isEmpty
                      ? null // Nonaktifkan tombol jika daftar preset masih kosong
                      : () async {
                          final selectedCustomer =
                              await Navigator.push<CustomerPreset>(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PresetPickerScreen(
                                customerSet: customerPresets,
                              ),
                            ),
                          );

                          if (selectedCustomer != null) {
                            _customerFormDraft.nameController.text =
                                selectedCustomer.name;
                            _customerFormDraft.addressController.text =
                                selectedCustomer.address ?? '';
                          }
                        },
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _customerFormDraft.addressController,
              decoration: const InputDecoration(
                labelText: 'Alamat',
                isDense: true,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant CustomerHeaderDelegate oldDelegate) {
    return oldDelegate._customerFormDraft != _customerFormDraft ||
        oldDelegate.customerPresets != customerPresets;
  }
}