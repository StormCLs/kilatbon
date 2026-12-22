import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kilatbon/models/order_form_draft.dart';
import 'package:kilatbon/utils/rupiah_formatter.dart';

class CustomItemCard extends StatelessWidget {
  const CustomItemCard({
    super.key,
    required this.draft,
    required this.onDelete
  });

  final CustomItemDraft draft;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            _upperRow(),
            _bottomRow()
          ]
        )
      )
    );
  }

  Row _bottomRow() {
    return Row(
      children: [
        Expanded(
          flex: 1,
          child: TextField(
            controller: draft.qtyController,
            decoration: const InputDecoration(
              labelText: 'Qty',
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: TextField(
            controller: draft.priceController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              labelText: 'Harga',
            ),
          ),
        )
      ]
    );
  }

  Row _upperRow() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: draft.nameController,
            decoration: const InputDecoration(
              labelText: 'Nama Barang',
            ),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
          onPressed: onDelete,
          tooltip: "Hapus item",
        ),
      ]
    );
  }
}

class UnitItemCard extends StatelessWidget {
  const UnitItemCard({
    super.key,
    required this.draft,
    required this.onDelete,
  });

  final UnitItemDraft draft;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    draft.orderDraft.itemName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    RupiahFormatter.format(draft.orderDraft.unitPrice ?? 0),
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                  ),
                ],
              ),
            ),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: draft.qtyController,
              builder: (context, value, _) {
                final qty = int.tryParse(value.text) ?? 0;
                final unitPrice = draft.orderDraft.unitPrice ?? 0;

                return Text(
                  RupiahFormatter.format(unitPrice * qty),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                );
              },
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 72,
              child: TextField(
                controller: draft.qtyController,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Qty',
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 4),

            // 3. Pasang tombol hapus untuk menggunakan parameter onDelete
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              tooltip: 'Hapus item',
            ),
          ],
        ),
      ),
    );
  }
}
