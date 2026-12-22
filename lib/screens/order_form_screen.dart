import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kilatbon/data/order_repository.dart';
import 'package:kilatbon/data/preset_repository.dart';
import 'package:kilatbon/models/customer_order.dart';
import 'package:kilatbon/models/customer_preset.dart';
import 'package:kilatbon/models/item_preset.dart';
import 'package:kilatbon/models/order_item.dart';
import 'package:kilatbon/screens/preset_picker_screen.dart';
import 'package:kilatbon/screens/receipt_screen.dart';
import 'package:kilatbon/utils/rupiah_formatter.dart';
import 'package:kilatbon/widgets/customer_header_delegate.dart';

class OrderFormScreen extends StatefulWidget {
  final int? orderId;
  const OrderFormScreen({super.key, this.orderId});

  @override
  State<OrderFormScreen> createState() => _OrderFormScreenState();
}

class _OrderFormScreenState extends State<OrderFormScreen> {
  final OrderRepository _orderRepo = OrderRepository();
  final PresetRepository _presetRepo = PresetRepository();

  List<CustomerPreset> _customerPresets = [];
  List<ItemPreset> _itemPresets = [];

  final CustomerFormDraft _customerFormDraft = CustomerFormDraft();
  final List<CustomItemDraft> _customItemDraft = [];
  final List<UnitItemDraft> _unitItemDraft = [];

  final ScrollController _scrollController = ScrollController();
  final GlobalKey _section1Key = GlobalKey();
  final GlobalKey _section2Key = GlobalKey();
  final GlobalKey _bottomKey = GlobalKey();

  CustomerOrder? _existingOrder;
  bool _isLoading = false;

  bool get _isEditing => widget.orderId != null;

  @override
  void initState() {
    super.initState();
    _initScreenData();
  }

  Future<void> _initScreenData() async {
    if (_isEditing) {
      setState(() => _isLoading = true);
    }

    // 1. Selalu muat preset
    final customerData = await _presetRepo.getAllCustomerPresets();
    final itemData = await _presetRepo.getAllItemPresets();

    // 2. Jika mode edit, ambil detail order lengkap beserta items-nya
    CustomerOrder? fetchedOrder;
    if (widget.orderId != null) {
      fetchedOrder = await _orderRepo.getOrderById(widget.orderId!);
    }

    if (!mounted) return;

    setState(() {
      _customerPresets = customerData;
      _itemPresets = itemData;

      if (fetchedOrder != null) {
        _existingOrder = fetchedOrder;
        _prefillForm(fetchedOrder);
      }
      _isLoading = false;
    });
  }

