import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'state.dart';
import 'theme.dart';

const banks = [
  ('Хаан банк', 'khan', Color(0xFF0A7D3C)), ('Голомт банк', 'golomt', Color(0xFF1D4F9C)), ('ХХБ', 'tdb', Color(0xFF0B3C73)),
  ('Төрийн банк', 'state', Color(0xFFC62828)), ('Хас банк', 'xac', Color(0xFFD99400)), ('М банк', 'mbank', Color(0xFF15855A)),
];

/// QPay маягийн ТУРШИЛТЫН төлбөр: QR, банк сонгох, баримт.
class PayPage extends StatefulWidget {
  const PayPage({super.key});
  @override
  State<PayPage> createState() => _PayPageState();
}

class _PayPageState extends State<PayPage> {
  final invoice = 'INV-${DateTime.now().millisecondsSinceEpoch}';
  bool busy = false;

  Future<void> pay(String bank) async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(bank, style: ts(18, weight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text('СӨХ-ийн төлбөр: 128,500₮', style: ts(14)),
            const SizedBox(height: 16),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Баталгаажуулах (туршилт)')),
          ]),
        ),
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => busy = true);
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    final e = await app.pay(bank, invoice);
    if (!mounted) return;
    setState(() => busy = false);
    if (e != null) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e)));
  }

  List<Widget> receipt() => [
        const Icon(Icons.check_circle, color: AppColors.teal, size: 84),
        Center(child: Text('Төлбөр амжилттай', style: ts(18, weight: FontWeight.w800))),
        Center(child: Text('128,500₮', style: ts(32, weight: FontWeight.w800))),
        const Divider(height: 32),
        for (final e in {
          'Гүйлгээ': app.paidInfo!.txn,
          'Банк': app.paidInfo!.bank,
          'Огноо': app.paidInfo!.date,
          'Төлөгч': app.name,
          'Хаяг': '${app.building}-р байр, ${app.door} тоот',
        }.entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(children: [
              Text(e.key, style: ts(12, color: AppColors.muted)),
              const SizedBox(width: 12),
              Expanded(child: Text('${e.value}', textAlign: TextAlign.right, style: ts(12, weight: FontWeight.w700))),
            ]),
          ),
        const SizedBox(height: 20),
        FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Болсон')),
      ];

  List<Widget> invoiceView() => [
        Center(child: Text('${AppState.period}ын төлбөр', style: ts(13, color: AppColors.muted))),
        Center(child: Text('128,500₮', style: ts(32, weight: FontWeight.w800))),
        const SizedBox(height: 14),
        Center(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: cardBox(),
            child: QrImageView(data: 'DEMO|SOKH|$invoice|128500', size: 200),
          ),
        ),
        const SizedBox(height: 8),
        Center(child: Text('Туршилтын QR: мөнгө шилжихгүй', style: ts(11, color: AppColors.coral))),
        const SizedBox(height: 18),
        if (busy)
          const Center(child: CircularProgressIndicator())
        else
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            children: [
              for (final b in banks)
                InkWell(
                  onTap: () => pay(b.$1),
                  child: Ink(
                    decoration: cardBox(),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Image.asset('assets/banks/${b.$2}.png',
                          width: 40,
                          height: 40,
                          errorBuilder: (_, __, ___) =>
                              CircleAvatar(backgroundColor: b.$3, child: Text(b.$1[0], style: ts(15, color: Colors.white)))),
                      const SizedBox(height: 8),
                      Text(b.$1, style: ts(10, weight: FontWeight.w700)),
                    ]),
                  ),
                ),
            ],
          ),
      ];

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.paper,
        appBar: AppBar(title: const Text('Төлбөр төлөх')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: ListView(padding: const EdgeInsets.all(20), children: app.paid ? receipt() : invoiceView()),
          ),
        ),
      );
}