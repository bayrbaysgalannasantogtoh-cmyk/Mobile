import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'state.dart';
import 'theme.dart';

const _categories = {
  'Зарлага': ['Ажилтны цалин', 'Засвар үйлчилгээ', 'Цэвэрлэгээ', 'Бусад'],
  'Орлого': ['СӨХ-ийн хураамж', 'Түрээс', 'Бусад'],
};
const _colors = [AppColors.teal, Color(0xFF5F79B6), Color(0xFFEDB457), Color(0xFFDE765E)];

/// Сарын орлого, зарлагын тайлан. admin=true бол нэмэх, устгах боломжтой.
class FinanceView extends StatefulWidget {
  const FinanceView({super.key, this.admin = false});
  final bool admin;
  @override
  State<FinanceView> createState() => _FinanceViewState();
}

class _FinanceViewState extends State<FinanceView> {
  DateTime month = DateTime(DateTime.now().year, DateTime.now().month);
  List<Map<String, dynamic>>? rows;
  String? error;

  @override
  void initState() {
    super.initState();
    load();
  }

  String _day(DateTime d) => d.toIso8601String().substring(0, 10);

  Future<void> load() async {
    final asked = month;
    try {
      final res = await db
          .from('transactions')
          .select()
          .gte('date', _day(asked))
          .lt('date', _day(DateTime(asked.year, asked.month + 1)))
          .order('date', ascending: false);
      if (mounted && asked == month) setState(() { rows = List<Map<String, dynamic>>.from(res); error = null; });
    } catch (e) {
      if (mounted && asked == month) setState(() => error = 'Уншиж чадсангүй: $e');
    }
  }

  void go(int step) {
    setState(() { month = DateTime(month.year, month.month + step); rows = null; error = null; });
    load();
  }

  Future<void> change(Future<void> Function() f) async {
    try {
      await f();
      await load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Алдаа: $e')));
    }
  }

  Future<void> add() async {
    final row = await showDialog<Map<String, dynamic>>(context: context, builder: (_) => const _NewTxn());
    if (row != null && mounted) await change(() => db.from('transactions').insert(row));
  }

  Future<void> remove(int id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(content: const Text('Энэ гүйлгээг устгах уу?'), actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Болих')),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Устгах')),
      ]),
    );
    if (ok == true && mounted) await change(() => db.from('transactions').delete().eq('id', id));
  }

  Widget _box(Widget child) => Container(
      width: double.infinity, margin: const EdgeInsets.only(top: 12), padding: const EdgeInsets.all(16), decoration: cardBox(), child: child);

  Widget _line(String label, String value, {Color? color}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Expanded(child: Text(label, style: ts(11, color: color ?? AppColors.ink))),
          Text(value, style: ts(12, weight: FontWeight.w700, color: color ?? AppColors.ink)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final list = rows ?? [];
    var income = 0, expense = 0;
    final byCategory = <String, int>{};
    for (final r in list) {
      final amount = (r['amount'] as num).toInt();
      if (r['kind'] == 'Орлого') {
        income += amount;
      } else {
        expense += amount;
        byCategory.update(r['category'] as String, (v) => v + amount, ifAbsent: () => amount);
      }
    }
    final parts = byCategory.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        IconButton(tooltip: 'Өмнөх сар', onPressed: () => go(-1), icon: const Icon(Icons.chevron_left)),
        Text('${month.year} оны ${month.month}-р сар', style: ts(14, weight: FontWeight.w700)),
        IconButton(tooltip: 'Дараах сар', onPressed: () => go(1), icon: const Icon(Icons.chevron_right)),
      ]),
      if (widget.admin) FilledButton.icon(onPressed: add, icon: const Icon(Icons.add), label: const Text('Гүйлгээ нэмэх')),
      if (error != null) ...[
        Text(error!, style: ts(11, color: Colors.red)),
        TextButton(onPressed: load, child: const Text('Дахин оролдох')),
      ] else if (rows == null)
        const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
      else ...[
        _box(Column(children: [
          _line('Нийт орлого', '${money(income)}₮', color: AppColors.teal),
          _line('Нийт зарлага', '${money(expense)}₮', color: AppColors.coral),
          _line('Зөрүү', '${income < expense ? '-' : ''}${money((income - expense).abs())}₮'),
        ])),
        if (parts.isEmpty)
          _box(Text('Энэ сард зарлага бүртгэгдээгүй байна', style: ts(11, color: AppColors.muted)))
        else
          _box(Column(children: [
            Text('Зардлын бүтэц', style: ts(12, weight: FontWeight.w700)),
            const SizedBox(height: 16),
            CustomPaint(size: const Size(140, 140), painter: _Donut([for (final p in parts) p.value / expense])),
            const SizedBox(height: 16),
            for (var i = 0; i < parts.length; i++)
              _line('${parts[i].key} (${(parts[i].value * 100 / expense).round()}%)', '${money(parts[i].value)}₮',
                  color: _colors[i % _colors.length]),
          ])),
        if (list.isNotEmpty)
          _box(Column(children: [
            for (final r in list)
              Row(children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${r['category']}', style: ts(11, weight: FontWeight.w700)),
                      Text('${r['date']}  ${r['note']}', style: ts(10, color: AppColors.muted)),
                    ]),
                  ),
                ),
                Text('${r['kind'] == 'Орлого' ? '+' : '-'}${money((r['amount'] as num).toInt())}₮', style: ts(11)),
                if (widget.admin) IconButton(tooltip: 'Устгах', onPressed: () => remove(r['id'] as int), icon: const Icon(Icons.delete_outline)),
              ]),
          ])),
      ],
    ]);
  }
}

