import 'package:flutter/material.dart';
import 'package:kilatbon/data/preset_repository.dart';
import 'package:kilatbon/models/customer_preset.dart';
import 'package:kilatbon/models/item_preset.dart';

class PresetManagerScreen extends StatefulWidget{
  const PresetManagerScreen({super.key});

  @override
  State<PresetManagerScreen> createState() => _PresetManagerScreenState();
}

class _PresetManagerScreenState extends State<PresetManagerScreen> {
  final PresetRepository _presetRepo = PresetRepository();
  final PageController _pageController = PageController();
  final List<CustomerSetForm> _customerForm = [];
  final List<ItemSetForm> _itemForm = [];

  bool _isFirstTab = true;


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

  void _onTabTapped(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut
    );
  }

  Future<void> _loadData() async {
    final setCus = await _presetRepo.getAllCustomerPresets();
    final setItem = await _presetRepo.getAllItemPresets();

    if (!mounted) return;

    for (final form in _customerForm) {
      form.dispose();
    }
    for (final form in _itemForm) {
      form.dispose();
    }

    setState(() {
      _customerForm
        ..clear()
        ..addAll(setCus.map((cus) => CustomerSetForm(initialPreset: cus)));

      _itemForm
        ..clear()
        ..addAll(setItem.map((item) => ItemSetForm(initialPreset: item)));
    });
  }

  void _addNewItem() {setState(() => _itemForm.add(ItemSetForm()));}

  void _handleRemoveItem(int index) {
    setState(() {
      _itemForm[index].dispose();
      _itemForm.removeAt(index);
    });
  }

  void _addNewCustomer() {setState(() => _customerForm.add(CustomerSetForm()));}

  void _handleRemoveCustomer(int index) {
    setState(() {
      _customerForm[index].dispose();
      _customerForm.removeAt(index);
    });
  }

  bool get _isReady {
    final hasFormAndNotEmpty = _customerForm.every((item) => item.hasAnyInput) && _customerForm.any((item) => item.hasAnyInput);
    return hasFormAndNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Preset Manager'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (_isFirstTab) {
            _addNewCustomer();
          } else {
            _addNewItem();
          }
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ListenableBuilder(
            listenable: Listenable.merge([
              for (final item in _customerForm) item.listenable,
            ]),
            builder: (context, _) {
              return Row(
                children: [
                  FilledButton(
                    onPressed: _isReady
                        ? () async {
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
      body: SafeArea(
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverPersistentHeader(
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
              )
            ];
          },
          body: PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _isFirstTab = (index == 0);
              });
            },
            children: [
              _listTabCustomer(),
              _buildListTab('Lunas'),
            ],
          ),
        ),
      ),
    );
  }

  CustomScrollView _listTabCustomer() {
    return CustomScrollView(
      key: PageStorageKey("Lunas"),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList.builder(
            itemCount: _customerForm.length,
            itemBuilder: (context, index) {
              final item = _customerForm[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: item.nameController,
                            ),
                          ),
                          const SizedBox(width: 20.0,),
                          IconButton(
                            icon: const Icon(Icons.delete_sweep, color: Colors.redAccent),
                            onPressed: () => _handleRemoveCustomer(index),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: item.addressController,
                            ),
                          ),
                          const SizedBox(width: 20.0,),
                          Material(
                            color: Colors.transparent, // Wajib agar efek ripple InkWell terlihat
                            child: InkWell(

                              borderRadius: BorderRadius.circular(100), // Membulatkan sudut efek sentuhan
                              onTap: () async {
                                setState(() {item.isFavorite = !item.isFavorite;});
                              },
                              child: Ink(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                decoration: BoxDecoration(
                                  color: item.isFavorite ? const Color.fromARGB(20, 76, 175, 79) : const Color.fromARGB(20, 255, 193, 7),
                                  borderRadius: BorderRadius.circular(100),
                                  border: Border.all(
                                    color: item.isFavorite ? Colors.green : const Color.fromARGB(255, 187, 132, 4),
                                    width: 1.5,
                                  )
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min, // Lebar pas sesuai isi
                                  children: [
                                    Icon(
                                      item.isFavorite ? Icons.favorite : Icons.favorite_border,
                                      color: item.isFavorite ? Colors.green : const Color.fromARGB(255, 187, 132, 4),
                                      size: 22,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      "Favorite",
                                      style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        color: item.isFavorite ? Colors.green.shade700 : const Color.fromARGB(255, 187, 132, 4),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              );
            },
          )
        )
      ],
    );
  }

  // Contoh isi daftar di tiap tab (bisa diganti SliverList.builder Anda)
  Widget _buildListTab(String label) {
    return CustomScrollView(
      // Key ini penting agar posisi scroll tiap tab tersimpan rapi
      key: PageStorageKey<String>(label),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList.builder(
            itemCount: 25,
            itemBuilder: (context, index) {
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  title: Text('Item $label #${index + 1}'),
                  subtitle: const Text('Geser layar ke kanan/kiri untuk pindah tab'),
                ),
              );
            },
          ),
        ),
      ],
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

