import 'package:flutter/material.dart';

import 'profile.dart';
import 'state.dart';
import 'theme.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});
  static const statuses = ['Хүлээн авсан', 'Засаж байна', 'Дууссан'];

  Widget page(List<Widget> children) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
              padding: const EdgeInsets.all(16),
              children: children.isEmpty ? [const Center(child: Text('Мэдээлэл алга'))] : children),
        ),
      );

  Future<void> addNotice(BuildContext context, String tag) async {
    final r = await ask(context, 'Шинэ зарлал', {'Гарчиг': '', 'Агуулга': ''});
    if (r != null && r[0].isNotEmpty) app.publish([tag, r[0], r[1], today()]);
  }

  @override
  Widget build(BuildContext context) => DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('СӨХ админ'),
            actions: [IconButton(onPressed: app.logout, icon: const Icon(Icons.logout))],
            bottom: const TabBar(tabs: [Tab(text: 'Хүсэлт'), Tab(text: 'Зарлал'), Tab(text: 'Төлбөр')]),
          ),
          body: TabBarView(children: [
            page([
              for (final h in app.households)
                for (final r in h.value['requests'] as List)
                  Card(
                    child: ListTile(
                      title: Text(r[2]),
                      subtitle: Text('${h.value['building']}-${h.value['door']} · ${h.value['name']} · ${r[5]}\n${r[3]}'),
                      trailing: PopupMenuButton<String>(
                        onSelected: (s) => app.update(() => r[5] = s),
                        itemBuilder: (_) => [for (final s in statuses) PopupMenuItem(value: s, child: Text(s))],
                      ),
                    ),
                  ),
            ]),
            page([
              Wrap(spacing: 10, runSpacing: 10, children: [
                FilledButton(onPressed: () => addNotice(context, 'ЧУХАЛ'), child: const Text('Чухал зарлал нэмэх')),
                OutlinedButton(onPressed: () => addNotice(context, 'МЭДЭЭЛЭЛ'), child: const Text('Ердийн зарлал нэмэх')),
              ]),
              for (final n in app.notices)
                Card(
                  child: ListTile(
                    title: Text(n[1]),
                    subtitle: Text('${n[0]} · ${n[3]}\n${n[2]}'),
                    trailing: IconButton(
                        icon: const Icon(Icons.delete_outline), onPressed: () => app.update(() => app.notices.remove(n))),
                  ),
                ),
            ]),
            page([
              for (final h in app.households)
                Card(
                  child: ListTile(
                    leading: Icon(h.value['paid'] != null ? Icons.check_circle : Icons.schedule,
                        color: h.value['paid'] != null ? AppColors.teal : AppColors.coral),
                    title: Text(h.value['name']),
                    subtitle: Text('${h.value['building']}-р байр, ${h.value['door']} тоот · ${h.key}'),
                    trailing: Text(h.value['paid'] != null ? 'Төлсөн' : 'Төлөөгүй'),
                  ),
                ),
            ]),
          ]),
        ),
      );
}
