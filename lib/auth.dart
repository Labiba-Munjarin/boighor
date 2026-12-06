import 'package:flutter/material.dart';

import 'data.dart';
import 'state.dart';

/// Login and register screen. On success the app state changes and
/// the shell switches to the right screen for the user's role.
class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool _register = false;
  bool _hide = true;
  String _role = 'customer';
  String _err = '';
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _pass = TextEditingController();
  final _shop = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _pass.dispose();
    _shop.dispose();
    super.dispose();
  }

  void _submit() {
    final s = Scope.read(context);
    final err = _register
        ? s.register(
            name: _name.text,
            phone: _phone.text,
            pass: _pass.text,
            role: _role,
            shop: _shop.text,
          )
        : s.login(_phone.text, _pass.text);
    if (mounted) setState(() => _err = err ?? '');
  }

  void _fill(List<String> d) {
    setState(() {
      _register = false;
      _phone.text = d[1];
      _pass.text = d[2];
      _err = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.menu_book_rounded, color: cs.primary, size: 40),
                    const SizedBox(width: 10),
                    Text('বইঘর',
                        style: TextStyle(
                            fontSize: 38,
                            fontWeight: FontWeight.w800,
                            color: cs.primary)),
                  ]),
                  const SizedBox(height: 6),
                  Text(
                    _register ? 'নতুন অ্যাকাউন্ট খুলুন' : 'আপনার অ্যাকাউন্টে ঢুকুন',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: cs.onSurfaceVariant, fontSize: 16),
                  ),
                  const SizedBox(height: 22),
                  if (_register) ...[
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                            value: 'customer',
                            icon: Icon(Icons.person_outline),
                            label: Text('ক্রেতা')),
                        ButtonSegment(
                            value: 'seller',
                            icon: Icon(Icons.storefront_outlined),
                            label: Text('বিক্রেতা')),
                      ],
                      selected: {_role},
                      onSelectionChanged: (v) =>
                          setState(() => _role = v.first),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _name,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                          labelText: 'আপনার নাম',
                          border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    if (_role == 'seller') ...[
                      TextField(
                        controller: _shop,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                            labelText: 'দোকানের নাম',
                            border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                  TextField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                        labelText: 'মোবাইল নম্বর',
                        hintText: '০১৭XXXXXXXX',
                        prefixIcon: Icon(Icons.phone_outlined),
                        border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _pass,
                    obscureText: _hide,
                    onSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      labelText: 'পাসওয়ার্ড',
                      helperText: _register ? 'কমপক্ষে ৬ অক্ষর' : null,
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        tooltip: _hide ? 'দেখান' : 'লুকান',
                        icon: Icon(_hide
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined),
                        onPressed: () => setState(() => _hide = !_hide),
                      ),
                    ),
                  ),
                  if (_err.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(_err, style: TextStyle(color: cs.error)),
                    ),
                  if (_register && _role == 'seller')
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        'বিক্রেতা অ্যাকাউন্ট অ্যাডমিন অনুমোদন করার পর বই তুলতে পারবে।',
                        style: TextStyle(color: cs.onSurfaceVariant),
                      ),
                    ),
                  const SizedBox(height: 16),
                  FilledButton(
                    style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(50)),
                    onPressed: _submit,
                    child: Text(_register ? 'অ্যাকাউন্ট খুলুন' : 'লগইন'),
                  ),
                  TextButton(
                    onPressed: () => setState(() {
                      _register = !_register;
                      _err = '';
                    }),
                    child: Text(_register
                        ? 'আগে থেকে অ্যাকাউন্ট আছে? লগইন করুন'
                        : 'নতুন? অ্যাকাউন্ট খুলুন'),
                  ),
                  if (!_register) ...[
                    const SizedBox(height: 14),
                    Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('ডেমো অ্যাকাউন্ট',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15)),
                              const SizedBox(height: 4),
                              Text('চাপ দিলে নম্বর ও পাসওয়ার্ড বসে যাবে।',
                                  style: TextStyle(
                                      color: cs.onSurfaceVariant,
                                      fontSize: 13)),
                              const SizedBox(height: 10),
                              Wrap(spacing: 8, children: [
                                for (final d in demoLogins)
                                  ActionChip(
                                    label: Text(d[0]),
                                    onPressed: () => _fill(d),
                                  ),
                              ]),
                            ]),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
