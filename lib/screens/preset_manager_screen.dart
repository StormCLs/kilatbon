import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:kilatbon/data/preset_repository.dart';
import 'package:kilatbon/models/customer_preset.dart';
import 'package:kilatbon/models/item_preset.dart';
import 'package:kilatbon/screens/preset_form_screen.dart';
import 'package:kilatbon/utils/rupiah_formatter.dart';

class PresetManagerScreen extends StatefulWidget{
  const PresetManagerScreen({
    super.key
  });

  @override
  State<PresetManagerScreen> createState() => _PresetManagerScreenState();
}

class _PresetManagerScreenState extends State<PresetManagerScreen> {
// === 1. CONTROLLERS & REPOSITORY ===
  final PresetRepository _presetRepo = PresetRepository();
  final PageController _pageController = PageController();

  // === 2. STATE DATA & UI ===
  List<CustomerPreset> _customerSet = [];
  List<ItemPreset> _itemSet = [];
  bool _isFirstTab = true;
  bool _isSelectionMode = false;
  final Set<int> _selectedIds = {};

  // === 3. LIFECYCLE ===
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final results = await Future.wait([
      _presetRepo.getAllCustomerPresets(),
      _presetRepo.getAllItemPresets(),
    ]);

    if (!mounted) return;

    setState(() {
      _customerSet = results[0] as List<CustomerPreset>;
      _itemSet = results[1] as List<ItemPreset>;
    });
  }

  // === 4. LOGIKA TAB & SELEKSI ===
  void _onTabTapped(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  void _exitSelectionMode() {
    setState(() {
      _isSelectionMode = false;
      _selectedIds.clear();
    });
  }

  void _toggleSelection(int? id) {
    if (id == null) return;
    setState(() {
      if (!_selectedIds.add(id)) {
        _selectedIds.remove(id);
      }
    });
  }

  // === 5. NAVIGASI KE FORM ===
  Future<void> _navigateToEditForm() async {
    if (_selectedIds.isEmpty) return;

    final selectedCustomers = _isFirstTab
        ? _customerSet.where((c) => _selectedIds.contains(c.id)).toList()
        : null;
    final selectedItems = !_isFirstTab
        ? _itemSet.where((i) => _selectedIds.contains(i.id)).toList()
        : null;

    _exitSelectionMode();

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PresetFormScreen(
          isFirstTab: _isFirstTab,
          initialCustomerPresets: selectedCustomers,
          initialItemPresets: selectedItems,
        ),
      ),
    );
    _loadData();
  }

  Future<void> _confirmAndDeleteOrder(CustomerPreset item) async {
    if (item.id == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Pelanggan'),
        content: Text('Yakin ingin menghapus preset "${item.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _presetRepo.deleteCustomerPreset(item.id!);
      if (!mounted) return;
      _loadData();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Preset "${item.name}" dihapus')),
      );
    }
  }

  Future<void> _confirmAndDeleteItem(ItemPreset item) async {
    if (item.id == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Barang'),
        content: Text('Yakin ingin menghapus preset "${item.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _presetRepo.deleteItemPreset(item.id!);
      if (!mounted) return;
      _loadData();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Preset "${item.name}" dihapus')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: _isSelectionMode
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: _exitSelectionMode,
              )
            : null,
        title: Text(
          _isSelectionMode
              ? '${_selectedIds.length} Terpilih'
              : 'Preset Manager',
        ),
        actions: [
          if (!_isSelectionMode)
            TextButton.icon(
              onPressed: (_isFirstTab ? _customerSet.isEmpty : _itemSet.isEmpty)
                  ? null
                  : () => setState(() => _isSelectionMode = true),
              icon: const Icon(Icons.checklist, size: 20),
              label: const Text('Pilih Edit'),
            ),
        ],
      ),
      floatingActionButton: _isSelectionMode
          ? null
          : FloatingActionButton(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PresetFormScreen(isFirstTab: _isFirstTab),
                  ),
                );
                _loadData();
              },
              child: const Icon(Icons.add),
            ),
      bottomNavigationBar: _isSelectionMode
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton.icon(
                  onPressed: _selectedIds.isNotEmpty ? _navigateToEditForm : null,
                  icon: const Icon(Icons.edit),
                  label: Text(
                    _selectedIds.isEmpty
                        ? 'Pilih minimal 1 preset'
                        : 'Edit ${_selectedIds.length} ${_isFirstTab ? 'Pelanggan' : 'Barang'}',
                  ),
                ),
              ),
            )
          : null,
      body: SafeArea(
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              _pinnedTabbar(context)
            ];
          },
          body: PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _isFirstTab = (index == 0);
                _exitSelectionMode();
              });
            },
            children: [
              _buildPresetList(
                items: _customerSet, 
                itemBuilder: ((item) => _buildPresetCard(
                  context: context, 
                  id: item.id, 
                  title: item.name, 
                  subtitle: item.address,
                  date: DateFormat('dd MMM yyyy').format(item.createdAt),
                  isFavorite: item.isFavorite,
                  onDelete: () => _confirmAndDeleteOrder(item)
                ))
              ),
              _buildPresetList(
                items: _itemSet, 
                itemBuilder: ((item) => _buildPresetCard(
                  context: context, 
                  id: item.id, 
                  title: item.name,
                  subtitle: RupiahFormatter.format(item.defaultPrice),
                  date: DateFormat('dd MMM yyyy').format(item.createdAt),
                  isFavorite: item.isFavorite,
                  onDelete: () => _confirmAndDeleteItem(item)
                ))
              ),
            ],
          ),
        ),
      ),
    );
  }

  CustomScrollView _buildPresetList<T>({
    required List<T> items,
    required Widget Function(T item) itemBuilder,
  }) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList.separated(
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) => itemBuilder(items[index]),
          ),
        ),
      ],
    );
  }

  Card _buildPresetCard({
    required BuildContext context,
    required int? id,
    required String title,
    String? subtitle,
    required String date,
    bool isFavorite = false, // Tambahkan parameter ini
    VoidCallback? onToggleFavorite, // Opsional jika ingin bisa diklik
    required VoidCallback onDelete,
  }) {
    final isSelected = id != null && _selectedIds.contains(id);
    return Card(
      color: isSelected
          ? Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.35)
          : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onLongPress: () {
          if (id == null) return;
          setState(() => _isSelectionMode = true);
          _toggleSelection(id);
        },
        onTap: (_isSelectionMode && id != null)
            ? () => _toggleSelection(id)
            : null,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              if (_isSelectionMode) ...[
                Checkbox(
                  value: isSelected,
                  onChanged: id == null
                      ? null
                      : (_) => _toggleSelection(id),
                ),
                const SizedBox(width: 4),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    if (subtitle != null) Text(subtitle),
                    Text(date),
                  ],
                ),
              ),
              if (!_isSelectionMode) ...[
                // Tombol/Indikator Favorit
                IconButton(
                  icon: Icon(
                    isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
                    color: isFavorite ? Colors.amber : Colors.grey,
                  ),
                  tooltip: isFavorite ? 'Hapus dari favorit' : 'Jadikan favorit',
                  onPressed: onToggleFavorite,
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                  tooltip: 'Hapus preset',
                  onPressed: onDelete,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  SliverPersistentHeader _pinnedTabbar(BuildContext context) {
    return SliverPersistentHeader(
      pinned: true,
      delegate: _StickyTabBarDelegate(
        height: 64,
        child: Container(
          color: Theme.of(context).scaffoldBackgroundColor,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12)
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildTabItem(
                    title: "Customer",
                    isSelected: _isFirstTab,
                    onTap: () => _onTabTapped(0),
                  ),
                ),
                Expanded(
                  child: _buildTabItem(
                    title: "Item", 
                    isSelected: !_isFirstTab, 
                    onTap: () => _onTabTapped(1)
                  ),
                )
              ],
            ),
          ),
        )
      ),
    );
  }

  Widget _buildTabItem({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  )
                ]
              : [],
        ),
        child: Text(
          title,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? Colors.blue : Colors.grey.shade700,
          ),
        ),
      ),
    );
  }
}

class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double height;

  _StickyTabBarDelegate({required this.child, required this.height});

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return SizedBox.expand(child: child);
  }

  @override
  bool shouldRebuild(covariant _StickyTabBarDelegate oldDelegate) {
    return true;
  }
}