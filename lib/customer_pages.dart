import 'package:flutter/material.dart';

import 'data.dart';
import 'state.dart';
import 'widgets.dart';

const _cardTextHeight = 116.0;

Widget _sectionTitle(String title, {String? action, VoidCallback? onAction}) {
  return Padding(
    padding: const EdgeInsets.fromLTRB(16, 22, 16, 10),
    child: Row(children: [
      Text(title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
      const Spacer(),
      if (action != null) TextButton(onPressed: onAction, child: Text(action)),
    ]),
  );
}

Widget _bookRow(List<Book> list) {
  return SizedBox(
    height: 138 * 4 / 3 + _cardTextHeight + 4,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(width: 14),
      itemBuilder: (_, i) => BookCard(list[i], width: 138),
    ),
  );
}

SliverPadding _bookGrid(BuildContext context, List<Book> list) {
  final cardW = (MediaQuery.of(context).size.width - 32 - 14) / 2;
  return SliverPadding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
    sliver: SliverGrid(
      delegate: SliverChildBuilderDelegate(
        (_, i) => BookCard(list[i], width: cardW),
        childCount: list.length,
      ),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 18,
        crossAxisSpacing: 14,
        mainAxisExtent: cardW * 4 / 3 + _cardTextHeight,
      ),
    ),
  );
}

// =====================================================================
// Home
// =====================================================================
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;

    // Keep the box in sync when the query is cleared from elsewhere
    // (changing a controller during build is not allowed, so do it after).
    if (_search.text != s.query) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final q = Scope.read(context).query;
        if (mounted && _search.text != q) {
          _search.value = TextEditingValue(
            text: q,
            selection: TextSelection.collapsed(offset: q.length),
          );
        }
      });
    }
    final filtering = s.query.trim().isNotEmpty || s.cat != 'সব';

    final header = Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.menu_book_rounded, color: cs.primary, size: 28),
          const SizedBox(width: 8),
          Text('বইঘর',
              style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: cs.primary)),
          const Spacer(),
          IconButton.outlined(
            tooltip: 'থিম বদলান',
            onPressed: () =>
                s.setTheme(dark ? ThemeMode.light : ThemeMode.dark),
            icon: Icon(
                dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
          ),
        ]),
        const SizedBox(height: 10),
        TextField(
          controller: _search,
          onChanged: s.setQuery,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'বই বা লেখকের নাম খুঁজুন',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: s.query.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => s.setQuery(''),
                  ),
            filled: true,
            fillColor: cs.surface,
            contentPadding: EdgeInsets.zero,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: cs.outlineVariant),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: cs.outlineVariant),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final c in ['সব', ...categories, 'ব্যবহৃত'])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(c == 'ব্যবহৃত' ? 'ব্যবহৃত বই' : c),
                    selected: s.cat == c,
                    onSelected: (_) => s.setCat(c),
                  ),
                ),
            ],
          ),
        ),
      ]),
    );

    final slivers = <Widget>[SliverToBoxAdapter(child: header)];

    if (filtering) {
      final list = s.filtered;
      slivers.add(SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          child: Row(children: [
            Text('${bn(list.length)}টি বই পাওয়া গেছে',
                style: TextStyle(color: cs.onSurfaceVariant)),
            const Spacer(),
            DropdownButton<String>(
              value: s.sort,
              underline: const SizedBox.shrink(),
              items: const [
                DropdownMenuItem(value: 'pop', child: Text('জনপ্রিয়')),
                DropdownMenuItem(value: 'low', child: Text('দাম কম')),
                DropdownMenuItem(value: 'high', child: Text('দাম বেশি')),
              ],
              onChanged: (v) => s.setSort(v ?? 'pop'),
            ),
          ]),
        ),
      ));
      if (list.isEmpty) {
        slivers.add(SliverToBoxAdapter(
          child: EmptyState(
            icon: Icons.search_off_rounded,
            title: 'কোনো বই পাওয়া যায়নি',
            text: 'অন্য নাম বা ক্যাটাগরি দিয়ে খুঁজে দেখুন।',
            actionLabel: 'সব বই দেখুন',
            onAction: s.clearFilters,
          ),
        ));
      } else {
        slivers.add(_bookGrid(context, list));
      }
    } else {
      final pct = s.couponPercent('BOI10');
      slivers.addAll([
        SliverToBoxAdapter(
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: cs.primary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(children: [
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('স্বাগতম, ${s.me?.name ?? ''}',
                          style: TextStyle(
                              color: cs.onPrimary.withOpacity(.85),
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text('প্রিয় বই এখন কম দামে',
                          style: TextStyle(
                              color: cs.onPrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      if (pct > 0) ...[
                        Text('কুপন BOI10 দিলে বইয়ের দামে বাড়তি ${bn(pct)}% ছাড়',
                            style: TextStyle(color: cs.onPrimary)),
                        const SizedBox(height: 12),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: cs.onPrimary,
                            foregroundColor: cs.primary,
                          ),
                          onPressed: () {
                            s.applyCoupon('BOI10');
                            snack(context,
                                'BOI10 কুপন যোগ হয়েছে। কার্টে দেখুন');
                          },
                          child: const Text('কুপন নিন'),
                        ),
                      ],
                    ]),
              ),
              Icon(Icons.auto_stories_rounded,
                  size: 72, color: cs.onPrimary.withOpacity(.28)),
            ]),
          ),
        ),
        SliverToBoxAdapter(child: _sectionTitle('জনপ্রিয় বই')),
        SliverToBoxAdapter(child: _bookRow(s.popular)),
        SliverToBoxAdapter(child: _sectionTitle('কম দামের বই')),
        SliverToBoxAdapter(child: _bookRow(s.cheapest)),
        SliverToBoxAdapter(
          child: _sectionTitle('ব্যবহৃত বই',
              action: 'সব দেখুন', onAction: () => s.setCat('ব্যবহৃত')),
        ),
        SliverToBoxAdapter(child: _bookRow(s.usedList)),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ]);
    }

    return SafeArea(child: CustomScrollView(slivers: slivers));
  }
}

