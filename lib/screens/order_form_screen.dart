import 'package:flutter/material.dart';
import 'package:kilatbon/data/order_repository.dart';
import 'package:kilatbon/data/preset_repository.dart';
import 'package:kilatbon/models/customer_order.dart';
import 'package:kilatbon/models/customer_preset.dart';
import 'package:kilatbon/models/item_preset.dart';
import 'package:kilatbon/models/order_form_draft.dart';
import 'package:kilatbon/models/order_item.dart';
import 'package:kilatbon/screens/preset_picker_screen.dart';
import 'package:kilatbon/utils/rupiah_formatter.dart';
import 'package:kilatbon/widgets/customer_header_delegate.dart';
import 'package:kilatbon/widgets/order_item_cards.dart';

class OrderFormScreen extends StatefulWidget {
  final int? orderId;
  const OrderFormScreen({super.key, this.orderId});

  @override
  State<OrderFormScreen> createState() => _OrderFormScreenState();
}

class _OrderFormScreenState extends State<OrderFormScreen> {
  // ===========================================================================
  // 1. DEPENDENCIES & STATE VARIABLES
  // ===========================================================================
  final OrderRepository _orderRepo = OrderRepository();
  final PresetRepository _presetRepo = PresetRepository();

  final ScrollController _scrollController = ScrollController();
  final GlobalKey _section1Key = GlobalKey();
  final GlobalKey _section2Key = GlobalKey();
  final GlobalKey _bottomKey = GlobalKey();

  final CustomerFormDraft _customerFormDraft = CustomerFormDraft();
  final List<CustomItemDraft> _customItemDraft = [];
  final List<UnitItemDraft> _unitItemDraft = [];

  List<CustomerPreset> _customerPresetsForPicker = [];
  List<ItemPreset> _itemPresets = [];

  CustomerOrder? _existingOrder;
  bool _isLoading = false;

  // ===========================================================================
  // 2. COMPUTED GETTERS & VALIDATION
  // ===========================================================================
  bool get _isEditing => widget.orderId != null;

  bool get _hasValidCustomItems =>
      _customItemDraft.any((item) => item.isValidItem);

  bool get _hasValidUnitItems =>
      _unitItemDraft.any((item) => item.isValidItem);

  bool get _hasAnyItem => _hasValidCustomItems || _hasValidUnitItems;

  bool get _isReady {
    final allCustomItemsValid =
        _customItemDraft.every((item) => item.isValidItem);
    final allUnitItemsValid =
        _unitItemDraft.every((item) => item.isValidItem);
    final hasCustomer = _customerFormDraft.hasAnyInput;

    return hasCustomer &&
        _hasAnyItem &&
        allCustomItemsValid &&
        allUnitItemsValid;
  }

  bool get _hasUnsavedChanges {
    final currentName = _customerFormDraft.nameController.text.trim();
    final currentAddress = _customerFormDraft.addressController.text.trim();

    // 1. Mode Tambah Baru: dianggap berubah jika ada satu pun input/item yang diisi
    if (!_isEditing || _existingOrder == null) {
      return currentName.isNotEmpty ||
          currentAddress.isNotEmpty ||
          _customItemDraft.isNotEmpty ||
          _unitItemDraft.isNotEmpty;
    }

    // 2. Mode Edit: bandingkan dengan data awal di _existingOrder
    final old = _existingOrder!;
    if (currentName != old.customerName.trim() ||
        currentAddress != (old.customerAddress ?? '').trim()) {
      return true;
    }

    final oldCustomItems = old.items.where((i) => i.isCustom).toList();
    final oldUnitItems = old.items.where((i) => !i.isCustom).toList();

    if (_customItemDraft.length != oldCustomItems.length ||
        _unitItemDraft.length != oldUnitItems.length) {
      return true;
    }

    for (int i = 0; i < _customItemDraft.length; i++) {
      final draft = _customItemDraft[i];
      final orig = oldCustomItems[i];
      if (draft.nameController.text.trim() != orig.itemName.trim() ||
          draft.qtyController.text.trim() != (orig.customQty ?? '').trim() ||
          draft.parsedPrice != orig.totalPrice) {
        return true;
      }
    }

    for (int i = 0; i < _unitItemDraft.length; i++) {
      final draft = _unitItemDraft[i];
      final orig = oldUnitItems[i];
      if (draft.orderDraft.itemName != orig.itemName ||
          draft.orderDraft.unitPrice != orig.unitPrice ||
          draft.parsedQty != orig.quantity) {
        return true;
      }
    }

    return false;
  }

  // ===========================================================================
  // 3. LIFECYCLE METHODS
  // ===========================================================================
  @override
  void initState() {
    super.initState();
    _initScreenData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _customerFormDraft.dispose();
    for (final item in _customItemDraft) {
      item.dispose();
    }
    for (final item in _unitItemDraft) {
      item.dispose();
    }
    super.dispose();
  }

  // ===========================================================================
  // 4. DATA LOADING & PREFILL
  // ===========================================================================
  Future<void> _initScreenData() async {
    if (_isEditing) {
      setState(() => _isLoading = true);
    }

    final customerData = await _presetRepo.getAllCustomerPresets();
    final itemData = await _presetRepo.getAllItemPresets();

    CustomerOrder? fetchedOrder;
    if (widget.orderId != null) {
      fetchedOrder = await _orderRepo.getOrderById(widget.orderId!);
    }

    if (!mounted) return;

    setState(() {
      _customerPresetsForPicker = customerData;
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
        _unitItemDraft.add(UnitItemDraft(orderDraft: item));
      }
    }
  }

