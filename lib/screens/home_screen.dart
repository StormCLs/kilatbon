import 'package:flutter/material.dart';
import 'package:kilatbon/data/order_repository.dart';
import 'package:kilatbon/models/customer_order.dart';
import 'package:kilatbon/screens/order_form_screen.dart';
import 'package:kilatbon/screens/preset_manager_screen.dart';
import 'package:kilatbon/screens/receipt_screen.dart';
import 'package:kilatbon/utils/rupiah_formatter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final OrderRepository _orderRepo = OrderRepository();
  List<CustomerOrder> _customerOrder = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await _orderRepo.getOrdersByDateOrNotPaid();

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      _customerOrder = data;
    });
  }

  Future<void> _confirmAndDeleteCustomer(CustomerOrder item) async {
    if (item.id == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Pelanggan'),
        content: Text('Yakin ingin menghapus preset "${item.customerName}"?'),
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
      await _orderRepo.deleteOrder(item.id!);
      if (!mounted) return;
      _loadData();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Preset "${item.customerName}" dihapus')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("KilatBon"),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: TextButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const PresetManagerScreen()),
                );
              },
              icon: const Icon(Icons.bookmarks_outlined, size: 20),
              label: const Text("Preset"),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const OrderFormScreen()),
          );
          _loadData();
        },
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: loadOrderLists(),
      ),
    );
  }

  Widget loadOrderLists() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_customerOrder.isEmpty) {
      return const Center(child: Text("Tidak ada pesanan"));
    }
    return CustomScrollView(
      slivers: [
        _customerItemCard(),
        const SliverToBoxAdapter(
          child: SizedBox(height: 80), 
        ),
      ],
    );
  }

  SliverPadding _customerItemCard() {
    return SliverPadding(
      padding: EdgeInsets.all(16.0),
      sliver: SliverList.builder(
        itemCount: _customerOrder.length,
        itemBuilder: (context, index) {
          final order = _customerOrder[index];
          return _orderListsCard(order, context);
        }
      ),
    );
  }

  Card _orderListsCard(CustomerOrder order, BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _toggleFavoriteButton(order),
                _buildExportBadge(order.isExported),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  (order.customerName),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900
                  ),
                ),
                Text(
                  (RupiahFormatter.format(order.totalAmount)),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900
                  ),
                )
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("#${order.receiptNumber}"),
                      if (order.customerAddress != null)
                        Text(order.customerAddress!)
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () async {
                    _confirmAndDeleteCustomer(order);
                  }, 
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                  tooltip: "Hapus pesanan",
                ),
                const SizedBox(width: 15,),
                IconButton(
                  onPressed: () async {
                    await Navigator.push(
                      context, 
                      MaterialPageRoute(builder: (context) => OrderFormScreen(orderId: order.id!))
                    );
                    _loadData();
                  }, 
                  icon: Icon(Icons.edit_note),
                  tooltip: "Edit pesanan",
                ),
                const SizedBox(width: 15,),
                IconButton(
                  onPressed: () {
                    Navigator.push(
                      context, 
                      MaterialPageRoute(builder: (context) => ReceiptScreen(id: order.id!))
                    );
                  }, 
                  icon: Icon(Icons.chevron_right),
                  tooltip: "Cetak pesanan",
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Material _toggleFavoriteButton(CustomerOrder order) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(100),
        onTap: () async {
          if (order.id == null) return;
          await _orderRepo.setOrderPaidStatus(order.id!, !order.isPaid);
          await _loadData();
        },
        child: Ink(
          padding: const EdgeInsets.fromLTRB(2, 2, 6, 2),
          decoration: BoxDecoration(
            color: order.isPaid ? const Color.fromARGB(20, 76, 175, 79) : const Color.fromARGB(20, 255, 193, 7),
            borderRadius: BorderRadius.circular(100),
            border: Border.all(
              color: order.isPaid ? Colors.green : const Color.fromARGB(255, 187, 132, 4),
              width: 1.5,
            )
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                order.isPaid ? Icons.check_circle : Icons.radio_button_unchecked,
                color: order.isPaid ? Colors.green : const Color.fromARGB(255, 187, 132, 4),
                size: 22,
              ),
              const SizedBox(width: 8),
              Text(
                order.isPaid ? 'Lunas' : 'Belum Lunas',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: order.isPaid ? Colors.green.shade700 : const Color.fromARGB(255, 187, 132, 4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExportBadge(bool isExported) {
    final Color baseColor = isExported ? Colors.blue.shade700 : Colors.grey.shade600;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: baseColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isExported ? Icons.check_circle_rounded : Icons.schedule,
            size: 14,
            color: baseColor,
          ),
          const SizedBox(width: 4),
          Text(
            isExported ? 'Terekspor' : 'Belum diekspor',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: baseColor,
            ),
          ),
        ],
      ),
    );
  }
}
