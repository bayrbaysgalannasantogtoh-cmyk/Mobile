import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'state.dart';
import 'theme.dart';
import 'widgets.dart';

typedef OpenPage = void Function(String page);

// ───────────────────────── Нүүр ─────────────────────────
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.open});
  final OpenPage open;

  Widget _quick(String label, AppIcon icon, Color fg, Color bg, String page) {
    return Expanded(
      child: Tap(
        onTap: () => open(page),
        child: Column(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
              child: Center(child: Ico(icon, color: fg)),
            ),
            const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center, style: ts(9.5, weight: FontWeight.w700, height: 1.35)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // welcome
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Өглөөний мэнд,', style: ts(13, color: AppColors.muted)),
                const SizedBox(height: 2),
                Text(app.name.split(' ').first, style: ts(24, weight: FontWeight.w800, ls: -.03, height: 1.2)),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFDBE7E3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Ico(AppIcon.building, size: 17, color: AppColors.teal),
                  const SizedBox(width: 6),
                  Text('12-р байр · 42 тоот', style: ts(10, weight: FontWeight.w700, color: AppColors.teal)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // balance card
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF08776D), Color(0xFF075A56)],
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -67,
                  top: -70,
                  child: Container(
                    width: 160,
                    height: 160,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color.fromRGBO(255, 255, 255, .05), width: 28),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('НИЙТ ҮЛДЭГДЭЛ',
                                  style: ts(9, weight: FontWeight.w700, color: const Color.fromRGBO(255, 255, 255, .78), ls: .12)),
                              const SizedBox(height: 3),
                              Text('${money(app.paid ? 0 : 128500)}₮', style: ts(29, weight: FontWeight.w700, color: Colors.white, ls: -.04)),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
                            decoration: BoxDecoration(
                              color: const Color.fromRGBO(255, 255, 255, .13),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Ico(AppIcon.clock, size: 14, color: Colors.white),
                                const SizedBox(width: 5),
                                Text(app.paid ? 'Төлөгдсөн' : '5 хоног үлдлээ', style: ts(9, weight: FontWeight.w700, color: Colors.white)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Container(
                        height: 1,
                        margin: const EdgeInsets.only(top: 17, bottom: 14),
                        color: const Color.fromRGBO(255, 255, 255, .16),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('2026 оны 4-р сар', style: ts(10, color: const Color.fromRGBO(255, 255, 255, .75))),
                              const SizedBox(height: 2),
                              Text(app.paid ? 'Үлдэгдэлгүй' : 'Төлөгдөөгүй', style: ts(11, weight: FontWeight.w700, color: const Color(0xFFFFD4C9))),
                            ],
                          ),
                          Tap(
                            onTap: () => open('payments'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(app.paid ? 'Түүх' : 'Төлөх', style: ts(11, weight: FontWeight.w800, color: AppColors.teal)),
                                  const SizedBox(width: 5),
                                  const Ico(AppIcon.chevron, size: 16, color: AppColors.teal),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // quick actions
        const SizedBox(height: 28),
        const SectionTitle('Түргэн үйлдэл'),
        const SizedBox(height: 13),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _quick('Засварын\nхүсэлт', AppIcon.tool, const Color(0xFFD65E46), const Color(0xFFFFEDE8), 'new-request'),
            const SizedBox(width: 9),
            _quick('Санал\nхураалт', AppIcon.vote, const Color(0xFF4F6DBC), const Color(0xFFEDF1FF), 'poll'),
            const SizedBox(width: 9),
            _quick('Зардлын\nтайлан', AppIcon.chart, AppColors.teal, const Color(0xFFE4F4EF), 'report'),
            const SizedBox(width: 9),
            _quick('Бүх\nзарлал', AppIcon.megaphone, const Color(0xFFB87818), const Color(0xFFFFF3D9), 'notices'),
          ],
        ),
        const SizedBox(height: 26),

        // latest notice
        SectionTitle('Сүүлийн зарлал', action: 'Бүгдийг харах', onAction: () => open('notices')),
        const SizedBox(height: 12),
        Tap(
          onTap: () => open('notices'),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: cardBox(shadow: softShadow),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 57,
                  decoration: BoxDecoration(color: const Color(0xFFFFEDE8), borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('18', style: ts(21, weight: FontWeight.w700, color: AppColors.coral, height: 1)),
                      const SizedBox(height: 4),
                      Text('4 САР', style: ts(8, weight: FontWeight.w800, color: AppColors.coral, height: 1)),
                    ],
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ЧУХАЛ', style: ts(7, weight: FontWeight.w800, color: AppColors.coral, ls: .08)),
                      const SizedBox(height: 3),
                      Text('Халуун ус түр хязгаарлана', style: ts(12, weight: FontWeight.w800)),
                      const SizedBox(height: 3),
                      Text(
                        'Засвар үйлчилгээний улмаас 4-р сарын 20-ны 10:00–16:00 цагийн хооронд...',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ts(9, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 13),
                const Ico(AppIcon.chevron, size: 18),
              ],
            ),
          ),
        ),

        // my request
        const SizedBox(height: 25),
        SectionTitle('Миний хүсэлт', action: 'Дэлгэрэнгүй', onAction: () => open('requests')),
        const SizedBox(height: 12),
        Tap(
          onTap: () => open('requests'),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: cardBox(shadow: softShadow),
            child: Row(
              children: [
                Container(
                  width: 43,
                  height: 43,
                  decoration: BoxDecoration(color: const Color(0xFFEDF1FF), borderRadius: BorderRadius.circular(12)),
                  child: const Center(child: Ico(AppIcon.tool, color: Color(0xFF546FBA))),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(app.latest?.title ?? 'Идэвхтэй хүсэлт алга', style: ts(12, weight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            margin: const EdgeInsets.only(right: 4),
                            decoration: const BoxDecoration(color: Color(0xFFF1A43D), shape: BoxShape.circle),
                          ),
                          Text(app.latest == null ? 'Шинэ хүсэлт үүсгэж болно' : '${app.latest!.status} · ${app.latest!.date}', style: ts(9, color: AppColors.muted)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 13),
                const Ico(AppIcon.chevron, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ───────────────────────── Төлбөр ─────────────────────────
class PaymentsScreen extends StatelessWidget {
  const PaymentsScreen({super.key});

  static const history = [
    ['2026 оны 3-р сар', 128500, 'Төлсөн', '03/12'],
    ['2026 оны 2-р сар', 128500, 'Төлсөн', '02/08'],
    ['2026 оны 1-р сар', 122000, 'Төлсөн', '01/10'],
  ];

  Widget _breakdownRow(String label, String value, {bool last = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: BoxDecoration(border: last ? null : const Border(bottom: BorderSide(color: AppColors.line))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: ts(11, color: AppColors.muted)),
          Text(value, style: ts(11, weight: FontWeight.w700)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rows = [if (app.paid) ['2026 оны 4-р сар', 128500, 'Төлсөн', 'Өнөөдөр'], ...history];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PageIntro('Төлбөр', 'Таны төлбөрийн мэдээлэл, түүх'),
        Container(
          padding: const EdgeInsets.all(21),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF133D49), Color(0xFF0B6C67)],
            ),
            boxShadow: const [BoxShadow(color: Color.fromRGBO(11, 80, 76, .18), blurRadius: 25, offset: Offset(0, 12))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('2026 ОНЫ 4-Р САР',
                  style: ts(9, weight: FontWeight.w800, color: const Color.fromRGBO(255, 255, 255, .7), ls: .12)),
              const SizedBox(height: 6),
              Text('${money(128500)}₮', style: ts(32, color: Colors.white)),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.only(top: 12),
                decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color.fromRGBO(255, 255, 255, .16)))),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Төлөх эцсийн хугацаа', style: ts(10, color: const Color.fromRGBO(255, 255, 255, .7))),
                    Text('2026.04.25', style: ts(10, weight: FontWeight.w700, color: Colors.white)),
                  ],
                ),
              ),
              const SizedBox(height: 17),
              Tap(
                onTap: app.paid
                    ? null
                    : () => showDialog<void>(
                          context: context,
                          builder: (c) => AlertDialog(content: const Text('128,500₮ төлөх үү? (туршилтын төлбөр)'), actions: [
                            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Болих')),
                            TextButton(
                                onPressed: () {
                                  app.update(() => app.paid = true);
                                  Navigator.pop(c);
                                },
                                child: const Text('Төлөх')),
                          ]),
                        ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                  child: Center(child: Text(app.paid ? 'Төлөгдсөн ✓' : 'Төлбөр төлөх', style: ts(12, weight: FontWeight.w800, color: AppColors.tealDark))),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 25),
        const SectionTitle('Төлбөрийн задаргаа'),
        const SizedBox(height: 11),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: cardBox(),
          child: Column(
            children: [
              _breakdownRow('СӨХ-ийн үндсэн төлбөр', '82,500₮'),
              _breakdownRow('Цэвэрлэгээ, үйлчилгээ', '26,000₮'),
              _breakdownRow('Дундын цахилгаан', '20,000₮', last: true),
            ],
          ),
        ),
        const SizedBox(height: 25),
        SectionTitle('Төлбөрийн түүх', action: 'Нийт дүн', onAction: () => info(context, 'Нийт төлсөн', '${money(rows.fold(0, (a, r) => a + (r[1] as int)))}₮ (${rows.length} төлбөр)')),
        const SizedBox(height: 11),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: cardBox(),
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  decoration: BoxDecoration(
                    border: i == rows.length - 1 ? null : const Border(bottom: BorderSide(color: AppColors.line)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: const BoxDecoration(color: AppColors.mint, shape: BoxShape.circle),
                        child: const Center(child: Ico(AppIcon.check, size: 17, color: AppColors.teal)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(rows[i][0] as String, style: ts(11)),
                            const SizedBox(height: 3),
                            Text('${rows[i][3]} · ${rows[i][2]}', style: ts(8, color: AppColors.muted)),
                          ],
                        ),
                      ),
                      Text('${money(rows[i][1] as int)}₮', style: ts(10, weight: FontWeight.w700)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// ───────────────────────── Хүсэлт ─────────────────────────
class _Tabs extends StatelessWidget {
  const _Tabs(this.labels, {required this.selected, required this.onSelect, this.badge});
  final int selected;
  final ValueChanged<int> onSelect;
  final List<String> labels;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: const Color(0xFFEAF0EE), borderRadius: BorderRadius.circular(11)),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++) ...[
            if (i > 0) const SizedBox(width: 5),
            Expanded(
              child: Tap(onTap: () => onSelect(i), child: Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: i == selected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: i == selected
                      ? const [BoxShadow(color: Color.fromRGBO(34, 67, 62, .07), blurRadius: 6, offset: Offset(0, 2))]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(labels[i], style: ts(10, weight: FontWeight.w700, color: i == selected ? AppColors.teal : AppColors.muted)),
                    if (i == 0 && badge != null)
                      Container(
                        margin: const EdgeInsets.only(left: 4),
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(8)),
                        child: Text(badge!, style: ts(10, color: AppColors.teal)),
                      ),
                  ],
                ),
              )),
            ),
          ],
        ],
      ),
    );
  }
}

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key, required this.open});
  final OpenPage open;
  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  int tab = 0;

  void detail(Req r) => showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(r.title),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('${r.category} · ${r.status}\n\n${r.body}'),
              if (r.image != null) Image.memory(r.image!),
            ]),
          ),
          actions: [
            if (!r.done)
              TextButton(
                  onPressed: () {
                    app.update(() => r.status = 'Дууссан');
                    Navigator.pop(c);
                  },
                  child: const Text('Дууссан болгох')),
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Хаах')),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final list = app.requests.where((r) => r.done == (tab == 1)).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const PageIntro('Миний хүсэлтүүд', 'Асуудлын шийдвэрлэлтийг хянах'),
      FilledButton.icon(
          onPressed: () => widget.open('new-request'),
          style: FilledButton.styleFrom(backgroundColor: AppColors.teal, padding: const EdgeInsets.all(14)),
          icon: const Icon(Icons.add),
          label: const Text('Шинэ хүсэлт үүсгэх')),
      const SizedBox(height: 20),
      _Tabs(const ['Идэвхтэй', 'Дууссан'],
          selected: tab, onSelect: (i) => setState(() => tab = i), badge: '${app.requests.where((r) => !r.done).length}'),
      const SizedBox(height: 14),
      if (list.isEmpty) Center(child: Text('Хүсэлт алга', style: ts(12, color: AppColors.muted))),
      for (final r in list)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Tap(
            onTap: () => detail(r),
            child: Container(
              padding: const EdgeInsets.all(15),
              decoration: cardBox(),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${r.category} · ${r.status}', style: ts(10, weight: FontWeight.w800, color: AppColors.teal)),
                const SizedBox(height: 8),
                Text(r.title, style: ts(13)),
                const SizedBox(height: 5),
                Text('#REQ-0${r.id} · ${r.date}', style: ts(9, color: AppColors.muted)),
              ]),
            ),
          ),
        ),
    ]);
  }
}

