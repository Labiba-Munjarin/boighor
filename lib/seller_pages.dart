import 'package:flutter/material.dart';

import 'data.dart';
import 'state.dart';
import 'widgets.dart';

// =====================================================================
// Seller dashboard
// =====================================================================
class SellerDashboard extends StatelessWidget {
  const SellerDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final cs = Theme.of(context).colorScheme;
    final me = s.me!;
    final mine = s.booksOf(me.id);
    final low = mine.where((b) => b.stock <= 3).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          pageTitle(me.shop.isEmpty ? me.name : me.shop,
              sub: 'বিক্রেতা ড্যাশবোর্ড', context: context),
          statGrid(context, [
            StatTile(
                icon: Icons.payments_outlined,
                label: 'মোট বিক্রি',
                value: taka(s.revenueOf(me.id))),
            StatTile(
                icon: Icons.shopping_bag_outlined,
                label: 'বিক্রি হওয়া বই',
                value: bn(s.unitsSoldOf(me.id))),
            StatTile(
                icon: Icons.menu_book_outlined,
                label: 'আমার বই',
                value: bn(mine.length)),
            StatTile(
                icon: Icons.notifications_active_outlined,
                label: 'নতুন অর্ডার',
                value: bn(s.newLinesOf(me.id))),
          ]),
          const SizedBox(height: 20),
          const Text('স্টক কম',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          if (low.isEmpty)
            Text('সব বইয়ের স্টক ঠিক আছে।',
                style: TextStyle(color: cs.onSurfaceVariant))
          else
            for (final b in low)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: SizedBox(width: 38, child: BookCover(b)),
                  title: Text(b.title,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(
                      b.stock <= 0 ? 'স্টক শেষ' : 'স্টকে আছে ${bn(b.stock)}টি'),
                  trailing: TextButton(
                    onPressed: () => showBookForm(context, book: b),
                    child: const Text('স্টক বাড়ান'),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

// =====================================================================
// Seller: my books
// =====================================================================
class SellerBooksPage extends StatelessWidget {
  const SellerBooksPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final cs = Theme.of(context).colorScheme;
    final me = s.me!;
    final list = s.booksOf(me.id);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showBookForm(context),
        icon: const Icon(Icons.add),
        label: const Text('নতুন বই'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
          children: [
            pageTitle('আমার বই',
                sub: list.isEmpty ? null : '${bn(list.length)}টি বই',
                context: context),
            if (list.isEmpty)
              EmptyState(
                icon: Icons.menu_book_outlined,
                title: 'এখনো কোনো বই তোলেননি',
                text: '“নতুন বই” চেপে প্রথম বইটি যোগ করুন।',
                actionLabel: 'নতুন বই',
                onAction: () => showBookForm(context),
              )
            else
              for (final b in list)
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(children: [
                      SizedBox(width: 52, child: BookCover(b)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(b.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w700)),
                            Text(
                                '${taka(b.price)}${b.used ? ' · ব্যবহৃত (${b.cond})' : ''}',
                                style: TextStyle(color: cs.onSurfaceVariant)),
                            Text(
                              b.stock <= 0
                                  ? 'স্টক শেষ'
                                  : 'স্টক: ${bn(b.stock)}টি',
                              style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: b.stock <= 0
                                      ? kSale
                                      : (b.stock <= 3
                                          ? const Color(0xFFB45309)
                                          : kGood)),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'সম্পাদনা',
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => showBookForm(context, book: b),
                      ),
                      IconButton(
                        tooltip: 'মুছুন',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          final ok = await confirmDialog(
                              context,
                              'বইটি মুছবেন?',
                              '“${b.title}” তালিকা থেকে মুছে যাবে। পুরোনো অর্ডার ঠিক থাকবে।',
                              yes: 'মুছুন');
                          if (ok) s.deleteBook(b.id);
                        },
                      ),
                    ]),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------
// Add / edit book form
// ---------------------------------------------------------------------
void showBookForm(BuildContext context, {Book? book}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => BookForm(book: book),
  );
}

class BookForm extends StatefulWidget {
  final Book? book;
  const BookForm({super.key, this.book});

  @override
  State<BookForm> createState() => _BookFormState();
}

class _BookFormState extends State<BookForm> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _author;
  late final TextEditingController _price;
  late final TextEditingController _mrp;
  late final TextEditingController _stock;
  late final TextEditingController _city;
  late final TextEditingController _desc;
  late String _cat;
  late String _cond;
  late bool _used;

  @override
  void initState() {
    super.initState();
    final b = widget.book;
    _title = TextEditingController(text: b?.title ?? '');
    _author = TextEditingController(text: b?.author ?? '');
    _price = TextEditingController(text: b == null ? '' : bn(b.price));
    _mrp = TextEditingController(
        text: (b == null || b.mrp == 0) ? '' : bn(b.mrp));
    _stock = TextEditingController(text: b == null ? '' : bn(b.stock));
    _city = TextEditingController(text: b?.city ?? '');
    _desc = TextEditingController(text: b?.desc ?? '');
    _cat = b?.category ?? categories.first;
    _cond = (b == null || b.cond.isEmpty) ? 'ভালো' : b.cond;
    _used = b?.used ?? false;
  }

  @override
  void dispose() {
    _title.dispose();
    _author.dispose();
    _price.dispose();
    _mrp.dispose();
    _stock.dispose();
    _city.dispose();
    _desc.dispose();
    super.dispose();
  }

  int? _int(String v) =>
      int.tryParse(enDigits(v).replaceAll(RegExp(r'[^\d]'), ''));

  void _save() {
    if (!_form.currentState!.validate()) return;
    final s = Scope.read(context);
    final old = widget.book;
    final price = _int(_price.text)!;
    final mrp = _int(_mrp.text) ?? 0;
    final title = _title.text.trim();
    s.saveBook(Book(
      id: old?.id ?? s.newBookId(),
      title: title,
      author: _author.text.trim(),
      category: _cat,
      sellerId: s.me!.id,
      price: price,
      mrp: _used ? 0 : (mrp > price ? mrp : 0),
      stock: _int(_stock.text)!,
      desc: _desc.text.trim(),
      cond: _used ? _cond : '',
      city: _used ? _city.text.trim() : '',
      pal: old?.pal ??
          title.codeUnits.fold<int>(0, (a, c) => a + c) % palettes.length,
      pop: old?.pop ?? 0,
      used: _used,
    ));
    Navigator.pop(context);
    snack(context, old == null ? 'বই যোগ হয়েছে' : 'বই আপডেট হয়েছে');
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + bottom),
        child: Form(
          key: _form,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.book == null ? 'নতুন বই যোগ করুন' : 'বই সম্পাদনা',
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 14),
            TextFormField(
              controller: _title,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                  labelText: 'বইয়ের নাম', border: OutlineInputBorder()),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'বইয়ের নাম লিখুন।' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _author,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                  labelText: 'লেখক', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 14),
            const Text('ক্যাটাগরি',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Wrap(spacing: 8, children: [
              for (final c in categories)
                ChoiceChip(
                  label: Text(c),
                  selected: _cat == c,
                  onSelected: (_) => setState(() => _cat = c),
                ),
            ]),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('এটি ব্যবহৃত (পুরোনো) বই'),
              value: _used,
              onChanged: (v) => setState(() => _used = v),
            ),
            if (_used) ...[
              const Text('বইয়ের অবস্থা',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Wrap(spacing: 8, children: [
                for (final c in ['নতুনের মতো', 'ভালো', 'মোটামুটি'])
                  ChoiceChip(
                    label: Text(c),
                    selected: _cond == c,
                    onSelected: (_) => setState(() => _cond = c),
                  ),
              ]),
              const SizedBox(height: 12),
              TextFormField(
                controller: _city,
                decoration: const InputDecoration(
                    labelText: 'এলাকা', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
            ],
            Row(children: [
              Expanded(
                child: TextFormField(
                  controller: _price,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                      labelText: 'বিক্রয়মূল্য (৳)',
                      border: OutlineInputBorder()),
                  validator: (v) {
                    final n = _int(v ?? '');
                    return (n != null && n > 0) ? null : 'সঠিক দাম দিন।';
                  },
                ),
              ),
              if (!_used) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _mrp,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                        labelText: 'মূল দাম (ঐচ্ছিক)',
                        border: OutlineInputBorder()),
                  ),
                ),
              ],
            ]),
            const SizedBox(height: 12),
            TextFormField(
              controller: _stock,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                  labelText: 'স্টক (কয়টি আছে)', border: OutlineInputBorder()),
              validator: (v) {
                final n = _int(v ?? '');
                return n != null ? null : 'স্টকের সংখ্যা দিন (০ হলেও লিখুন)।';
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _desc,
              maxLines: 3,
              decoration: const InputDecoration(
                  labelText: 'সংক্ষিপ্ত বিবরণ', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            FilledButton(
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(50)),
              onPressed: _save,
              child: const Text('সংরক্ষণ করুন'),
            ),
          ]),
        ),
      ),
    );
  }
}

