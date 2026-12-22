import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kilatbon/data/preset_repository.dart';
import 'package:kilatbon/models/customer_preset.dart';
import 'package:kilatbon/models/item_preset.dart';

class PresetFormScreen extends StatefulWidget{
  final bool isFirstTab;
  const PresetFormScreen({
    super.key,
    required this.isFirstTab
  });

  @override
  State<PresetFormScreen> createState() => _PresetFormScreenState();
}

class _PresetFormScreenState extends State<PresetFormScreen> {
  final List<BasePresetForm> _forms = [];

  @override
  void initState() {
    super.initState();
    _addNewForm(); // Minimal ada 1 card saat pertama dibuka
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
      _forms[index].dispose(); // Jangan lupa dispose controller-nya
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

  bool get _isReady {
    return _forms.any((item) => item.hasAnyInput) && _forms.every((item) => item.hasAnyInput);
  }

  Future<void> _handleSave() async {
    final changedForms = _forms.where((f) => f.hasChanged).toList();

    if (widget.isFirstTab) {
      final customerForms = changedForms.whereType<CustomerSetForm>().toList();
      await saveCustomerPreset(customerForms);
    } else {
      final itemForms = changedForms.whereType<ItemSetForm>().toList();
      await saveItemPreset(itemForms);
    }

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Preset Form ${widget.isFirstTab ? "Customer" : "Item"}'),),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainer,
          ),
          height: 60,
          padding: EdgeInsets.all(4.0),
          child: ListenableBuilder(
            listenable: Listenable.merge([
              for (final item in _forms) item.listenable,
            ]),
            builder: (context, _) {
              return Row(
                children: [
                  Expanded(
                    child: Material(
                      color: Colors.white, // Pindahkan warna ke Material agar ripple terlihat
                      child: InkWell(
                        onTap: _isReady 
                          ? () {
                            _handleSave();
                            Navigator.pop(context);
                          } 
                          : null,
                        splashColor: Colors.grey.withValues(alpha: 0.2), // Warna percikan saat ditekan
                        highlightColor: Colors.grey.withValues(alpha: 0.1), // Warna saat ditahan
                        child: AnimatedContainer(
                          padding: const EdgeInsets.all(16.0),
                          duration: const Duration(milliseconds: 200),
                          alignment: Alignment.center,
                          child: const Text('Simpan dan Keluar'),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 4,),
                  Expanded(
                    child: Material(
                      color: Colors.white, // Pindahkan warna ke Material agar ripple terlihat
                      child: InkWell(
                        onTap: _isReady 
                          ? () {_handleSave();} 
                          : null,
                        splashColor: Colors.grey.withValues(alpha: 0.2), // Warna percikan saat ditekan
                        highlightColor: Colors.grey.withValues(alpha: 0.1), // Warna saat ditahan
                        child: AnimatedContainer(
                          padding: const EdgeInsets.all(16.0),
                          duration: const Duration(milliseconds: 200),
                          alignment: Alignment.center,
                          child: const Text('Simpan'),
                        ),
                      ),
                    ),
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
            return CustomerFormCard(
              key: ValueKey(currentForm),
              form: currentForm,
              onRemove: () => _removeForm(index),
              index: index,
            );
          } else if (currentForm is ItemSetForm) {
            return ItemFormCard(
              key: ValueKey(currentForm), 
              form: currentForm,
              onRemove: () => _removeForm(index), 
              index: index,
            );
          }
          return null;
        }, 
      ),
    );
  }
}

class ItemFormCard extends StatefulWidget {
  final ItemSetForm form;
  final VoidCallback onRemove;
  final int index;
  const ItemFormCard({
    super.key,
    required this.form,
    required this.onRemove,
    required this.index
  });

  @override
  State<ItemFormCard> createState() => _ItemFormCardState();
}

class _ItemFormCardState extends State<ItemFormCard> {
  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: widget.form.nameController,
                    decoration: InputDecoration(
                      labelText: "Nama barang ${widget.index + 1}",
                      border: const OutlineInputBorder()
                    )
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_sweep, color: Colors.redAccent),
                  onPressed: widget.onRemove,
                ),
              ],
            ),
            const Divider(),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: widget.form.priceController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText: "Harga",
                    )
                  ),
                ),
                const SizedBox(width: 16),
                Material(
                  color: Colors.transparent, // Wajib agar efek ripple InkWell terlihat
                  child: InkWell(

                    borderRadius: BorderRadius.circular(100), // Membulatkan sudut efek sentuhan
                    onTap: () async {
                      setState(() {widget.form.isFavorite = !widget.form.isFavorite;});
                    },
                    child: Ink(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                      decoration: BoxDecoration(
                        color: widget.form.isFavorite ? const Color.fromARGB(20, 76, 175, 79) : const Color.fromARGB(20, 255, 193, 7),
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(
                          color: widget.form.isFavorite ? Colors.green : const Color.fromARGB(255, 187, 132, 4),
                          width: 1.5,
                        )
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min, // Lebar pas sesuai isi
                        children: [
                          Icon(
                            widget.form.isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: widget.form.isFavorite ? Colors.green : const Color.fromARGB(255, 187, 132, 4),
                            size: 22,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "Favorite",
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              color: widget.form.isFavorite ? Colors.green.shade700 : const Color.fromARGB(255, 187, 132, 4),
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
  }
}

class CustomerFormCard extends StatefulWidget {
  final CustomerSetForm form;
  final VoidCallback onRemove;
  final int index;
  const CustomerFormCard({
    super.key,
    required this.form,
    required this.onRemove,
    required this.index
  });

  @override
  State<CustomerFormCard> createState() => _CustomerFormCardState();
}

class _CustomerFormCardState extends State<CustomerFormCard> {

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: widget.form.nameController,
                    decoration: InputDecoration(
                      labelText: "Nama customer ${widget.index + 1}",
                      border: const OutlineInputBorder()
                    )
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_sweep, color: Colors.redAccent),
                  onPressed: widget.onRemove,
                ),
              ],
            ),
            const Divider(),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: widget.form.addressController,
                    decoration: InputDecoration(
                      labelText: "Alamat",
                    )
                  ),
                ),
                const SizedBox(width: 16),
                Material(
                  color: Colors.transparent, // Wajib agar efek ripple InkWell terlihat
                  child: InkWell(

                    borderRadius: BorderRadius.circular(100), // Membulatkan sudut efek sentuhan
                    onTap: () async {
                      setState(() {widget.form.isFavorite = !widget.form.isFavorite;});
                    },
                    child: Ink(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                      decoration: BoxDecoration(
                        color: widget.form.isFavorite ? const Color.fromARGB(20, 76, 175, 79) : const Color.fromARGB(20, 255, 193, 7),
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(
                          color: widget.form.isFavorite ? Colors.green : const Color.fromARGB(255, 187, 132, 4),
                          width: 1.5,
                        )
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min, // Lebar pas sesuai isi
                        children: [
                          Icon(
                            widget.form.isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: widget.form.isFavorite ? Colors.green : const Color.fromARGB(255, 187, 132, 4),
                            size: 22,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "Favorite",
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              color: widget.form.isFavorite ? Colors.green.shade700 : const Color.fromARGB(255, 187, 132, 4),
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
  }
}

// 1. Buat kelas induknya (gunakan 'sealed' jika pakai Dart 3+ agar pengecekan tipe lebih ketat)
sealed class BasePresetForm {
  final nameController = TextEditingController();
  bool isFavorite = false;

  Listenable get listenable;
  bool get hasChanged;
  bool get hasAnyInput;

  void dispose() {
    nameController.dispose();
  }
}

// 2. Turunkan CustomerSetForm dari BasePresetForm
class CustomerSetForm extends BasePresetForm {
  final CustomerPreset? initialPreset;
  final addressController = TextEditingController();

  @override
  late final Listenable listenable = Listenable.merge([
    nameController,
    addressController,
  ]);

  CustomerSetForm({this.initialPreset}) {
    nameController.text = initialPreset?.name ?? '';
    addressController.text = initialPreset?.address ?? '';
    isFavorite = initialPreset?.isFavorite ?? false;
  }

  @override
  bool get hasChanged {
    if (initialPreset == null) {
      return nameController.text.trim().isNotEmpty ||
          addressController.text.trim().isNotEmpty ||
          isFavorite;
    }
    final nameChanged = nameController.text.trim() != initialPreset!.name;
    final addressChanged = addressController.text.trim() != (initialPreset!.address ?? '');
    final favoriteChanged = isFavorite != initialPreset!.isFavorite;
    return nameChanged || addressChanged || favoriteChanged;
  }

  @override
  bool get hasAnyInput => nameController.text.trim().isNotEmpty;

  @override
  void dispose() {
    super.dispose(); // otomatis dispose nameController
    addressController.dispose();
  }
}

// 3. Turunkan ItemSetForm dari BasePresetForm
class ItemSetForm extends BasePresetForm {
  final ItemPreset? initialPreset;
  final priceController = TextEditingController();

  @override
  late final Listenable listenable = Listenable.merge([
    nameController,
    priceController,
  ]);

  ItemSetForm({this.initialPreset}) {
    nameController.text = initialPreset?.name ?? '';
    priceController.text =
        initialPreset != null ? initialPreset!.defaultPrice.toString() : '0';
    isFavorite = initialPreset?.isFavorite ?? false;
  }

  int get parsedPrice {
    final clean = priceController.text.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(clean) ?? 0;
  }

  @override
  bool get hasChanged {
    if (initialPreset == null) {
      return nameController.text.trim().isNotEmpty || parsedPrice > 0 || isFavorite;
    }
    final nameChanged = nameController.text.trim() != initialPreset!.name;
    final priceChanged = parsedPrice != initialPreset!.defaultPrice;
    final favoriteChanged = isFavorite != initialPreset!.isFavorite;
    return nameChanged || priceChanged || favoriteChanged;
  }

  @override
  bool get hasAnyInput => nameController.text.trim().isNotEmpty && parsedPrice > 0;

  @override
  void dispose() {
    super.dispose();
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

  await presetRepo.insertCustomerPresetAll(customerSet);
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

  await presetRepo.insertItemPresetAll(itemSet);
}