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
  bool hide = true;

  void submit() {
    if (!form.currentState!.validate()) return;
    if (!app.login(phone.trim(), pass)) setState(() => error = 'Утасны дугаар эсвэл нууц үг буруу байна');
  }

  InputDecoration deco(String label, {Widget? suffix}) => InputDecoration(
      labelText: label, suffixIcon: suffix, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.tealDark,
      body: Center(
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
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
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
                      validator: (v) => v!.isEmpty ? 'Нууц үгээ оруулна уу' : null,
                    ),
                    if (error != null)
                      Padding(padding: const EdgeInsets.only(top: 10), child: Text(error!, style: ts(12, color: Colors.red))),
                    const SizedBox(height: 18),
                    FilledButton(
                        onPressed: submit,
                        style: FilledButton.styleFrom(backgroundColor: AppColors.teal, padding: const EdgeInsets.all(15)),
                        child: const Text('Нэвтрэх')),
                    const SizedBox(height: 12),
                    Text('Туршилтын эрх: ${AppState.demoPhone} / ${AppState.demoPass}',
                        textAlign: TextAlign.center, style: ts(11, color: AppColors.muted)),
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
