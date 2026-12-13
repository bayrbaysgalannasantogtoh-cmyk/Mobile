import 'package:flutter/material.dart';

import 'state.dart';
import 'theme.dart';
import 'widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final form = GlobalKey<FormState>();
  String phone = '', pass = '';
  String? error;
  bool hide = true, register = false, busy = false;
  String name = '', building = '', door = '';

  Future<void> submit() async {
    if (busy || !form.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = null;
    });
    final e = register
        ? await app.register(phone.trim(), pass, name.trim(), building.trim(), door.trim())
        : await app.login(phone.trim(), pass);
    // амжилттай нэвтэрвэл энэ дэлгэц солигдож устсан байна
    if (mounted) {
      setState(() {
        busy = false;
        error = e;
      });
    }
  }

  InputDecoration deco(String label, {Widget? suffix}) => InputDecoration(
      labelText: label, suffixIcon: suffix, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)));

  Widget field(String label, ValueChanged<String> set) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: TextFormField(decoration: deco(label), onChanged: set, validator: (v) => v!.trim().isEmpty ? '$label оруулна уу' : null),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        alignment: Alignment.center,
        decoration: const BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF133D49), AppColors.teal])),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Column(children: [
              const Ico(AppIcon.building, size: 52, color: Colors.white),
              const SizedBox(height: 12),
              Text('Нарны хороолол', style: ts(24, weight: FontWeight.w800, color: Colors.white)),
              Text('СӨХ менежер', style: ts(13, color: Colors.white70)),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: cardBox(radius: 20),
                child: Form(
                  key: form,
                  child: Column(key: ValueKey(register), crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    if (register) ...[
                      field('Овог нэр', (v) => name = v),
                      field('Байрны дугаар', (v) => building = v),
                      field('Тоот', (v) => door = v),
                    ],
                    TextFormField(
                      keyboardType: TextInputType.phone,
                      decoration: deco('Утасны дугаар'),
                      onChanged: (v) => phone = v,
                      validator: (v) => RegExp(r'^\d{8}$').hasMatch(v!.trim()) ? null : '8 оронтой дугаар оруулна уу',
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      obscureText: hide,
                      decoration: deco('Нууц үг',
                          suffix: IconButton(
                              icon: Icon(hide ? Icons.visibility : Icons.visibility_off),
                              onPressed: () => setState(() => hide = !hide))),
                      onChanged: (v) => pass = v,
                      onFieldSubmitted: (_) => submit(),
                      validator: (v) => v!.length < 6 ? 'Нууц үг дор хаяж 6 тэмдэгт' : null,
                    ),
                    if (register)
                      Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: TextFormField(
                            obscureText: true,
                            decoration: deco('Нууц үг давтах'),
                            validator: (v) => v != pass ? 'Нууц үг таарахгүй байна' : null),
                      ),
                    if (error != null)
                      Padding(padding: const EdgeInsets.only(top: 10), child: Text(error!, style: ts(12, color: Colors.red))),
                    const SizedBox(height: 18),
                    FilledButton(
                        onPressed: busy ? null : submit,
                        style: FilledButton.styleFrom(backgroundColor: AppColors.teal, padding: const EdgeInsets.all(15)),
                        child: busy
                            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : Text(register ? 'Бүртгүүлэх' : 'Нэвтрэх')),
                    TextButton(
                        onPressed: () => setState(() {
                              register = !register;
                              error = null;
                              phone = pass = '';
                            }),
                        child: Text(register ? 'Бүртгэлтэй юу? Нэвтрэх' : 'Шинээр бүртгүүлэх')),
                  ]),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