class _Donut extends CustomPainter {
  _Donut(this.shares);
  final List<double> shares;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(14);
    var start = -math.pi / 2;
    for (var i = 0; i < shares.length; i++) {
      final sweep = shares[i] * 2 * math.pi;
      canvas.drawArc(rect, start, sweep, false, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 28
        ..color = _colors[i % _colors.length]);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_Donut old) => true;
}

class _NewTxn extends StatefulWidget {
  const _NewTxn();
  @override
  State<_NewTxn> createState() => _NewTxnState();
}

class _NewTxnState extends State<_NewTxn> {
  final amount = TextEditingController(), note = TextEditingController();
  String kind = 'Зарлага', category = 'Ажилтны цалин';
  DateTime date = DateTime.now();
  String? error;

  @override
  void dispose() {
    amount.dispose();
    note.dispose();
    super.dispose();
  }

  void submit() {
    final value = int.tryParse(amount.text.replaceAll(RegExp(r'[\s,]'), ''));
    if (value == null || value <= 0) {
      setState(() => error = 'Дүнг бүхэл тоогоор оруулна уу');
      return;
    }
    Navigator.pop(context, <String, dynamic>{
      'kind': kind,
      'category': category,
      'amount': value,
      'date': date.toIso8601String().substring(0, 10),
      'note': note.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Гүйлгээ нэмэх'),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Wrap(spacing: 8, children: [
            for (final k in _categories.keys)
              ChoiceChip(label: Text(k), selected: kind == k, onSelected: (_) => setState(() { kind = k; category = _categories[k]!.first; })),
          ]),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 4, children: [
            for (final c in _categories[kind]!)
              ChoiceChip(label: Text(c), selected: category == c, onSelected: (_) => setState(() => category = c)),
          ]),
          TextField(controller: amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Дүн (₮)')),
          TextField(controller: note, decoration: const InputDecoration(labelText: 'Тайлбар')),
          TextButton.icon(
            icon: const Icon(Icons.event),
            label: Text(fmtDate(date)),
            onPressed: () async {
              final d = await showDatePicker(context: context, initialDate: date, firstDate: DateTime(2025), lastDate: DateTime.now());
              if (d != null && mounted) setState(() => date = d);
            },
          ),
          if (error != null) Text(error!, style: ts(11, color: Colors.red)),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Болих')),
        FilledButton(onPressed: submit, child: const Text('Хадгалах')),
      ],
    );
  }
}