// ───────────────────────── Шинэ хүсэлт ─────────────────────────
class NewRequestScreen extends StatefulWidget {
  const NewRequestScreen({super.key, required this.done});
  final VoidCallback done;

  @override
  State<NewRequestScreen> createState() => _NewRequestScreenState();
}

class _NewRequestScreenState extends State<NewRequestScreen> {
  String category = 'Цахилгаан', title = '', body = '';
  Uint8List? image;

  Future<void> pick() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1200);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    if (bytes.length > 10 * 1024 * 1024) return info(context, 'Зураг том байна', '10MB хүртэл зураг сонгоно уу.');
    setState(() => image = bytes);
  }

  void submit() {
    if (title.trim().isEmpty || body.trim().isEmpty) {
      info(context, 'Дутуу байна', 'Гарчиг, тайлбараа бөглөнө үү.');
      return;
    }
    app.update(() => app.requests.insert(0, Req(app.nextId++, category, title.trim(), body.trim(), 'Өнөөдөр', image: image)));
    widget.done();
  }

  static const categories = ['Цахилгаан', 'Сантехник', 'Цэвэрлэгээ', 'Бусад'];

  Widget _label(String text, {String? optional, double top = 17}) {
    return Padding(
      padding: EdgeInsets.only(top: top, bottom: 7),
      child: RichText(
        text: TextSpan(
          style: ts(11, weight: FontWeight.w800),
          children: [
            TextSpan(text: text),
            if (optional != null) TextSpan(text: ' $optional', style: ts(11, weight: FontWeight.w500, color: AppColors.muted)),
          ],
        ),
      ),
    );
  }

  InputDecoration _decoration(String hint) {
    OutlineInputBorder border(Color c) =>
        OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: c));
    return InputDecoration(
      hintText: hint,
      hintStyle: ts(11, color: const Color(0xFF757575)),
      isDense: true,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.all(13),
      enabledBorder: border(const Color(0xFFDBE5E2)),
      focusedBorder: border(AppColors.teal),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PageIntro('Засварын хүсэлт', 'Асуудлаа тодорхой тайлбарлана уу'),
        _label('Ангилал', top: 0),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 190 / 37,
          children: [
            for (final item in categories)
              Tap(
                onTap: () => setState(() => category = item),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: category == item ? AppColors.mint : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: category == item ? AppColors.teal : AppColors.line),
                  ),
                  child: Text(item,
                      style: ts(9, weight: FontWeight.w700, color: category == item ? AppColors.teal : AppColors.muted)),
                ),
              ),
          ],
        ),
        _label('Гарчиг'),
        TextField(onChanged: (v) => title = v, style: ts(11), decoration: _decoration('Жишээ: Орцны гэрэл асахгүй байна')),
        _label('Дэлгэрэнгүй тайлбар'),
        TextField(
          onChanged: (v) => body = v,
          style: ts(11),
          minLines: 5,
          maxLines: 5,
          decoration: _decoration('Асуудал хаана, хэзээнээс үүссэнийг бичнэ үү...'),
        ),
        _label('Зураг хавсаргах', optional: '(заавал биш)'),
        Tap(onTap: pick, child: CustomPaint(
          foregroundPainter: DashedRRectPainter(color: const Color(0xFFB9CCC7), radius: 13),
          child: Container(
            width: double.infinity,
            height: 100,
            decoration: BoxDecoration(color: const Color(0xFFF3F8F6), borderRadius: BorderRadius.circular(13)),
            child: image != null ? Image.memory(image!, fit: BoxFit.contain) : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Ico(AppIcon.plus, color: AppColors.teal),
                const SizedBox(height: 3),
                Text('Зураг нэмэх', style: ts(10, weight: FontWeight.w700, color: AppColors.teal)),
                const SizedBox(height: 3),
                Text('PNG, JPG · 10MB хүртэл', style: ts(8, color: AppColors.muted)),
              ],
            ),
          ),
        )),
        const SizedBox(height: 17),
        Tap(
          onTap: submit,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(color: AppColors.teal, borderRadius: BorderRadius.circular(12), boxShadow: tealShadow),
            child: Center(child: Text('Хүсэлт илгээх', style: ts(12, weight: FontWeight.w800, color: Colors.white))),
          ),
        ),
      ],
    );
  }
}

