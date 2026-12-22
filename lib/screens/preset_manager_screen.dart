import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:kilatbon/data/preset_repository.dart';
import 'package:kilatbon/models/customer_preset.dart';
import 'package:kilatbon/models/item_preset.dart';
import 'package:kilatbon/screens/preset_form_screen.dart';
import 'package:kilatbon/utils/rupiah_formatter.dart';

class PresetManagerScreen extends StatefulWidget{
  const PresetManagerScreen({super.key});

  @override
  State<PresetManagerScreen> createState() => _PresetManagerScreenState();
}

class _PresetManagerScreenState extends State<PresetManagerScreen> {
  final PresetRepository _presetRepo = PresetRepository();
  final PageController _pageController = PageController();
  List<CustomerPreset> _customerSet = [];
  List<ItemPreset> _itemSet = [];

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

    setState(() {
      _customerSet = setCus;
      _itemSet = setItem;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Preset Manager'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context, 
            MaterialPageRoute(builder: (context) => PresetFormScreen(isFirstTab: _isFirstTab))
          );
          setState(() {
            _loadData();
          });
        },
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
              _listTabCustomerSet(),
              _listTabItemSet(),
            ],
          ),
        ),
      ),
    );
  }

  CustomScrollView _listTabCustomerSet() {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList.separated(
            itemCount: _customerSet.length,
            separatorBuilder: (BuildContext context, int index) => const SizedBox(height: 10,),
            itemBuilder: (context, index) {
              final item = _customerSet[index];
              return Card(
                child: Padding(
                  padding: EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.name),
                              if (item.address != null) Text(item.address!),
                              Text(DateFormat('dd MMM yyyy').format(item.createdAt))
                            ],
                          )
                        ],
                      )
                    ],
                  ),
                ),
              );
            }
          )
        )
      ],
    );
  }

  CustomScrollView _listTabItemSet() {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList.separated(
            itemCount: _itemSet.length,
            separatorBuilder: (BuildContext context, int index) => const SizedBox(height: 10,),
            itemBuilder: (context, index) {
              final item = _itemSet[index];
              return Card(
                child: Padding(
                  padding: EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.name),
                              Text(RupiahFormatter.format(item.defaultPrice)),
                              Text(DateFormat('dd MMM yyyy').format(item.createdAt))
                            ],
                          )
                        ],
                      )
                    ],
                  ),
                ),
              );
            }
          )
        )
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