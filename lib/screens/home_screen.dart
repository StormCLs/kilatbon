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
          return Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Material(
                    color: Colors.transparent, // Wajib agar efek ripple InkWell terlihat
                    child: InkWell(

                      borderRadius: BorderRadius.circular(100), // Membulatkan sudut efek sentuhan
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
                          mainAxisSize: MainAxisSize.min, // Lebar pas sesuai isi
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
                          await _orderRepo.deleteOrder(order.id!);
                          _loadData();
                        }, 
                        icon: Icon(Icons.delete_sweep, color: Colors.redAccent),
                      ),
                      const SizedBox(width: 20,),
                      IconButton(
                        onPressed: () async {
                          await Navigator.push(
                            context, 
                            MaterialPageRoute(builder: (context) => OrderFormScreen(orderId: order.id!))
                          );
                          _loadData();
                        }, 
                        icon: Icon(Icons.edit_note),
                      ),
                      IconButton(
                        onPressed: () {
                          Navigator.push(
                            context, 
                            MaterialPageRoute(builder: (context) => ReceiptScreen(id: order.id!))
                          );
                        }, 
                        icon: Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }
      ),
    );
  }
}