  void _prefillForm(CustomerOrder order) {
    _customerFormDraft.nameController.text = order.customerName;
    _customerFormDraft.addressController.text = order.customerAddress ?? '';

    for (final item in order.items) {
      if (item.isCustom) {
        _customItemDraft.add(
          CustomItemDraft(
            initialName: item.itemName,
            initialQty: item.customQty ?? '',
            initialPrice: item.totalPrice.toString(),
          ),
        );
      } else {
        _unitItemDraft.add(
          UnitItemDraft(orderDraft: item),
        );
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _scrollToKey(GlobalKey targetKey) async {
    if (targetKey.currentContext != null) {
      await Scrollable.ensureVisible(
        targetKey.currentContext!,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        alignment: 0.2,
      );
      return;
    }

    if (_scrollController.hasClients) {
      await _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );

      if (targetKey.currentContext != null && mounted) {
        await Scrollable.ensureVisible(
          targetKey.currentContext!,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          alignment: 0.2,
        );
      }
    }
  }

  bool get _hasValidCustomItems {
    return _customItemDraft.any((item) => item.isValidItem);
  }

  bool get _hasValidUnitItems {
    return _unitItemDraft.any((item) => item.isValidItem);
  }

  bool get _hasAnyItem {
    return _hasValidCustomItems || _hasValidUnitItems;
  }

  bool get _isReady {
    final allCustomItemsValid = _customItemDraft.every(
      (item) => item.nameController.text.trim().isEmpty || item.isValidItem,
    );

    final allUnitItemsValid = _unitItemDraft.every(
      (item) => item.isValidItem,
    );

    final hasCustomer = _customerFormDraft.hasAnyInput;

    return hasCustomer && _hasAnyItem && allCustomItemsValid && allUnitItemsValid;
  }

  void _addNewUnit(ItemPreset preset) {
    setState(() {
      final existingIndex = _unitItemDraft.indexWhere(
        (draft) =>
            draft.orderDraft.itemName == preset.name &&
            draft.orderDraft.unitPrice == preset.defaultPrice,
      );

      if (existingIndex != -1) {
        final currentQty =
            int.tryParse(_unitItemDraft[existingIndex].qtyController.text) ?? 1;
        _unitItemDraft[existingIndex].qtyController.text =
            (currentQty + 1).toString();
      } else {
        _unitItemDraft.add(
          UnitItemDraft(
            orderDraft: OrderItem.fromPreset(preset),
          ),
        );
      }
    });
  }

  void _handeRemoveUnit(int index) {
    setState(() {
      _unitItemDraft[index].dispose();
      _unitItemDraft.removeAt(index);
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

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Order' : 'Buat Order Baru'),),
      floatingActionButton: FloatingActionButton(
        onPressed: null, // Dikosongkan karena klik ditangani oleh PopupMenuButton di dalamnya
        tooltip: 'Lompat ke bagian',
        child: PopupMenuButton<GlobalKey>(
          icon: const Icon(Icons.unfold_more), // Ikon navigasi atas-bawah
          offset: const Offset(0, -160), // Mengatur posisi menu agar muncul rapi di atas FAB
          onSelected: (GlobalKey selectedKey) {
            _scrollToKey(selectedKey);
          },
          itemBuilder: (BuildContext context) => [
            PopupMenuItem<GlobalKey>(
              value: _section1Key,
              child: const Row(
                children: [
                  Icon(Icons.playlist_add, size: 20),
                  SizedBox(width: 8),
                  Text('Tombol List 1'),
                ],
              ),
            ),
            PopupMenuItem<GlobalKey>(
              value: _section2Key,
              child: const Row(
                children: [
                  Icon(Icons.playlist_add, size: 20),
                  SizedBox(width: 8),
                  Text('Tombol List 2'),
                ],
              ),
            ),
            PopupMenuItem<GlobalKey>(
              value: _bottomKey,
              child: const Row(
                children: [
                  Icon(Icons.vertical_align_bottom, size: 20),
                  SizedBox(width: 8),
                  Text('Paling Bawah'),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _isLoading ? null : _buildBottomBar(),
      body: _isLoading 
      ? const Center(child: CircularProgressIndicator())
      : CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverPersistentHeader(
            pinned: true,
            delegate: CustomerHeaderDelegate(_customerFormDraft),
          ),
          _buildPresetSelectorSliver(),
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
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            sliver: SliverList.separated(
              itemCount: _unitItemDraft.length,
              separatorBuilder: (BuildContext context, int index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final itemUnit = _unitItemDraft[index];
                return UnitItemCard(
                  draft: itemUnit,
                  onDelete: () => _handeRemoveUnit(index),
                );
              }, 
            ),
          ),
          SliverToBoxAdapter(
            key: _section2Key,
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
                key: _bottomKey,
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

  SliverToBoxAdapter _buildPresetSelectorSliver() {
    return SliverToBoxAdapter(
      key: _section1Key,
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
                for (int i = 0; i < visibleCount; i++) ...[
                  if (i > 0) const SizedBox(width: spacing),
                  SizedBox(
                    width: itemWidth,
                    child: InkWell(
                      onTap: () => _addNewUnit(_itemPresets[i]),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _itemPresets[i].name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              RupiahFormatter.format(_itemPresets[i].defaultPrice),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
                if (isOverflowing) ...[
                  const SizedBox(width: spacing),
                  _buildMorePresetButton(moreButtonWidth),
                ],
              ],
            );
          },
        )
      ),
    );
  }

  SizedBox _buildMorePresetButton(double moreButtonWidth) {
    return SizedBox(
      width: moreButtonWidth,
      child: OutlinedButton(
        onPressed: () async {
          // 1. Kirim _itemPresets dan tangkap hasil kembalian berupa List<ItemPreset>
          final selectedItems = await Navigator.push<List<ItemPreset>>(
            context,
            MaterialPageRoute(
              builder: (context) => PresetPickerScreen(
                itemSet: _itemPresets,
                alreadySelectedItemNames: _unitItemDraft
                    .map((draft) => draft.orderDraft.itemName)
                    .toList(),
              ),
            ),
          );

          // 2. Jika pengguna memilih item dan menekan tombol Tambahkan
          if (selectedItems != null && selectedItems.isNotEmpty) {
            for (final preset in selectedItems) {
              _addNewUnit(preset);
            }
          }
        },
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: const Text(
          'Lainnya',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  SafeArea _buildBottomBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ListenableBuilder(
          listenable: Listenable.merge([
            _customerFormDraft.listenable,
            for (final item in _customItemDraft) item.listenable,
            for (final item in _unitItemDraft) item.listenable,
          ]),
          builder: (context, _) {
            return Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: _isReady
                        ? () async {
                            await saveOrder(
                              _customerFormDraft,
                              _customItemDraft,
                              _unitItemDraft,
                              existingOrder: _existingOrder, // <-- Tambahkan baris ini
                            );
                            if (context.mounted) Navigator.of(context).pop(true);
                          }
                        : null,
                    child: const Text('Simpan dan keluar'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _isReady
                        ? () async {
                            final savedOrderId = await saveOrder(
                              _customerFormDraft,
                              _customItemDraft,
                              _unitItemDraft,
                              existingOrder: _existingOrder,
                            );
                            if (!context.mounted) return;

                            await Navigator.push(
                              context, 
                              MaterialPageRoute(builder: (context) => ReceiptScreen(id: savedOrderId))
                            );
                          }
                        : null,
                    child: const Text('Simpan dan lihat'),
                  ),
                ),
              ],
            );
          },
        ),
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
            // 1. Bungkus Column dengan Expanded agar mengambil sisa ruang kiri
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
            const SizedBox(width: 12),

            // 2. Bungkus TextField dengan SizedBox agar lebarnya terkunci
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

class CustomerFormDraft {
  final nameController = TextEditingController();
  final addressController = TextEditingController();

  CustomerFormDraft({String? initialName, String? initialAddress}) {
    nameController.text = initialName ?? '';
    addressController.text = initialAddress ?? '';
  }

  late final Listenable listenable = Listenable.merge([
    nameController,
    addressController,
  ]);

  bool get hasAnyInput {
    return nameController.text.trim().isNotEmpty;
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

  // Tetap int agar aman dipakai untuk perhitungan total
  int get parsedPrice {
    final clean = priceController.text.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(clean) ?? 0;
  }

  // Helper untuk mengecek apakah field harga berisi angka yang valid (tidak kosong)
  bool get hasValidPriceText {
    final clean = priceController.text.replaceAll(RegExp(r'[^0-9]'), '');
    return clean.isNotEmpty && int.tryParse(clean) != null;
  }

  bool get isValidItem {
    return nameController.text.trim().isNotEmpty && hasValidPriceText;
  }

  bool get hasAnyInput {
    final hasName = nameController.text.trim().isNotEmpty;
    final hasQty = qtyController.text.trim().isNotEmpty;
    final hasPrice = hasValidPriceText && parsedPrice > 0;
    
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

  // Karena hanya 1 controller, bisa langsung memakai qtyController
  Listenable get listenable => qtyController;

  // Helper untuk membaca angka qty secara bersih (0 jika kosong/tidak valid)
  int get parsedQty {
    final clean = qtyController.text.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(clean) ?? 0;
  }

  // Valid jika teks tidak kosong dan angka kuantitas minimal 1 (sesuai assert OrderItem.perUnit)
  bool get isValidItem {
    final clean = qtyController.text.replaceAll(RegExp(r'[^0-9]'), '');
    return clean.isNotEmpty && parsedQty > 0;
  }

  // Mengecek apakah field qty berisi teks (untuk konsistensi dengan CustomItemDraft)
  bool get hasAnyInput {
    return qtyController.text.trim().isNotEmpty;
  }

  OrderItem toOrderItem() {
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
  List<UnitItemDraft> unitItem, {
  CustomerOrder? existingOrder, // Tambahkan parameter opsional ini
}) async {
  final OrderRepository orderRepo = OrderRepository();

  final String name = customer.nameController.text.trim();
  final String? address = customer.addressController.text.trim().isEmpty
      ? null
      : customer.addressController.text.trim();

  final List<OrderItem> items = [];

  // 1. Konversi UnitItemDraft -> OrderItem.perUnit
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

  // 2. Konversi CustomItemDraft -> OrderItem.custom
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

  if (existingOrder != null) {
    // MODE EDIT: Pertahankan id, receiptNumber, createdAt, dan isPaid lama
    final updatedDraft = existingOrder.copyWith(
      customerName: name,
      customerAddress: address,
      items: items,
    );

    final finalUpdatedOrder = updatedDraft.copyWith(
      totalAmount: updatedDraft.calculatedTotal,
    );

    await orderRepo.updateOrder(finalUpdatedOrder);
    return existingOrder.id!;
  } else {
    // MODE TAMBAH BARU
    final now = DateTime.now();
    final datePrefix = 'KB-'
        '${now.day.toString().padLeft(2, '0')}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.year}-';

    final draftOrder = CustomerOrder(
      receiptNumber: datePrefix,
      customerName: name,
      customerAddress: address,
      items: items,
      totalAmount: 0,
      createdAt: now,
    );

    final finalOrder = draftOrder.copyWith(
      totalAmount: draftOrder.calculatedTotal,
    );

    return await orderRepo.insertOrder(finalOrder);
  }
}