// ───────────────────────── Мэдээ ─────────────────────────
class NoticesScreen extends StatefulWidget {
  const NoticesScreen({super.key});
  @override
  State<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends State<NoticesScreen> {
  int tab = 0;

  Widget _article(String tag, String title, String body, String date, {bool featured = false}) {
    final content = Padding(
      padding: EdgeInsets.fromLTRB(featured ? 21 : 17, 17, 17, 17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tag, style: ts(7, weight: FontWeight.w800, color: featured ? AppColors.coral : AppColors.teal, ls: .1)),
          const SizedBox(height: 7),
          Text(title, style: ts(14)),
          const SizedBox(height: 7),
          Text(body, style: ts(10, color: AppColors.muted, height: 1.55)),
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 13),
            padding: const EdgeInsets.only(top: 10),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.line))),
            child: Text(date, style: ts(8, color: const Color(0xFF97A3A4))),
          ),
        ],
      ),
    );

    return Container(
      width: double.infinity,
      decoration: cardBox(),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: featured
            ? Stack(
                children: [
                  content,
                  const Positioned(left: 0, top: 0, bottom: 0, child: SizedBox(width: 4, child: ColoredBox(color: AppColors.coral))),
                ],
              )
            : content,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PageIntro('Зарлал', 'СӨХ-өөс хүргэж буй мэдээлэл'),
        _Tabs(const ['Бүгд', 'Чухал', 'Ердийн'], selected: tab, onSelect: (i) => setState(() => tab = i)),
        const SizedBox(height: 14),
        if (tab != 2) _article('ЧУХАЛ', 'Халуун ус түр хязгаарлана',
            'Засвар үйлчилгээний улмаас 4-р сарын 20-ны 10:00–16:00 цагийн хооронд халуун ус хязгаарлана.', '4-р сарын 18 · 10:24',
            featured: true),
        const SizedBox(height: 12),
        if (tab != 1) _article('МЭДЭЭЛЭЛ', 'Их цэвэрлэгээний өдөрлөг',
            'Энэ Бямба гарагт байрны гадна талбайн бүх нийтийн цэвэрлэгээтэй.', '4-р сарын 16 · 15:08'),
        const SizedBox(height: 12),
        if (tab != 1) _article('САНУУЛГА', 'Автомашины зогсоолын шугам',
            'Шугам шинэчлэх тул тэмдэглэгээтэй хэсэгт машинаа байршуулахгүй байна уу.', '4-р сарын 14 · 09:10'),
      ],
    );
  }
}