  // ===========================================================================
  // 5. FORM ACTIONS (CRUD ITEM & SAVE)
  // ===========================================================================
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
          UnitItemDraft(orderDraft: OrderItem.fromPreset(preset)),
        );
      }
    });
  }

  void _handleRemoveUnit(int index) {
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

  bool _isSaving = false;
  bool _hasSavedChanges = false;

  Future<void> _handleSave({required bool openReceipt}) async {
    if (_isSaving) return;

    setState(() => _isSaving = true);
    try {
      final savedOrderId = await _orderRepo.saveOrderFromDraft(
        customer: _customerFormDraft,
        customItems: _customItemDraft,
        unitItems: _unitItemDraft,
        existingOrder: _existingOrder,
      );

      final refreshedOrder = await _orderRepo.getOrderById(savedOrderId);
      if (!mounted) return;

      setState(() {
        if (refreshedOrder != null) {
          _existingOrder = refreshedOrder;
        }
        _hasSavedChanges = true;
      });

      if (openReceipt) {
        Navigator.of(context).pop(
          OrderFormResult(saved: true, openReceiptId: savedOrderId),
        );
      } else {
        Navigator.of(context).pop(
          const OrderFormResult(saved: true),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  // ===========================================================================
  // 6. UI HELPERS & BUILDERS
  // ===========================================================================
  Future<void> _scrollToKey(GlobalKey targetKey) async {
    // 1. Lepas fokus agar EditableText tidak berebut posisi scroll dengan keyboard
    FocusManager.instance.primaryFocus?.unfocus();

    // Tunggu sebentar agar perubahan viewInsets mulai diterapkan
    await Future<void>.delayed(const Duration(milliseconds: 120));
    if (!mounted) return;

    final targetContext = targetKey.currentContext;
    if (targetContext != null) {
      await Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
        alignment: 0.15,
      );
      return;
    }

    // 2. Fallback jika sliver belum ter-build (misalnya _bottomKey)
    if (_scrollController.hasClients) {
      final pos = _scrollController.position;
      await _scrollController.animateTo(
        pos.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );

      if (!mounted || targetKey.currentContext == null) return;
      await Scrollable.ensureVisible(
        targetKey.currentContext!,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        alignment: 0.15,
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

  @override
  Widget build(BuildContext context) {

    return ListenableBuilder(
      listenable: Listenable.merge([
        _customerFormDraft.listenable,
        for (final item in _customItemDraft) item.listenable,
        for (final item in _unitItemDraft) item.listenable,
      ]),
      builder: (context, child) {
        return PopScope(
          canPop: !_hasUnsavedChanges || _hasSavedChanges,
          onPopInvokedWithResult: (bool didPop, dynamic result) async {
            if (didPop) return;

            final shouldDiscard = await _showDiscardDialog();
            if (shouldDiscard && context.mounted) {
              Navigator.of(context).pop(OrderFormResult(saved: _hasSavedChanges));
            }
          },
          child: child!,
        );
      },
      child: _mainContent(),
    );
  }

  Scaffold _mainContent() {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Order' : 'Buat Order Baru'),),
      floatingActionButton: PopupMenuButton<GlobalKey>(
        tooltip: 'Lompat ke bagian',
        offset: const Offset(0, -160), // Mengatur posisi menu agar muncul rapi di atas tombol
        onSelected: _scrollToKey,
        itemBuilder: (context) => [
          _buildJumpMenuItem(_section1Key, Icons.playlist_add, 'Preset item'),
          _buildJumpMenuItem(_section2Key, Icons.playlist_add, 'Item manual'),
          _buildJumpMenuItem(_bottomKey, Icons.vertical_align_bottom, 'Paling Bawah'),
        ],
        child: Material(
          color: Theme.of(context).colorScheme.primaryContainer,
          elevation: 6,
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            width: 56,
            height: 56,
            child: Icon(
              Icons.unfold_more,
              color: Theme.of(context).colorScheme.onPrimaryContainer,
            ),
          ),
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
            delegate: CustomerHeaderDelegate(_customerFormDraft, customerPresets: _customerPresetsForPicker),
          ),
          _buildPresetSelectorSliver(),
          if (_unitItemDraft.isNotEmpty)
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
                  onDelete: () => _handleRemoveUnit(index),
                );
              }, 
            ),
          ),
          SliverToBoxAdapter(
            key: _section2Key,
          ),
          if (_customItemDraft.isNotEmpty)
            SliverToBoxAdapter(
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
                  _PresetQuickChip(
                    title: _itemPresets[i].name, 
                    width: itemWidth,
                    subtitle: RupiahFormatter.format(_itemPresets[i].defaultPrice),
                    onTap: () => _addNewUnit(_itemPresets[i])
                  )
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

  PopupMenuItem<GlobalKey> _buildJumpMenuItem(
    GlobalKey key,
    IconData icon,
    String label,
  ) {
    return PopupMenuItem<GlobalKey>(
      value: key,
      child: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Text(label),
        ],
      ),
    );
  }

  SizedBox _buildMorePresetButton(double moreButtonWidth) {
    return SizedBox(
      width: moreButtonWidth,
      child: OutlinedButton(
        onPressed: () async {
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
            final canSubmit = _isReady && !_isSaving;

            return Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: canSubmit ? () => _handleSave(openReceipt: false) : null,
                    child: const Text('Simpan dan keluar'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: canSubmit ? () => _handleSave(openReceipt: true) : null,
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

class _PresetQuickChip extends StatelessWidget {
  final String title;
  final String? subtitle;
  final double width;
  final VoidCallback onTap;

  const _PresetQuickChip({
    required this.title,
    this.subtitle,
    required this.width,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: InkWell(
        onTap: onTap,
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
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              if (subtitle != null && subtitle!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class OrderFormResult {
  final bool saved;
  final int? openReceiptId;

  const OrderFormResult({
    required this.saved,
    this.openReceiptId,
  });
}