import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kilatbon/data/order_repository.dart';
import 'package:kilatbon/data/preset_repository.dart';
import 'package:kilatbon/models/customer_order.dart';
import 'package:kilatbon/models/customer_preset.dart';
import 'package:kilatbon/models/item_preset.dart';
import 'package:kilatbon/models/order_item.dart';
import 'package:kilatbon/widgets/customer_header_delegate.dart';

class OrderFormScreen extends StatefulWidget {
  const OrderFormScreen({super.key});

  @override
  State<OrderFormScreen> createState() => _OrderFormScreenState();
}

class _OrderFormScreenState extends State<OrderFormScreen> {
  final PresetRepository _presetRepo = PresetRepository();
  List<ItemPreset> _itemPresets = [];
  List<CustomerPreset> _customerPresets = [];
  final List<OrderItem> _orderDraft = [];
  final CustomerFormDraft _customerFormDraft = CustomerFormDraft();
  final List<CustomItemDraft> _customItemDraft = [];
  final List<UnitItemDraft> _unitItemDraft = [];

  bool get _hasValidCustomItems {
    return _customItemDraft.any((item) => item.isValidItem);
  }

  bool get _hasAnyItem {
    return _hasValidCustomItems ||
        _orderDraft.isNotEmpty;
  }

  bool get _isReady {
    final customItemsOk = _customItemDraft.every(
      (item) => !item.hasAnyInput || item.isValidItem,
    );

    return _hasAnyItem && customItemsOk;
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final customerData = await _presetRepo.getAllCustomerPresets();
    final itemData = await _presetRepo.getAllItemPresets();

    if(!mounted) return;

    setState(() {
      _customerPresets = customerData;
      _itemPresets = itemData;
    });
  }

  void _addNewItem() {
    setState(() {
      _customItemDraft.add(CustomItemDraft());
    });
  }

  void _handleRemoveItem(int index) {
    setState(() {
      _customItemDraft[index].dispose();
      _customItemDraft.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final groupOneItems = List.generate(
      12,
      (i) => 'Item Per-Unit #${i + 1}',
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Form Order (Preview Sliver)')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ListenableBuilder(
            listenable: Listenable.merge([
              for (final item in _customItemDraft) item.listenable,
            ]),
            builder: (context, _) {
              return Row(
                children: [
                  FilledButton(
                    onPressed: _isReady
                        ? () async {
                            await saveOrder(
                              _customerFormDraft,
                              _customItemDraft,
                              _unitItemDraft,
                            );
                            if (context.mounted) Navigator.of(context).pop();
                          }
                        : null,
                    child: const Text('Simpan dan keluar'),
                  ),
                  FilledButton(
                    onPressed: _isReady ? () {} : null,
                    child: const Text('Simpan dan lihat'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverPersistentHeader(
            pinned: true,
            delegate: CustomerHeaderDelegate(_customerFormDraft),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (_itemPresets.isEmpty) {
                    return Center(child: const Text("Preset Kosong")); 
                  }

                  const double itemWidth = 100.0;
                  const double moreButtonWidth = 85.0;
                  const double spacing = 8.0;

                  final double availableWidth = constraints.maxWidth;
                  final double totalAllItemsWidth = (_itemPresets.length * itemWidth) + ((_itemPresets.length - 1) * spacing);

                  final bool isOverflowing = totalAllItemsWidth > availableWidth;

                  int visibleCount = _itemPresets.length;
                  if (isOverflowing) {
                    // Sisakan ruang untuk tombol "Lainnya" + 1 jarak (spacing) sebelum tombol
                    final double widthForItems = availableWidth - moreButtonWidth - spacing;
                    visibleCount = (widthForItems / (itemWidth + spacing)).floor();
                    
                    // Pastikan minimal 1 item tetap tampil meski layar sangat sempit
                    if (visibleCount < 1) visibleCount = 1;
                  }

                  return Row(
                    children: [
                    ],
                  );
                },
              )
            ),
          ),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(
                'Item Per-Unit',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            sliver: SliverList.builder(
              itemCount: groupOneItems.length,
              itemBuilder: (context, index) {
                return _PreviewItemCard(
                  label: groupOneItems[index],
                  subtitle: 'Qty unit + tap preset',
                );
              },
            ),
          ),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text(
                'Item Kustom',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            sliver: SliverList.builder(
              itemCount: _customItemDraft.length,
              itemBuilder: (context, index) {
                final item = _customItemDraft[index];
                return CustomItemCard(
                  key: ObjectKey(item),
                  draft: item,
                  onDelete: () => _handleRemoveItem(index),
                );
              },
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton(
                onPressed: _addNewItem, 
                child: const Icon(Icons.add_shopping_cart),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
    );
  }
}

class _PreviewItemCard extends StatelessWidget {
  const _PreviewItemCard({
    required this.label,
    required this.subtitle,
  });

  final String label;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(label),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.drag_handle),
      ),
    );
  }
}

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
          icon: const Icon(Icons.delete_sweep, color: Colors.redAccent),
          onPressed: onDelete,
        ),
      ]
    );
  }
}

