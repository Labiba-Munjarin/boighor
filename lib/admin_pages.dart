import 'package:flutter/material.dart';

import 'data.dart';
import 'state.dart';
import 'widgets.dart';

// =====================================================================
// Admin dashboard
// =====================================================================
class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final cs = Theme.of(context).colorScheme;
    final customers = s.users.where((u) => u.role == 'customer').length;
    final sellers = s.users.where((u) => u.role == 'seller').length;
    final pending =
        s.users.where((u) => u.role == 'seller' && u.status == 'pending');

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          pageTitle('অ্যাডমিন ড্যাশবোর্ড', sub: 'বইঘরের সারসংক্ষেপ', context: context),
          statGrid(context, [
            StatTile(
                icon: Icons.payments_outlined,
                label: 'মোট বিক্রি',
                value: taka(s.totalSales)),
            StatTile(
                icon: Icons.receipt_long_outlined,
                label: 'মোট অর্ডার',
                value: bn(s.orders.length)),
            StatTile(
                icon: Icons.people_outline,
                label: 'ক্রেতা',
                value: bn(customers)),
            StatTile(
                icon: Icons.storefront_outlined,
                label: 'বিক্রেতা',
                value: bn(sellers)),
            StatTile(
                icon: Icons.menu_book_outlined,
                label: 'মোট বই',
                value: bn(s.books.length)),
            StatTile(
                icon: Icons.pending_actions_outlined,
                label: 'অনুমোদনের অপেক্ষায়',
                value: bn(s.pendingSellers)),
          ]),
          const SizedBox(height: 20),
          const Text('নতুন বিক্রেতার আবেদন',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          if (pending.isEmpty)
            Text('কোনো আবেদন অপেক্ষায় নেই।',
                style: TextStyle(color: cs.onSurfaceVariant))
          else
            for (final u in pending)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(u.shop.isEmpty ? u.name : u.shop),
                  subtitle: Text('${u.name} · ${bn(u.phone)}'),
                  trailing: FilledButton(
                    onPressed: () {
                      s.setUserStatus(u.id, 'active');
                      snack(context, '${u.name} অনুমোদিত হয়েছে');
                    },
                    child: const Text('অনুমোদন'),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

// =====================================================================
// Admin: users
// =====================================================================
class AdminUsersPage extends StatelessWidget {
  const AdminUsersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final cs = Theme.of(context).colorScheme;
    final list = s.users.where((u) => u.role != 'admin').toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          pageTitle('ব্যবহারকারী',
              sub: '${bn(list.length)} জন', context: context),
          for (final u in list)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Expanded(
                          child: Text(u.name,
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w800)),
                        ),
                        Chip(
                          label: Text(roleLabel(u.role)),
                          visualDensity: VisualDensity.compact,
                        ),
                      ]),
                      Text(bn(u.phone),
                          style: TextStyle(color: cs.onSurfaceVariant)),
                      if (u.shop.isNotEmpty)
                        Text('দোকান: ${u.shop}',
                            style: TextStyle(color: cs.onSurfaceVariant)),
                      Text('অবস্থা: ${statusLabel(u.status)}',
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: u.status == 'active'
                                  ? kGood
                                  : (u.status == 'blocked'
                                      ? kSale
                                      : const Color(0xFFB45309)))),
                      const SizedBox(height: 8),
                      Row(children: [
                        if (u.status == 'pending')
                          FilledButton(
                            onPressed: () => s.setUserStatus(u.id, 'active'),
                            child: const Text('অনুমোদন'),
                          ),
                        if (u.status == 'blocked')
                          FilledButton(
                            onPressed: () => s.setUserStatus(u.id, 'active'),
                            child: const Text('চালু করুন'),
                          ),
                        if (u.status != 'blocked')
                          Padding(
                            padding: EdgeInsets.only(
                                left: u.status == 'pending' ? 8 : 0),
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                  foregroundColor: kSale),
                              onPressed: () async {
                                final ok = await confirmDialog(
                                    context,
                                    'অ্যাকাউন্ট বন্ধ করবেন?',
                                    '${u.name} আর লগইন করতে পারবেন না।',
                                    yes: 'বন্ধ করুন');
                                if (ok) s.setUserStatus(u.id, 'blocked');
                              },
                              child: const Text('বন্ধ করুন'),
                            ),
                          ),
                      ]),
                    ]),
              ),
            ),
        ],
      ),
    );
  }
}

