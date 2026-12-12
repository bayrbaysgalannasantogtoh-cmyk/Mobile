import 'dart:convert';

import 'package:flutter/material.dart';

import 'profile.dart';
import 'screens.dart' show info;
import 'state.dart';
import 'theme.dart';
import 'widgets.dart';

const _price = 128500;
const _statuses = ['Хүлээн авсан', 'Засаж байна', 'Дууссан'];
const _tags = {'ЧУХАЛ': 'Чухал', 'МЭДЭЭЛЭЛ': 'Мэдээлэл', 'САНУУЛГА': 'Сануулга'};
const _amber = Color(0xFFB87818);

Color _statusColor(String s) => switch (s) { 'Дууссан' => AppColors.teal, 'Засаж байна' => _amber, _ => AppColors.coral };
Color _tagColor(String t) => switch (t) { 'ЧУХАЛ' => AppColors.coral, 'САНУУЛГА' => _amber, _ => AppColors.teal };

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});
  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  int tab = 0, _rf = 0, _pf = 0;
  String _q = '';

  // ───── туслах ─────
  List<Map<String, dynamic>> get _homes => [for (final h in app.households) h.value as Map<String, dynamic>];

  /// (айл, хүсэлт) жагсаалт, шинэ нь дээрээ
  List<(Map<String, dynamic>, List<dynamic>)> get _reqs => [
        for (final v in _homes) for (final r in v['requests'] as List) (v, r as List<dynamic>),
      ]..sort((a, b) => (b.$2[4] as String).compareTo(a.$2[4] as String));

  void _snack(String t) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t), behavior: SnackBarBehavior.floating));

  Future<bool> _confirm(String text) async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(content: Text(text), actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Болих')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Тийм')),
        ]),
      ) ==
      true;

  Widget _page(List<Widget> c) => Center(
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 900), child: ListView(padding: const EdgeInsets.all(16), children: c)),
      );

  Widget _chip(String t, Color c) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: c.withOpacity(.12), borderRadius: BorderRadius.circular(20)),
        child: Text(t, style: ts(10, weight: FontWeight.w800, color: c)),
      );

  Widget _filters(List<String> labels, int sel, ValueChanged<int> on) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          for (var i = 0; i < labels.length; i++)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(label: Text(labels[i]), selected: sel == i, onSelected: (_) => on(i)),
            ),
        ]),
      );

  Widget _empty(String t) => Padding(padding: const EdgeInsets.all(32), child: Center(child: Text(t, style: ts(12, color: AppColors.muted))));

  // ───── Нүүр ─────
  Widget _stat(IconData icon, String label, String v, Color c, VoidCallback go) => Tap(
        onTap: go,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: cardBox(),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Icon(icon, color: c),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(v, style: ts(22, weight: FontWeight.w800)),
              Text(label, style: ts(10, color: AppColors.muted)),
            ]),
          ]),
        ),
      );

  Widget _reqCard(Map<String, dynamic> h, List<dynamic> r) => Tap(
        onTap: () => _detail(h, r),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: cardBox(),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(r[2], style: ts(13, weight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('${h['name']} · ${h['building']}-${h['door']} · ${r[1]} · ${r[4]}', style: ts(10, color: AppColors.muted)),
              ]),
            ),
            const SizedBox(width: 8),
            _chip(r[5], _statusColor(r[5])),
          ]),
        ),
      );

  Widget _home() {
    final hs = _homes, all = _reqs;
    final paidN = hs.where((v) => v['paid'] != null).length;
    final fresh = all.where((e) => e.$2[5] == _statuses[0]).length;
    final doing = all.where((e) => e.$2[5] == _statuses[1]).length;
    final open = all.where((e) => e.$2[5] != _statuses[2]).take(4).toList();
    final wide = MediaQuery.sizeOf(context).width >= 700;
    return _page([
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF08776D), Color(0xFF075A56)]),
          boxShadow: tealShadow,
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('ЦУГЛУУЛСАН ТӨЛБӨР', style: ts(9, weight: FontWeight.w700, color: Colors.white70, ls: .12)),
          const SizedBox(height: 4),
          Text('${money(paidN * _price)}₮', style: ts(30, weight: FontWeight.w800, color: Colors.white, ls: -.03)),
          Text('Нийт ${money(hs.length * _price)}₮-ийн', style: ts(11, color: Colors.white70)),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
                value: hs.isEmpty ? 0 : paidN / hs.length, minHeight: 8, backgroundColor: Colors.white24, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text('$paidN / ${hs.length} айл төлсөн', style: ts(11, weight: FontWeight.w700, color: Colors.white)),
        ]),
      ),
      const SizedBox(height: 16),
      GridView.count(
        crossAxisCount: wide ? 4 : 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.6,
        children: [
          _stat(Icons.apartment, 'Бүртгэлтэй айл', '${hs.length}', AppColors.teal, () => setState(() => tab = 3)),
          _stat(Icons.mark_email_unread_outlined, 'Шинэ хүсэлт', '$fresh', AppColors.coral, () => setState(() { tab = 1; _rf = 1; })),
          _stat(Icons.build_outlined, 'Засварт', '$doing', _amber, () => setState(() { tab = 1; _rf = 2; })),
          _stat(Icons.schedule, 'Төлөөгүй айл', '${hs.length - paidN}', AppColors.coral, () => setState(() { tab = 3; _pf = 1; })),
        ],
      ),
      const SizedBox(height: 22),
      SectionTitle('Шийдвэрлэх хүсэлтүүд', action: 'Бүгд', onAction: () => setState(() { tab = 1; _rf = 0; })),
      const SizedBox(height: 12),
      if (open.isEmpty) _empty('Идэвхтэй хүсэлт алга 🎉'),
      for (final e in open) _reqCard(e.$1, e.$2),
    ]);
  }

  // ───── Хүсэлт ─────
  void _detail(Map<String, dynamic> h, List<dynamic> r) => showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(r[2]),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${h['name']} · ${h['building']}-р байр, ${h['door']} тоот\n${r[1]} · ${r[4]}', style: ts(12, color: AppColors.muted)),
              const SizedBox(height: 10),
              Text(r[3]),
              if (r[6] != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.memory(base64Decode(r[6]))),
                ),
              const SizedBox(height: 16),
              Text('Төлөв өөрчлөх', style: ts(11, weight: FontWeight.w700)),
              const SizedBox(height: 6),
              Wrap(spacing: 8, children: [
                for (final s in _statuses)
                  ChoiceChip(
                    label: Text(s),
                    selected: r[5] == s,
                    onSelected: (_) {
                      app.update(() => r[5] = s);
                      Navigator.pop(c);
                      _snack('Төлөв: $s');
                    },
                  ),
              ]),
            ]),
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Хаах'))],
        ),
      );

  Widget _requests() {
    final list = _reqs.where((e) => _rf == 0 || e.$2[5] == _statuses[_rf - 1]).toList();
    return _page([
      _filters(['Бүгд', ..._statuses], _rf, (i) => setState(() => _rf = i)),
      const SizedBox(height: 14),
      if (list.isEmpty) _empty('Хүсэлт алга'),
      for (final e in list) _reqCard(e.$1, e.$2),
    ]);
  }

  // ───── Зарлал ─────
  Future<void> _addNotice(String tag) async {
    final r = await ask(context, 'Шинэ зарлал', {'Гарчиг': '', 'Агуулга': ''});
    if (r == null) return;
    if (r[0].isEmpty) return _snack('Гарчиг оруулна уу');
    app.publish([tag, r[0], r[1], today()]);
    _snack('Зарлал нийтлэгдлээ');
  }

  Future<void> _editNotice(List<dynamic> n) async {
    final r = await ask(context, 'Зарлал засах', {'Гарчиг': n[1], 'Агуулга': n[2]});
    if (r == null || r[0].isEmpty) return;
    app.update(() {
      n[1] = r[0];
      n[2] = r[1];
    });
  }

  Widget _notices() => _page([
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final t in _tags.entries)
            FilledButton.tonalIcon(onPressed: () => _addNotice(t.key), icon: const Icon(Icons.add), label: Text(t.value)),
        ]),
        const SizedBox(height: 14),
        if (app.notices.isEmpty) _empty('Зарлал алга'),
        Grid2([
          for (final n in List<List<dynamic>>.from(app.notices))
            Tap(
              onTap: () => _editNotice(n),
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 14, 6, 14),
                decoration: cardBox(),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        _chip(_tags[n[0]] ?? '${n[0]}', _tagColor(n[0])),
                        const SizedBox(width: 8),
                        Text(n[3], style: ts(10, color: AppColors.muted)),
                      ]),
                      const SizedBox(height: 8),
                      Text(n[1], style: ts(13, weight: FontWeight.w700)),
                      if ('${n[2]}'.isNotEmpty) ...[const SizedBox(height: 4), Text(n[2], style: ts(11, color: AppColors.muted, height: 1.4))],
                    ]),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      if (await _confirm('"${n[1]}" зарлалыг устгах уу?')) app.update(() => app.notices.remove(n));
                    },
                  ),
                ]),
              ),
            ),
        ]),
      ]);

  // ───── Айл & төлбөр ─────
  Widget _house(String phone, Map<String, dynamic> v) {
    final paid = v['paid'] != null;
    final c = paid ? AppColors.teal : AppColors.coral;
    return Container(
      decoration: cardBox(),
      child: ListTile(
        isThreeLine: true,
        leading: CircleAvatar(backgroundColor: c.withOpacity(.12), child: Icon(paid ? Icons.check : Icons.schedule, color: c)),
        title: Text(v['name'], style: ts(13, weight: FontWeight.w700)),
        subtitle: Text(
          '${v['building']}-р байр, ${v['door']} тоот · $phone\n'
          '${paid ? 'Төлсөн · ${v['paid']['date']} · ${v['paid']['bank']}' : 'Төлөөгүй · ${money(_price)}₮'}',
          style: ts(10, color: AppColors.muted),
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (s) async {
            switch (s) {
              case 'pay':
                app.update(() => v['paid'] = <String, dynamic>{'bank': 'Бэлнээр', 'date': today(), 'txn': 'ADM-${DateTime.now().millisecondsSinceEpoch}'});
              case 'unpay':
                app.update(() => v.remove('paid'));
              case 'reset':
                if (!await _confirm('${v['name']}-ийн нууц үгийг "${AppState.demoPass}" болгох уу?') || !mounted) return;
                app.resetPassword(phone);
                _snack('Нууц үг сэргээгдлээ');
              case 'del':
                if (await _confirm('${v['name']}-ийг бүх мэдээлэлтэй нь устгах уу?')) app.removeHousehold(phone);
            }
          },
          itemBuilder: (_) => [
            PopupMenuItem(value: paid ? 'unpay' : 'pay', child: Text(paid ? 'Төлбөр цуцлах' : 'Төлсөн болгох')),
            const PopupMenuItem(value: 'reset', child: Text('Нууц үг сэргээх')),
            const PopupMenuItem(value: 'del', child: Text('Айл устгах')),
          ],
        ),
      ),
    );
  }

  Widget _households() {
    final q = _q.toLowerCase();
    final hs = app.households.where((h) {
      final v = h.value as Map<String, dynamic>;
      final text = '${v['name']} ${h.key} ${v['building']}-${v['door']}'.toLowerCase();
      return (_pf == 0 || (_pf == 2) == (v['paid'] != null)) && (q.isEmpty || text.contains(q));
    }).toList();
    return _page([
      TextField(
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search),
          hintText: 'Нэр, утас, тоотоор хайх',
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onChanged: (v) => setState(() => _q = v),
      ),
      const SizedBox(height: 10),
      _filters(['Бүгд', 'Төлөөгүй', 'Төлсөн'], _pf, (i) => setState(() => _pf = i)),
      const SizedBox(height: 12),
      if (hs.isEmpty) _empty('Айл олдсонгүй'),
      Grid2([for (final h in hs) _house(h.key, h.value as Map<String, dynamic>)]),
    ]);
  }

  // ───── Каркас ─────
  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 700;
    final fresh = _reqs.where((e) => e.$2[5] == _statuses[0]).length;
    final dest = [
      ('Нүүр', Icons.dashboard_outlined, Icons.dashboard),
      ('Хүсэлт', Icons.build_outlined, Icons.build),
      ('Зарлал', Icons.campaign_outlined, Icons.campaign),
      ('Айл', Icons.apartment_outlined, Icons.apartment),
    ];
    Widget icon(int i, bool sel) {
      final ic = Icon(sel ? dest[i].$3 : dest[i].$2);
      return i == 1 ? Badge(isLabelVisible: fresh > 0, label: Text('$fresh'), child: ic) : ic;
    }

    final body = AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: KeyedSubtree(key: ValueKey(tab), child: [_home, _requests, _notices, _households][tab]()),
    );
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: const Border(bottom: BorderSide(color: AppColors.line)),
        title: Row(children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: AppColors.teal, borderRadius: BorderRadius.circular(11)),
            child: const Center(child: Ico(AppIcon.building, size: 19, color: Colors.white)),
          ),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('СӨХ АДМИН', style: ts(9, weight: FontWeight.w800, color: AppColors.teal, ls: .16)),
            Text(dest[tab].$1 == 'Нүүр' ? 'Нарны хороолол' : dest[tab].$1, style: ts(15, weight: FontWeight.w700)),
          ]),
        ]),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.account_circle_outlined),
            onSelected: (s) async {
              if (s == 'pw') {
                final r = await ask(context, 'Нууц үг солих', {'Хуучин нууц үг': '', 'Шинэ нууц үг': ''}, secret: true);
                if (r == null || !mounted) return;
                info(context, 'Нууц үг',
                    app.changePassword(r[0], r[1]) ? 'Амжилттай солигдлоо.' : 'Хуучин нууц үг буруу, эсвэл шинэ нь 4 тэмдэгтээс богино байна.');
              } else if (await _confirm('Системээс гарах уу?')) {
                app.logout();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'pw', child: Text('Нууц үг солих')),
              PopupMenuItem(value: 'out', child: Text('Системээс гарах')),
            ],
          ),
        ],
      ),
      body: Row(children: [
        if (wide)
          NavigationRail(
            backgroundColor: Colors.white,
            labelType: NavigationRailLabelType.all,
            selectedIndex: tab,
            onDestinationSelected: (i) => setState(() => tab = i),
            destinations: [for (var i = 0; i < dest.length; i++) NavigationRailDestination(icon: icon(i, false), selectedIcon: icon(i, true), label: Text(dest[i].$1))],
          ),
        Expanded(child: body),
      ]),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              backgroundColor: Colors.white,
              selectedIndex: tab,
              onDestinationSelected: (i) => setState(() => tab = i),
              destinations: [for (var i = 0; i < dest.length; i++) NavigationDestination(icon: icon(i, false), selectedIcon: icon(i, true), label: dest[i].$1)],
            ),
    );
  }
}
