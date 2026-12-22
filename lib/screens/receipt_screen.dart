import 'package:flutter/material.dart';
import 'package:kilatbon/data/order_repository.dart';
import 'package:kilatbon/models/customer_order.dart';
import 'package:kilatbon/utils/receipt_export_helper.dart';
import 'package:kilatbon/utils/rupiah_formatter.dart';
import 'package:kilatbon/widgets/export_options_sheet.dart';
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
  final GlobalKey _globalKey = GlobalKey();

  CustomerOrder? _order;
  bool _isLoading = true;

  Future<void> _handleExportAction(Future<bool> Function() action) async {
    final success = await action();
    if (!success || !mounted) return;

    await _orderRepo.markOrderAsExported(widget.id);
    if (mounted) {
      _loadData();
    }
  }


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
        title: Text("Struk ${_order!.receiptNumber}"),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildReceiptCard(_order!),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _showExportSheet(_order!),
                    icon: const Icon(Icons.share),
                    label: const Text("Bagikan / Simpan Nota"),
                  ),
                ),
              ),
            ],
          ),
        )
      ),
    );
  }

  void _showExportSheet(CustomerOrder order) {
    ExportOptionsSheet.show(
      context,
      title: "Ekspor Struk",
      options: [
        ExportOption(
          icon: Icons.save_alt,
          title: 'Nota tersimpan ke Galeri (Album PinStruk)',
          onTap: () => _handleExportAction(
            () => exportToImage(context, _globalKey),
          ),
        ),
        ExportOption(
          icon: Icons.share,
          title: 'Bagikan',
          onTap: () => _handleExportAction(
            () => shareImage(context, _globalKey, order.customerName),
          ),
        ),
      ],
    );
  }

  Widget _buildReceiptCard(CustomerOrder order) {
    const itemTextStyle = TextStyle(fontSize: 16, fontWeight: FontWeight.bold);

    return RepaintBoundary(
      key: _globalKey,
      child: Container(
        padding: const EdgeInsets.all(32), // Menggabungkan padding 16 + 16 yang bertumpuk
        color: Theme.of(context).colorScheme.surface,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Nama: ${order.customerName}", style: itemTextStyle),
            Text(
              "Alamat: ${order.customerAddress ?? 'No address provided'}",
              style: itemTextStyle,
            ),
            const Divider(),
            // Gunakan loop `for` karena sudah di dalam Column & SingleChildScrollView
            for (final item in order.items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Text(item.itemName, style: itemTextStyle),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        item.isCustom ? (item.customQty ?? '-') : "${item.quantity}",
                        style: itemTextStyle,
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        RupiahFormatter.format(item.totalPrice),
                        textAlign: TextAlign.right,
                        style: itemTextStyle,
                      ),
                    ),
                  ],
                ),
              ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Total Harga:",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Text(
                  RupiahFormatter.format(order.totalAmount),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}