// =====================================================================
// Seller: orders containing my books
// =====================================================================
class SellerOrdersPage extends StatelessWidget {
  const SellerOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final list = s.ordersForSeller(s.me!.id);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          pageTitle('অর্ডার',
              sub: list.isEmpty ? null : '${bn(list.length)}টি অর্ডার',
              context: context),
          if (list.isEmpty)
            const EmptyState(
              icon: Icons.inbox_outlined,
              title: 'এখনো কোনো অর্ডার আসেনি',
              text: 'ক্রেতা আপনার বই কিনলে এখানে দেখা যাবে।',
            )
          else
            for (final o in list) OrderCard(order: o, mode: 'seller'),
        ],
      ),
    );
  }
}

// =====================================================================
// Seller: profile + waiting-for-approval screen
// =====================================================================
class SellerProfilePage extends StatelessWidget {
  const SellerProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          pageTitle('প্রোফাইল'),
          const ProfileCard(),
        ],
      ),
    );
  }
}

class PendingSellerPage extends StatelessWidget {
  const PendingSellerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final s = Scope.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: cs.primaryContainer,
                child: Icon(Icons.hourglass_top_rounded,
                    size: 40, color: cs.onPrimaryContainer),
              ),
              const SizedBox(height: 16),
              const Text('অনুমোদনের অপেক্ষায়',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(
                'আপনার বিক্রেতা অ্যাকাউন্ট অ্যাডমিন অনুমোদন করলে বই তুলতে পারবেন। অনুমোদনের পর আবার লগইন করুন।',
                textAlign: TextAlign.center,
                style: TextStyle(color: cs.onSurfaceVariant, height: 1.5),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: s.logout,
                icon: const Icon(Icons.logout),
                label: const Text('লগআউট'),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
