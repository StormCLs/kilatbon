import 'package:flutter/material.dart';
import 'package:kilatbon/data/order_repository.dart';
import 'package:kilatbon/models/customer_order.dart';
import 'package:kilatbon/utils/rupiah_formatter.dart';

class ReceiptScreen extends StatefulWidget{
  const ReceiptScreen ({
    super.key,
    required this.id
  });

  final int id;

  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen> {
  final OrderRepository _orderRepo = OrderRepository();
  CustomerOrder? _order;
  bool _isLoading = true;
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    final data = await _orderRepo.getOrderById(widget.id);

    if (!mounted) return;

    if (data != null) {
      setState(() {
        _order = data;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Data tidak ditemukan")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_order == null) {
      return const Scaffold(body: Center(child: Text("Data Kosong")));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('data'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.surface,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Nama: ${_order!.customerName}"),
                  Text("Alamat: ${_order!.customerAddress ?? 'No address provided'}"),
                  const Divider(),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: _order!.items.length,
                    itemBuilder: (context, index) {
                      final item = _order!.items[index];
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 4,
                              child: Text(item.itemName),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                item.isCustom
                                  ? (item.customQty ?? '-')
                                  : "${item.quantity}"
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Text(RupiahFormatter.format(item.totalPrice)),
                            ),
                          ],
                        ),
                      );
                    },
                  )
                ],
              ),
            ),
          ),
        )
      ),
    );
  }
}