// =====================================================================
// Admin: all books
// =====================================================================
class AdminBooksPage extends StatelessWidget {
  const AdminBooksPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final cs = Theme.of(context).colorScheme;
    final list = s.books;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          pageTitle('সব বই',
              sub: '${bn(list.length)}টি বই', context: context),
          for (final b in list)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: SizedBox(width: 38, child: BookCover(b)),
                title:
                    Text(b.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text(
                  '${s.shopName(b.sellerId)} · ${taka(b.price)} · স্টক ${bn(b.stock)}${b.used ? ' · ব্যবহৃত' : ''}',
                  style: TextStyle(color: cs.onSurfaceVariant),
                ),
                trailing: IconButton(
                  tooltip: 'মুছুন',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    final ok = await confirmDialog(context, 'বইটি মুছবেন?',
                        '“${b.title}” সব ক্রেতার কাছ থেকে সরে যাবে।',
                        yes: 'মুছুন');
                    if (ok) s.deleteBook(b.id);
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// =====================================================================
// Admin: all orders
// =====================================================================
class AdminOrdersPage extends StatelessWidget {
  const AdminOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final list = s.orders;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          pageTitle('সব অর্ডার',
              sub: list.isEmpty ? null : '${bn(list.length)}টি অর্ডার',
              context: context),
          if (list.isEmpty)
            const EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'এখনো কোনো অর্ডার নেই',
              text: 'ক্রেতারা অর্ডার করলে এখানে দেখা যাবে।',
            )
          else
            for (final o in list) OrderCard(order: o, mode: 'admin'),
        ],
      ),
    );
  }
}

// =====================================================================
// Admin: coupons, profile, reset
// =====================================================================
class AdminMorePage extends StatefulWidget {
  const AdminMorePage({super.key});

  @override
  State<AdminMorePage> createState() => _AdminMorePageState();
}

class _AdminMorePageState extends State<AdminMorePage> {
  final _code = TextEditingController();
  final _pct = TextEditingController();
  String _err = '';

  @override
  void dispose() {
    _code.dispose();
    _pct.dispose();
    super.dispose();
  }

  void _add() {
    final err = Scope.read(context).addCoupon(_code.text, _pct.text);
    setState(() => _err = err ?? '');
    if (err == null) {
      _code.clear();
      _pct.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final cs = Theme.of(context).colorScheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          pageTitle('আরও'),
          const Text('কুপন',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          for (final c in s.coupons)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text(c.code,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text('${bn(c.percent)}% ছাড়'),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  Switch(value: c.active, onChanged: (_) => s.toggleCoupon(c)),
                  IconButton(
                    tooltip: 'মুছুন',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => s.deleteCoupon(c),
                  ),
                ]),
              ),
            ),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child:
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('নতুন কুপন',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _code,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                          labelText: 'কোড',
                          isDense: true,
                          border: OutlineInputBorder()),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _pct,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'ছাড় %',
                          isDense: true,
                          border: OutlineInputBorder()),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(onPressed: _add, child: const Text('যোগ')),
                ]),
                if (_err.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(_err, style: const TextStyle(color: kSale)),
                  ),
              ]),
            ),
          ),
          const SizedBox(height: 24),
          const Text('আমার অ্যাকাউন্ট',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          const ProfileCard(),
          const SizedBox(height: 24),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child:
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('ডেমো ডেটা রিসেট',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(
                    'সব ব্যবহারকারী, বই ও অর্ডার মুছে নমুনা ডেটা ফিরিয়ে আনবে। সবাই লগআউট হয়ে যাবে।',
                    style: TextStyle(color: cs.onSurfaceVariant, height: 1.4)),
                const SizedBox(height: 10),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(foregroundColor: kSale),
                  onPressed: () async {
                    final ok = await confirmDialog(
                        context,
                        'সব ডেটা রিসেট করবেন?',
                        'এটা আর ফেরানো যাবে না।',
                        yes: 'রিসেট করুন');
                    if (ok) s.resetDemo();
                  },
                  child: const Text('রিসেট করুন'),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
