import 'package:flutter/material.dart';

class ExportOptionsSheet extends StatelessWidget {
  final List<ExportOption> options;
  final String title;

  const ExportOptionsSheet({
    super.key,
    required this.options,
    this.title = 'Pilih Metode Export',
  });

  // Fungsi statis untuk memudahkan pemanggilan tanpa Navigator.push manual
  static void show(BuildContext context, {required List<ExportOption> options, String? title}) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => ExportOptionsSheet(options: options, title: title ?? 'Pilih Metode Export'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: cs.primary),
            ),
            const SizedBox(height: 10),
            const Divider(),
            ...options.map((option) => ListTile(
                leading: Icon(option.icon, color: cs.primary),
                title: Text(option.title),
                onTap: () {
                  Navigator.pop(context);
                  option.onTap();
                },
              )
            ),
          ],
        ),
      ),
    );
  }
}
class ExportOption {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  ExportOption({
    required this.icon,
    required this.title,
    required this.onTap,
  });
}