class CustomerSetForm {
  final CustomerPreset? initialPreset;
  final nameController = TextEditingController();
  final addressController = TextEditingController();
  bool isFavorite = false;

  late final Listenable listenable = Listenable.merge([
    nameController,
    addressController,
  ]);

  CustomerSetForm({this.initialPreset}) {
    nameController.text = initialPreset?.name ?? '';
    addressController.text = initialPreset?.address ?? '';
    isFavorite = initialPreset?.isFavorite ?? false;
  }

  bool get hasChanged {
    if (initialPreset == null) {
      return nameController.text.trim().isNotEmpty || addressController.text.trim().isNotEmpty || isFavorite;
    }

    final nameChanged = nameController.text.trim() != initialPreset!.name;
    final addressChanged = addressController.text.trim() != initialPreset!.address;
    final favoriteChanged = isFavorite != (initialPreset!.isFavorite ? true : false);

    return nameChanged || addressChanged || favoriteChanged;
  }

  bool get hasAnyInput {
    final hasName = nameController.text.trim().isNotEmpty;

    return hasName;
  }

  void dispose() {
    nameController.dispose();
    addressController.dispose();
  }
}

class ItemSetForm {
  final ItemPreset? initialPreset;
  final nameController = TextEditingController();
  final priceController = TextEditingController();
  bool isFavorite = false;

  late final Listenable listenable = Listenable.merge([
    nameController,
    priceController
  ]);

  ItemSetForm({this.initialPreset}) {
    nameController.text = initialPreset?.name ?? '';
    priceController.text = initialPreset != null 
        ? initialPreset!.defaultPrice.toString()
        : '';
    isFavorite = initialPreset?.isFavorite ?? false;
  }

  int get parsedPrice {
    final clean = priceController.text.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(clean) ?? 0;
  }

  bool get hasChange {
    if (initialPreset == null) {
      return nameController.text.trim().isNotEmpty || parsedPrice > 0 || isFavorite;
    }

    final nameChanged = nameController.text.trim() != initialPreset!.name;
    final priceChanged = parsedPrice != initialPreset!.defaultPrice;
    final favoriteChanged = isFavorite != (initialPreset!.isFavorite ? true : false);

    return nameChanged || priceChanged || favoriteChanged;
  }

  bool get hasAnyInput {
    final hasName = nameController.text.trim().isNotEmpty;
    final hasPrice = parsedPrice > 0;

    return hasName && hasPrice;
  }

  void dispose() {
    nameController.dispose();
    priceController.dispose();
  }
}

Future<void> saveCustomerPreset(List<CustomerSetForm> customers) async {
  final PresetRepository presetRepo = PresetRepository();
  final List<CustomerPreset> customerSet = [];

  for (final input in customers) {
    final String name = input.nameController.text.trim();
    final String? address = input.addressController.text.trim().isEmpty
      ? null
      : input.addressController.text.trim();
    final bool favorite = input.isFavorite;

    customerSet.add(
      CustomerPreset(
        name: name,
        address: address,
        isFavorite: favorite,
        createdAt: DateTime.now()
      )
    );
  }
}

Future<void> saveItemPreset(List<ItemSetForm> items) async {
  final PresetRepository presetRepo = PresetRepository();
  final List<ItemPreset> itemSet = [];

  for (final input in items) {
    final String name = input.nameController.text.trim();
    final int price = int.tryParse(input.priceController.text) ?? 1;
    final bool favorite = input.isFavorite;

    itemSet.add(
      ItemPreset(
        name: name,
        defaultPrice: price,
        isFavorite: favorite,
        createdAt: DateTime.now()
      )
    );
  }
}