// ───────────────────────── Санал хураалт ─────────────────────────
class PollScreen extends StatefulWidget {
  const PollScreen({super.key});

  @override
  State<PollScreen> createState() => _PollScreenState();
}

class _PollScreenState extends State<PollScreen> {
  int? choice;
  bool get voted => app.vote != null;

  static const choices = ['Хүүхдийн тоглоомын талбай', 'Ногоон байгууламж', 'Камерын систем'];
  List<List<Object>> get results {
    final c = [88, 59, 37];
    if (voted) c[app.vote!]++;
    final total = c.fold(0, (a, b) => a + b);
    return [for (var i = 0; i < 3; i++) [choices[i], (c[i] * 100 / total).round()]];
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
          decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(10)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 6, height: 6, decoration: const BoxDecoration(color: Color(0xFF26A596), shape: BoxShape.circle)),
              const SizedBox(width: 5),
              Text('ИДЭВХТЭЙ', style: ts(8, weight: FontWeight.w800, color: AppColors.teal)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text('2026 оны тохижилтын төсвийг юунд зарцуулах вэ?', style: ts(23, ls: -.03, height: 1.3)),
        const SizedBox(height: 9),
        Text('Нэг айл нэг санал өгөх боломжтой. Санал хураалт дууссаны дараа эцсийн үр дүн нийтлэгдэнэ.',
            style: ts(10, color: AppColors.muted, height: 1.6)),
        Container(
          margin: const EdgeInsets.symmetric(vertical: 21),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: const BoxDecoration(
            border: Border.symmetric(horizontal: BorderSide(color: AppColors.line)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [
                const Ico(AppIcon.clock, size: 17, color: AppColors.muted),
                const SizedBox(width: 5),
                Text('2 хоног үлдсэн', style: ts(9, color: AppColors.muted)),
              ]),
              Text('${voted ? 185 : 184} айл оролцсон', style: ts(9, color: AppColors.muted)),
            ],
          ),
        ),
        if (!voted)
          Column(
            children: [
              for (var i = 0; i < choices.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                Tap(
                  onTap: () => setState(() => choice = i),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: choice == i ? const Color(0xFFF0F8F6) : Colors.white,
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(color: choice == i ? AppColors.teal : AppColors.line),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 18,
                          height: 18,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: choice == i ? AppColors.teal : const Color(0xFFAFBFBC), width: 1.5),
                          ),
                          child: choice == i
                              ? Container(width: 10, height: 10, decoration: const BoxDecoration(color: AppColors.teal, shape: BoxShape.circle))
                              : null,
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text(choices[i], style: ts(11, weight: FontWeight.w700))),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          )
        else
          Column(
            children: [
              for (final r in results) ...[
                Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(r[0] as String, style: ts(10)),
                        Text('${r[1]}%', style: ts(10, weight: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        height: 8,
                        color: const Color(0xFFE4EBE9),
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: (r[1] as int) / 100,
                          child: Container(
                            decoration: BoxDecoration(color: AppColors.teal, borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 17),
              ],
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(11)),
                child: Row(
                  children: [
                    const Ico(AppIcon.check, color: AppColors.teal),
                    const SizedBox(width: 7),
                    Text('Таны санал амжилттай бүртгэгдлээ', style: ts(10, weight: FontWeight.w700, color: AppColors.teal)),
                  ],
                ),
              ),
            ],
          ),
        if (!voted) ...[
          const SizedBox(height: 17),
          Tap(
            onTap: choice == null ? null : () => app.update(() => app.vote = choice),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: choice == null ? const Color(0xFFB7C8C5) : AppColors.teal,
                borderRadius: BorderRadius.circular(12),
                boxShadow: choice == null ? null : tealShadow,
              ),
              child: Center(child: Text('Санал өгөх', style: ts(12, weight: FontWeight.w800, color: Colors.white))),
            ),
          ),
        ],
      ],
    );
  }
}

