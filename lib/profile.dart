import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'payment.dart';
import 'screens.dart';
import 'state.dart';
import 'theme.dart';
import 'widgets.dart';

Future<List<String>?> ask(BuildContext context, String title, Map<String, String> fields, {bool secret = false}) {
  final v = Map.of(fields);
  return showDialog<List<String>>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (final k in fields.keys)
            TextFormField(initialValue: v[k], obscureText: secret, onChanged: (x) => v[k] = x, decoration: InputDecoration(labelText: k)),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: const Text('Болих')),
        TextButton(
            onPressed: () => Navigator.pop(c, [for (final x in v.values) secret ? x : x.trim()]),
            child: const Text('Хадгалах')),
      ],
    ),
  );
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> photo(BuildContext context) async {
    final f = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 400, imageQuality: 80);
    if (f == null) return;
    final bytes = await f.readAsBytes();
    final e = await app.setAvatar(bytes);
    if (e != null && context.mounted) info(context, 'Алдаа', e);
  }

  Future<void> edit(BuildContext context) async {
    final r = await ask(context, 'Хувийн мэдээлэл',
        {'Нэр': app.name, 'И-мэйл': app.email, 'Байр': app.building, 'Тоот': app.door, 'Машины дугаар': app.car});
    if (r == null) return;
    if (r[0].isEmpty || r[2].isEmpty || r[3].isEmpty) {
      if (context.mounted) info(context, 'Дутуу байна', 'Нэр, байр, тоот заавал хэрэгтэй.');
      return;
    }
    final e = await app.updateProfile(name: r[0], email: r[1], building: r[2], door: r[3], car: r[4]);
    if (e != null && context.mounted) info(context, 'Алдаа', e);
  }

  Future<void> password(BuildContext context) async {
    final r = await ask(context, 'Нууц үг солих', {'Хуучин нууц үг': '', 'Шинэ нууц үг': ''}, secret: true);
    if (r == null || !context.mounted) return;
    final e = await app.changePassword(r[0], r[1]);
    if (!context.mounted) return;
    info(context, 'Нууц үг', e ?? 'Амжилттай солигдлоо.');
  }

  Future<void> addMember(BuildContext context) async {
    final r = await ask(context, 'Гишүүн нэмэх', {'Нэр': '', 'Таны хэн болох': ''});
    if (r == null || r[0].isEmpty) return;
    final e = await app.addMember(r[0], r[1]);
    if (e != null && context.mounted) info(context, 'Алдаа', e);
  }

  Widget card(List<Widget> children) => Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: cardBox(),
        child: Material(color: Colors.transparent, child: Column(children: children)),
      );

  Widget tile(IconData icon, String title, VoidCallback onTap, [String? sub]) => ListTile(
        leading: Icon(icon, color: AppColors.teal),
        title: Text(title, style: ts(13, weight: FontWeight.w700)),
        subtitle: sub == null || sub.isEmpty ? null : Text(sub, style: ts(11, color: AppColors.muted)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      );

  Widget stat(String value, String label) => Expanded(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          padding: const EdgeInsets.all(12),
          decoration: cardBox(color: AppColors.mint),
          child: Column(children: [
            Text(value, style: ts(17, weight: FontWeight.w800, color: AppColors.teal)),
            Text(label, textAlign: TextAlign.center, style: ts(10, color: AppColors.muted)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final String? avatar = app.avatarUrl;
    return Column(children: [
      GestureDetector(
        onTap: () => photo(context),
        child: CircleAvatar(
          radius: 44,
          backgroundColor: AppColors.teal,
          backgroundImage: avatar == null ? null : NetworkImage(avatar),
          child: avatar == null ? Text(app.name.characters.first, style: ts(30, color: Colors.white)) : null,
        ),
      ),
      TextButton(onPressed: () => photo(context), child: const Text('Зураг солих')),
      Text(app.name, style: ts(19, weight: FontWeight.w800)),
      Text('${app.phone} · ${app.building}-р байр, ${app.door} тоот', style: ts(12, color: AppColors.muted)),
      const SizedBox(height: 16),
      // statistics
      Row(children: [
        stat('${app.requests.where((r) => !r.done).length}', 'Идэвхтэй хүсэлт'),
        stat(app.paid ? '0₮' : '128,500₮', 'Үлдэгдэл'),
        stat('${app.family.length}', 'Гэр бүл'),
      ]),
      const SizedBox(height: 14),
      Grid2([card([
        tile(Icons.person_outline, 'Хувийн мэдээлэл', () => edit(context),
            [app.email, app.car].where((e) => e != '').join(' · ')),
        tile(Icons.lock_outline, 'Нууц үг солих', () => password(context)),
        tile(Icons.receipt_long, app.paid ? 'Төлбөрийн баримт' : 'Төлбөр төлөх',
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PayPage()))),
      ]),
      card([
        ListTile(
          title: Text('Гэр бүлийн гишүүд', style: ts(13, weight: FontWeight.w800)),
          trailing: IconButton(icon: const Icon(Icons.person_add_alt), onPressed: () => addMember(context)),
        ),
        for (final m in app.family)
          ListTile(
            title: Text(m.label),
            trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => app.removeMember(m)),
          ),
      ]),
      card([
        for (final k in app.settings.keys)
          SwitchListTile(title: Text(k, style: ts(13)), value: app.settings[k] ?? false, onChanged: (v) => app.setSetting(k, v)),
      ]),
      card([
        tile(Icons.support_agent, 'Тусламж',
            () => info(context, 'Тусламж', 'СӨХ-ийн алба: 7000-0000 (жишээ дугаар)\nДаваа–Баасан 09:00–18:00')),
        tile(Icons.info_outline, 'Аппын тухай', () => info(context, 'СӨХ менежер', 'Хувилбар 1.0.0')),
      ])]),

      TextButton.icon(onPressed: app.logout, icon: const Icon(Icons.logout), label: const Text('Системээс гарах')),
    ]);
  }
}