class CustomerFormDraft {
  final nameController = TextEditingController();
  final addressController = TextEditingController();

  CustomerFormDraft({String? initialName, String? initialAddress}) {
    nameController.text = initialName ?? '';
    addressController.text = initialAddress ?? '';
  }

  void dispose() {
    nameController.dispose();
    addressController.dispose();
  }
}

class CustomItemDraft {
  final nameController = TextEditingController();
  final qtyController = TextEditingController();
  final priceController = TextEditingController(text: '0');

  late final Listenable listenable = Listenable.merge([
    nameController,
    qtyController,
    priceController,
  ]);

  CustomItemDraft({
    String? initialName,
    String? initialQty,
    String? initialPrice,
  }) {
    nameController.text = initialName ?? '';
    qtyController.text = initialQty ?? '';
    priceController.text = initialPrice ?? '0';
  }

  int get parsedPrice {
    final clean = priceController.text.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(clean) ?? 0;
  }

  bool get isValidItem {
    return nameController.text.trim().isNotEmpty && parsedPrice > 0;
  }

  bool get hasAnyInput {
    final hasName = nameController.text.trim().isNotEmpty;
    final hasQty = qtyController.text.trim().isNotEmpty;
    final hasPrice = parsedPrice > 0;
    return hasName || hasQty || hasPrice;
  }

  void dispose() {
    nameController.dispose();
    qtyController.dispose();
    priceController.dispose();
  }
}

class UnitItemDraft {
  final OrderItem orderDraft;
  final qtyController = TextEditingController();

  UnitItemDraft({required this.orderDraft}) {
    qtyController.text = orderDraft.quantity.toString();
  }

  OrderItem toOrderItem() {
    final parsedQty = int.tryParse(qtyController.text) ?? 1;
    final safeQty = parsedQty > 0 ? parsedQty : 1;

    return OrderItem.perUnit(
      itemName: orderDraft.itemName,
      quantity: safeQty,
      unitPrice: orderDraft.unitPrice!,
    );
  }

  void dispose() {
    qtyController.dispose();
  }
}

Future<int> saveOrder(
  CustomerFormDraft customer,
  List<CustomItemDraft> customItem,
  List<UnitItemDraft> unitItem,
) async {
  final OrderRepository orderRepo = OrderRepository();

  final String name = customer.nameController.text.trim();
  final String? address = customer.addressController.text.trim().isEmpty
      ? null
      : customer.addressController.text.trim();

  final List<OrderItem> items = [];
  String generateReceipt(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();

    return "KB-$day$month$year-";
  }

  for (final input in unitItem) {
    final parsedQty = int.tryParse(input.qtyController.text) ?? 1;
    final safeQty = parsedQty > 0 ? parsedQty : 1;

    items.add(
      OrderItem.perUnit(
        itemName: input.orderDraft.itemName,
        quantity: safeQty,
        unitPrice: input.orderDraft.unitPrice ?? 0,
      ),
    );
  }

  for (final input in customItem) {
    final itemName = input.nameController.text.trim();
    if (itemName.isEmpty) continue;

    final parsedPrice = int.tryParse(input.priceController.text) ?? 0;
    final safePrice = parsedPrice >= 0 ? parsedPrice : 0;

    items.add(
      OrderItem.custom(
        itemName: itemName,
        customQty: input.qtyController.text,
        totalPrice: safePrice,
      ),
    );
  }

  final draftOrder = CustomerOrder(
    receiptNumber: generateReceipt(DateTime.now()),
    customerName: name,
    customerAddress: address,
    items: items,
    totalAmount: 0,
  );

  final finalOrder = draftOrder.copyWith(
    totalAmount: draftOrder.calculatedTotal,
  );

  return await orderRepo.insertOrder(finalOrder);
}