// =====================================================================
// Wishlist
// =====================================================================
class WishPage extends StatelessWidget {
  const WishPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final cs = Theme.of(context).colorScheme;
    final ids = s.me?.wish ?? <String>[];
    final list = <Book>[];
    for (final id in ids) {
      final b = s.byId(id);
      if (b != null) list.add(b);
    }

    return SafeArea(
      child: CustomScrollView(slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('উইশলিস্ট',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
              if (list.isNotEmpty)
                Text('${bn(list.length)}টি বই',
                    style: TextStyle(color: cs.onSurfaceVariant)),
            ]),
          ),
        ),
        if (list.isEmpty)
          SliverToBoxAdapter(
            child: EmptyState(
              icon: Icons.favorite_border,
              title: 'উইশলিস্ট এখনো খালি',
              text: 'বইয়ের ওপরের হার্ট চাপলে এখানে জমা হবে।',
              actionLabel: 'বই দেখুন',
              onAction: () => s.goTab(0),
            ),
          )
        else
          _bookGrid(context, list),
      ]),
    );
  }
}

// =====================================================================
// Cart
// =====================================================================
class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final _cpn = TextEditingController();
  String _err = '';

  @override
  void dispose() {
    _cpn.dispose();
    super.dispose();
  }

  void _apply() {
    final ok = Scope.read(context).applyCoupon(_cpn.text);
    setState(() {
      _err = ok
          ? ''
          : (_cpn.text.trim().isEmpty
              ? 'কুপন কোড লিখুন।'
              : 'এই কুপন কোডটি সঠিক নয় বা বন্ধ আছে।');
    });
  }

  Widget _row(String l, String r, {bool bold = false, Color? color}) {
    final st = TextStyle(
        fontWeight: bold ? FontWeight.w800 : FontWeight.w400,
        fontSize: bold ? 18 : 15,
        color: color);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Text(l, style: st),
        const Spacer(),
        Text(r, style: st),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final cs = Theme.of(context).colorScheme;
    final lines = s.cartLines;
    final t = s.totals;
    final coupon = s.me?.coupon ?? '';

    if (lines.isEmpty) {
      return SafeArea(
        child: ListView(padding: const EdgeInsets.all(16), children: [
          pageTitle('আমার কার্ট'),
          EmptyState(
            icon: Icons.shopping_cart_outlined,
            title: 'কার্ট খালি',
            text: 'পছন্দের বই কার্টে যোগ করুন।',
            actionLabel: 'বই দেখুন',
            onAction: () => s.goTab(0),
          ),
        ]),
      );
    }

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          pageTitle('আমার কার্ট', sub: '${bn(t.count)}টি বই', context: context),
          for (final l in lines)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Row(children: [
                  GestureDetector(
                    onTap: () => showBookDetail(context, l.book.id),
                    child: SizedBox(width: 56, child: BookCover(l.book)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.book.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700)),
                        Text(
                            '${l.book.author}${l.book.used ? ' · ব্যবহৃত' : ''}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 12.5, color: cs.onSurfaceVariant)),
                        const SizedBox(height: 2),
                        Text(taka(l.book.price),
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        Row(children: [
                          IconButton.outlined(
                            visualDensity: VisualDensity.compact,
                            tooltip: 'কমান',
                            onPressed: () => s.setQty(l.book.id, l.qty - 1),
                            icon: const Icon(Icons.remove, size: 18),
                          ),
                          SizedBox(
                            width: 36,
                            child: Text(bn(l.qty),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                          ),
                          IconButton.outlined(
                            visualDensity: VisualDensity.compact,
                            tooltip: 'বাড়ান',
                            onPressed: () {
                              final err = s.addToCart(l.book.id);
                              if (err != null) snack(context, err);
                            },
                            icon: const Icon(Icons.add, size: 18),
                          ),
                        ]),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'সরান',
                    onPressed: () => s.removeFromCart(l.book.id),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ]),
              ),
            ),
          const SizedBox(height: 4),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child:
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(
                    child: TextField(
                      controller: _cpn,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        hintText: 'কুপন কোড (যেমন BOI10)',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                      onPressed: _apply, child: const Text('প্রয়োগ')),
                ]),
                if (coupon.isNotEmpty && t.pct > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                        'কুপন $coupon প্রয়োগ হয়েছে। ${bn(t.pct)}% ছাড় পাচ্ছেন।',
                        style: const TextStyle(color: kGood)),
                  )
                else if (_err.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(_err, style: const TextStyle(color: kSale)),
                  ),
              ]),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(children: [
                _row('বইয়ের দাম', taka(t.sub)),
                if (t.disc > 0)
                  _row('কুপন ছাড়', '−${taka(t.disc)}', color: kGood),
                _row('ডেলিভারি', t.ship > 0 ? taka(t.ship) : 'ফ্রি'),
                const Divider(),
                _row('মোট', taka(t.total), bold: true),
              ]),
            ),
          ),
          if (t.ship > 0)
            Container(
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                  'আর ${taka(freeShipFrom - (t.sub - t.disc))} টাকার বই নিলে ডেলিভারি ফ্রি।',
                  style: TextStyle(color: cs.onPrimaryContainer)),
            ),
          const SizedBox(height: 14),
          FilledButton(
            style:
                FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            onPressed: () => showCheckout(context),
            child: Text('অর্ডার করুন · ${taka(t.total)}'),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// Order history (saved on the phone)
// =====================================================================
class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final list = s.myOrders;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          pageTitle('আমার অর্ডার',
              sub: list.isEmpty ? null : '${bn(list.length)}টি অর্ডার',
              context: context),
          if (list.isEmpty)
            EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'এখনো কোনো অর্ডার নেই',
              text: 'অর্ডার করলে এখানে ইতিহাস ও ট্র্যাকিং দেখতে পাবেন।',
              actionLabel: 'বই দেখুন',
              onAction: () => s.goTab(0),
            )
          else
            for (final o in list) OrderCard(order: o, mode: 'customer'),
        ],
      ),
    );
  }
}

// =====================================================================
// Account
// =====================================================================
class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          pageTitle('আমার অ্যাকাউন্ট'),
          const ProfileCard(),
          const SizedBox(height: 16),
          Text(
            'এটি একটি ডেমো প্রোটোটাইপ। আসল পেমেন্ট বা ডেলিভারি হয় না। সব তথ্য শুধু এই ফোনে জমা থাকে।',
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                height: 1.5),
          ),
        ],
      ),
    );
  }
}
