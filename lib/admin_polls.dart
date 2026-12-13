import 'package:flutter/material.dart';

import 'state.dart';
import 'theme.dart';

/// Админы "Санал" таб: үүсгэх, үр дүн харах, дуусгах, устгах.
class AdminPolls extends StatefulWidget {
  const AdminPolls({super.key});
  @override
  State<AdminPolls> createState() => _AdminPollsState();
}

class _AdminPollsState extends State<AdminPolls> {
  List<AdminPoll>? polls;
  String? error;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final list = await app.fetchPolls();
      if (mounted) setState(() { polls = list; error = null; });
    } catch (e) {
      if (mounted) setState(() => error = '$e');
    }
  }

  Future<void> run(Future<String?> action, String done) async {
    final e = await action;
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e ?? done)));
    await load();
  }

  Future<void> create() async {
    final d = await showDialog<(String, DateTime, List<String>)>(context: context, builder: (_) => const _NewPoll());
    if (d != null && mounted) await run(app.createPoll(d.$1, d.$2, d.$3), 'Санал хураалт нийтлэгдлээ');
  }

  Future<void> remove(AdminPoll p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(content: Text('"${p.title}" асуултыг саналуудтай нь устгах уу?'), actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Болих')),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Устгах')),
      ]),
    );
    if (ok == true && mounted) await run(app.deletePoll(p.id), 'Устгагдлаа');
  }

  Widget card(AdminPoll p) {
    final total = p.options.fold<int>(0, (a, o) => a + o.votes);
    final ends = p.ends;
    final open = p.active && (ends == null || ends.isAfter(DateTime.now()));
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(16),
      decoration: cardBox(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(p.title, style: ts(13, weight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(
          '${open ? 'Идэвхтэй' : 'Дууссан'} · $total санал${ends == null ? '' : ' · ${fmtDate(ends)} хүртэл'}',
          style: ts(10, color: open ? AppColors.teal : AppColors.muted),
        ),
        for (final o in p.options) ...[
          const SizedBox(height: 10),
          Text('${o.label}: ${o.votes} (${total == 0 ? 0 : (o.votes * 100 / total).round()}%)', style: ts(11)),
          const SizedBox(height: 4),
          LinearProgressIndicator(value: total == 0 ? 0 : o.votes / total, color: AppColors.teal, backgroundColor: AppColors.line),
        ],
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: [
          if (open) TextButton(onPressed: () => run(app.closePoll(p.id), 'Санал хураалт дууслаа'), child: const Text('Дуусгах')),
          TextButton(onPressed: () => remove(p), child: const Text('Устгах')),
        ]),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: ListView(padding: const EdgeInsets.all(16), children: [
          FilledButton.icon(onPressed: create, icon: const Icon(Icons.add), label: const Text('Санал хураалт үүсгэх')),
          if (error != null) ...[
            Text(error!, style: ts(11, color: Colors.red)),
            TextButton(onPressed: load, child: const Text('Дахин оролдох')),
          ] else if (polls == null)
            const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
          else if (polls!.isEmpty)
            const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('Санал хураалт алга'))),
          for (final p in polls ?? <AdminPoll>[]) card(p),
        ]),
      ),
    );
  }
}

class _NewPoll extends StatefulWidget {
  const _NewPoll();
  @override
  State<_NewPoll> createState() => _NewPollState();
}

class _NewPollState extends State<_NewPoll> {
  final title = TextEditingController();
  final options = [TextEditingController(), TextEditingController()];
  DateTime day = DateTime.now().add(const Duration(days: 7));
  String? error;

  @override
  void dispose() {
    title.dispose();
    for (final c in options) {
      c.dispose();
    }
    super.dispose();
  }

  void submit() {
    final t = title.text.trim();
    final list = [for (final c in options) if (c.text.trim().isNotEmpty) c.text.trim()];
    if (t.isEmpty || list.length < 2) {
      setState(() => error = 'Асуулт болон дор хаяж 2 сонголт оруулна уу');
      return;
    }
    Navigator.pop(context, (t, DateTime(day.year, day.month, day.day, 23, 59), list));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Шинэ санал хураалт'),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            TextField(controller: title, decoration: const InputDecoration(labelText: 'Асуулт')),
            for (var i = 0; i < options.length; i++)
              TextField(controller: options[i], decoration: InputDecoration(labelText: 'Сонголт ${i + 1}')),
            if (options.length < 6)
              TextButton(onPressed: () => setState(() => options.add(TextEditingController())), child: const Text('Сонголт нэмэх')),
            OutlinedButton.icon(
              icon: const Icon(Icons.event),
              label: Text('Дуусах өдөр: ${fmtDate(day)}'),
              onPressed: () async {
                final now = DateTime.now();
                final d = await showDatePicker(context: context, initialDate: day, firstDate: now, lastDate: now.add(const Duration(days: 365)));
                if (d != null && mounted) setState(() => day = d);
              },
            ),
            const Text('Шинэ асуулт нийтлэхэд өмнөх нь дуусна.'),
            if (error != null) Text(error!, style: ts(11, color: Colors.red)),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Болих')),
        FilledButton(onPressed: submit, child: const Text('Нийтлэх')),
      ],
    );
  }
}