// ───────────────────────── Зардлын тайлан ─────────────────────────
class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  static const c1 = Color(0xFF08776D);
  static const c2 = Color(0xFF5F79B6);
  static const c3 = Color(0xFFEDB457);
  static const c4 = Color(0xFFDE765E);

  Widget _summary(String label, String value, String note) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: cardBox(radius: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: ts(7, weight: FontWeight.w800, color: AppColors.muted, ls: .08)),
            const SizedBox(height: 6),
            Text(value, style: ts(16, weight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(note, style: ts(7, color: AppColors.teal)),
          ],
        ),
      ),
    );
  }

  Widget _legend(Color c, String label, String pct) {
    return Expanded(
      child: Row(
        children: [
          Container(width: 7, height: 7, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 6),
          Expanded(child: Text(label, style: ts(7, color: AppColors.muted))),
          const SizedBox(width: 5),
          Text(pct, style: ts(7, weight: FontWeight.w700)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PageIntro('Зардлын тайлан', '2026 оны 4-р сарын гүйцэтгэл'),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _summary('НИЙТ ОРЛОГО', '28.4 сая₮', '+8.2% өнгөрсөн сараас'),
            const SizedBox(width: 10),
            _summary('НИЙТ ЗАРЛАГА', '21.7 сая₮', 'Төсвийн 76%'),
          ],
        ),
        const SizedBox(height: 13),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: cardBox(),
          child: Column(
            children: [
              SectionTitle('Зардлын бүтэц', action: 'Дүнгээр', onAction: () => info(context, '4-р сарын зарлага', 'Цалин: 8.2 сая₮\nЗасвар: 5.9 сая₮\nЦэвэрлэгээ: 4.6 сая₮\nБусад: 3.0 сая₮')),
              const SizedBox(height: 21),
              Container(
                width: 150,
                height: 150,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: SweepGradient(
                    transform: GradientRotation(-math.pi / 2),
                    colors: [c1, c1, c2, c2, c3, c3, c4, c4],
                    stops: [0, .38, .38, .65, .65, .86, .86, 1],
                  ),
                ),
                child: Container(
                  width: 91,
                  height: 91,
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('21.7', style: ts(19, weight: FontWeight.w700)),
                      Text('сая₮', style: ts(8, color: AppColors.muted)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 21),
              Row(children: [_legend(c1, 'Ажилтны цалин', '38%'), const SizedBox(width: 10), _legend(c2, 'Засвар үйлчилгээ', '27%')]),
              const SizedBox(height: 10),
              Row(children: [_legend(c3, 'Цэвэрлэгээ', '21%'), const SizedBox(width: 10), _legend(c4, 'Бусад', '14%')]),
            ],
          ),
        ),
        const SizedBox(height: 13),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(13)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Ico(AppIcon.check, color: AppColors.teal),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ил тод санхүү', style: ts(10, weight: FontWeight.w700, color: AppColors.teal)),
                    const SizedBox(height: 3),
                    Text('Бүх гүйлгээний баримтыг СӨХ-ийн албанаас шалгах боломжтой.',
                        style: ts(8, color: const Color(0xFF567C77), height: 1.5)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ───────────────────────── Профайл ─────────────────────────
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const items = [
    ['Хувийн мэдээлэл', AppIcon.user],
    ['Мэдэгдлийн тохиргоо', AppIcon.bell],
    ['Гэр бүлийн гишүүд', AppIcon.building],
    ['Тусламж ба холбоо барих', AppIcon.megaphone],
  ];

  Future<void> logout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(content: const Text('Системээс гарах уу?'), actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Болих')),
        TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Гарах')),
      ]),
    );
    if (ok == true) app.update(() => app.loggedIn = false);
  }

  void openItem(BuildContext context, int i) {
    if (i == 3) {
      info(context, 'Тусламж', 'СӨХ-ийн алба: 7000-0000 (жишээ дугаар)\nДаваа–Баасан 09:00–18:00');
      return;
    }
    var input = i == 0 ? app.name : '';
    showDialog<void>(
      context: context,
      builder: (c) => StatefulBuilder(builder: (c, refresh) {
        return AlertDialog(
          title: Text(items[i][0] as String, style: ts(16, weight: FontWeight.w700)),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (i == 1)
                for (final k in app.settings.keys)
                  SwitchListTile(title: Text(k), value: app.settings[k]!, onChanged: (v) => refresh(() => app.settings[k] = v)),
              if (i == 2)
                for (final m in app.family)
                  ListTile(title: Text(m), trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => refresh(() => app.family.remove(m)))),
              if (i != 1) TextFormField(initialValue: input, onChanged: (v) => input = v, decoration: const InputDecoration(labelText: 'Нэр')),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Хаах')),
            if (i != 1)
              TextButton(
                onPressed: () {
                  if (input.trim().isEmpty) return;
                  app.update(() {
                    if (i == 0) {
                      app.name = input.trim();
                    } else {
                      app.family.add(input.trim());
                    }
                  });
                  Navigator.pop(c);
                },
                child: Text(i == 0 ? 'Хадгалах' : 'Нэмэх'),
              ),
          ],
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 8),
        Container(
          width: 74,
          height: 74,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.teal,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFDCEFEA), width: 5),
          ),
          child: Text(app.name.split(RegExp(r'[\s-]+')).where((e) => e.isNotEmpty).take(2).map((e) => e[0]).join(), style: ts(21, weight: FontWeight.w800, color: Colors.white)),
        ),
        const SizedBox(height: 11),
        Text(app.name, style: ts(18)),
        const SizedBox(height: 4),
        Text('Оршин суугч · 2024 оноос', style: ts(9, color: AppColors.muted)),
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 22, bottom: 13),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(14)),
          child: Row(
            children: [
              const Ico(AppIcon.building, color: AppColors.teal),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('БҮРТГЭЛТЭЙ ХАЯГ', style: ts(7, weight: FontWeight.w800, color: AppColors.teal, ls: .08)),
                  const SizedBox(height: 3),
                  Text('12-р байр, 2-р орц, 42 тоот', style: ts(10, weight: FontWeight.w700)),
                ],
              ),
            ],
          ),
        ),
        Container(
          width: double.infinity,
          decoration: cardBox(),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Column(
              children: [
                for (var i = 0; i < items.length; i++)
                  Tap(onTap: () => openItem(context, i), child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: i == items.length - 1 ? null : const Border(bottom: BorderSide(color: AppColors.line)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 33,
                          height: 33,
                          decoration: BoxDecoration(color: const Color(0xFFEEF6F4), borderRadius: BorderRadius.circular(10)),
                          child: Center(child: Ico(items[i][1] as AppIcon, size: 19, color: AppColors.teal)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text(items[i][0] as String, style: ts(10, weight: FontWeight.w700))),
                        const Ico(AppIcon.chevron, size: 18, color: Color(0xFFA4B0B1)),
                      ],
                    ),
                  )),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        TextButton(onPressed: () => logout(context), child: Text('Системээс гарах', style: ts(12, weight: FontWeight.w700, color: const Color(0xFFCF5C4B)))),
      ],
    );
  }
}

void info(BuildContext context, String title, String text) => showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(title: Text(title), content: Text(text), actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: const Text('OK')),
      ]),
    );
