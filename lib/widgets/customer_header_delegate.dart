import 'package:flutter/material.dart';
import 'package:kilatbon/screens/order_form_screen.dart';

class CustomerHeaderDelegate extends SliverPersistentHeaderDelegate {
  final CustomerFormDraft _customerFormDraft;

  CustomerHeaderDelegate(this._customerFormDraft);

  @override
  double get minExtent => 150;

  @override
  double get maxExtent => 150;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: _customerFormDraft.nameController,
            decoration: InputDecoration(labelText: "Nama Pelanggan"),
          ),
          TextField(
            controller: _customerFormDraft.addressController,
            decoration: InputDecoration(labelText: "Alamat"),
          ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(covariant CustomerHeaderDelegate oldDelegate) {
    return oldDelegate._customerFormDraft != _customerFormDraft;
  }
}