import 'package:flutter/material.dart';

import 'data.dart';
import 'state.dart';

const kSale = Color(0xFFC2410C);
const kGood = Color(0xFF15803D);

void snack(BuildContext context, String message) {
  final m = ScaffoldMessenger.of(context);
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(
    content: Text(message),
    duration: const Duration(seconds: 2),
    behavior: SnackBarBehavior.floating,
  ));
}

Future<bool> confirmDialog(
  BuildContext context,
  String title,
  String body, {
  String yes = 'নিশ্চিত করুন',
}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('থাক')),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, true), child: Text(yes)),
      ],
    ),
  );
  return r == true;
}

Widget pageTitle(String text, {String? sub, BuildContext? context}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(text,
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
      if (sub != null && context != null)
        Text(sub,
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant)),
    ]),
  );
}

// =====================================================================
// Book cover (drawn, no images needed)
// =====================================================================
class BookCover extends StatelessWidget {
  final Book book;
  const BookCover(this.book, {super.key});

  @override
  Widget build(BuildContext context) {
    final colors = palettes[book.pal % palettes.length];
    return AspectRatio(
      aspectRatio: 3 / 4,
      child: LayoutBuilder(builder: (context, c) {
        final w = c.maxWidth;
        return Container(
          padding: EdgeInsets.fromLTRB(w * .14, w * .11, w * .08, w * .10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
            ),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(5),
              bottomLeft: Radius.circular(5),
              topRight: Radius.circular(10),
              bottomRight: Radius.circular(10),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(.18),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                book.author,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white.withOpacity(.88),
                  fontSize: w * .075,
                  height: 1.3,
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: w * .18,
                    height: 2,
                    margin: EdgeInsets.only(bottom: w * .04),
                    color: Colors.white70,
                  ),
                  Text(
                    book.title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: w * .135,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }),
    );
  }
}

// =====================================================================
// Book card (customer grids and rows)
// =====================================================================
class BookCard extends StatelessWidget {
  final Book book;
  final double width;
  const BookCard(this.book, {super.key, required this.width});

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final cs = Theme.of(context).colorScheme;
    final wished = s.isWished(book.id);
    final soldOut = book.stock <= 0;

    String? tag;
    Color tagColor = kSale;
    if (soldOut) {
      tag = 'স্টক শেষ';
      tagColor = const Color(0xFF475569);
    } else if (book.used) {
      tag = 'ব্যবহৃত';
      tagColor = const Color(0xFF334155);
    } else if (book.off > 0) {
      tag = '${bn(book.off)}% ছাড়';
    }

    return SizedBox(
      width: width,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => showBookDetail(context, book.id),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(children: [
              BookCover(book),
              Positioned(
                top: 6,
                right: 6,
                child: Material(
                  color: Colors.white.withOpacity(.92),
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => s.toggleWish(book.id),
                    child: Padding(
                      padding: const EdgeInsets.all(7),
                      child: Icon(
                        wished ? Icons.favorite : Icons.favorite_border,
                        size: 18,
                        color:
                            wished ? const Color(0xFFD6336C) : Colors.black54,
                      ),
                    ),
                  ),
                ),
              ),
              if (tag != null)
                Positioned(
                  left: 0,
                  bottom: 8,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(6, 1, 8, 1),
                    decoration: BoxDecoration(
                      color: tagColor,
                      borderRadius: const BorderRadius.horizontal(
                          right: Radius.circular(6)),
                    ),
                    child: Text(
                      tag,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
            ]),
            const SizedBox(height: 8),
            Text(
              book.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w700, height: 1.25),
            ),
            Text(
              book.author,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 4),
            Row(children: [
              Expanded(
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(
                      text: taka(book.price),
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    if (book.mrp > book.price)
                      TextSpan(
                        text: '  ${taka(book.mrp)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: cs.onSurfaceVariant,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                  ]),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton.filledTonal(
                visualDensity: VisualDensity.compact,
                tooltip: 'কার্টে যোগ করুন',
                onPressed: soldOut
                    ? null
                    : () {
                        final err = s.addToCart(book.id);
                        snack(context, err ?? 'কার্টে যোগ হয়েছে');
                      },
                icon: const Icon(Icons.add, size: 18),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title, text;
  final String? actionLabel;
  final VoidCallback? onAction;
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      child: Column(children: [
        CircleAvatar(
          radius: 36,
          backgroundColor: cs.primaryContainer,
          child: Icon(icon, size: 32, color: cs.onPrimaryContainer),
        ),
        const SizedBox(height: 14),
        Text(title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(text,
            textAlign: TextAlign.center,
            style: TextStyle(color: cs.onSurfaceVariant)),
        if (actionLabel != null) ...[
          const SizedBox(height: 16),
          FilledButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ]),
    );
  }
}

class StatTile extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const StatTile(
      {super.key,
      required this.icon,
      required this.label,
      required this.value});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: cs.primary),
          const SizedBox(height: 8),
          Text(value,
              style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          Text(label, style: TextStyle(color: cs.onSurfaceVariant)),
        ]),
      ),
    );
  }
}

/// Two-column grid of [StatTile]s.
Widget statGrid(BuildContext context, List<StatTile> tiles) {
  final w = (MediaQuery.of(context).size.width - 32 - 12) / 2;
  return Wrap(
    spacing: 12,
    runSpacing: 12,
    children: [for (final t in tiles) SizedBox(width: w, child: t)],
  );
}

class StepTracker extends StatelessWidget {
  final int step;
  const StepTracker({super.key, required this.step});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final on = cs.primary;
    final off = cs.outlineVariant;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < 4; i++)
          Expanded(
            child: Column(children: [
              Row(children: [
                Expanded(
                  child: Container(
                    height: 2,
                    color: i == 0
                        ? Colors.transparent
                        : (i <= step ? on : off),
                  ),
                ),
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i <= step ? on : off,
                  ),
                ),
                Expanded(
                  child: Container(
                    height: 2,
                    color: i == 3
                        ? Colors.transparent
                        : (i < step ? on : off),
                  ),
                ),
              ]),
              const SizedBox(height: 6),
              Text(
                orderSteps[i],
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: i == step ? FontWeight.w700 : FontWeight.w400,
                  color: i == step ? cs.onSurface : cs.onSurfaceVariant,
                ),
              ),
            ]),
          ),
      ],
    );
  }
}

// =====================================================================
// Order card, used by customer, seller and admin
// =====================================================================
/// mode: 'customer' (can cancel), 'seller' (own lines + advance) or
/// 'admin' (all lines + advance).
class OrderCard extends StatelessWidget {
  final Order order;
  final String mode;
  const OrderCard({super.key, required this.order, required this.mode});

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final cs = Theme.of(context).colorScheme;
    final me = s.me;
    final o = order;

    final lines = mode == 'seller'
        ? o.lines.where((l) => l.sellerId == me?.id).toList()
        : o.lines;
    final shownTotal = mode == 'seller'
        ? lines.fold<int>(0, (a, l) => a + l.price * l.qty)
        : o.total;
    final canAdvance = mode != 'customer' && !o.cancelled;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(o.id, style: const TextStyle(fontWeight: FontWeight.w800)),
            const Spacer(),
            Text(fmtTime(o.at),
                style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant)),
          ]),
          if (mode != 'customer') ...[
            const SizedBox(height: 6),
            Text('${o.name} · ${bn(o.phone)}',
                style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(o.addr, style: TextStyle(color: cs.onSurfaceVariant)),
            Text('পেমেন্ট: ${o.pay}',
                style: TextStyle(color: cs.onSurfaceVariant)),
          ],
          const Divider(height: 20),
          for (final l in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                        child: Text(
                            '${l.title}${l.qty > 1 ? ' ×${bn(l.qty)}' : ''}',
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                      ),
                      Text(taka(l.price * l.qty)),
                    ]),
                    Row(children: [
                      if (mode == 'admin')
                        Expanded(
                          child: Text('বিক্রেতা: ${s.shopName(l.sellerId)}',
                              style: TextStyle(
                                  fontSize: 12.5, color: cs.onSurfaceVariant)),
                        )
                      else
                        const Spacer(),
                      Chip(
                        label: Text(o.cancelled
                            ? 'বাতিল'
                            : orderSteps[l.step]),
                        visualDensity: VisualDensity.compact,
                      ),
                      if (canAdvance && l.step < 3)
                        TextButton(
                          onPressed: () {
                            s.advanceLine(o, l);
                            snack(context,
                                'অবস্থা: ${orderSteps[l.step]}');
                          },
                          child: Text('→ ${orderSteps[l.step + 1]}'),
                        ),
                    ]),
                  ]),
            ),
          Row(children: [
            Text(mode == 'seller' ? 'আপনার অংশের মোট' : 'মোট (ডেলিভারি সহ)'),
            const Spacer(),
            Text(taka(shownTotal),
                style: const TextStyle(fontWeight: FontWeight.w800)),
          ]),
          if (mode != 'seller') ...[
            const SizedBox(height: 12),
            if (o.cancelled)
              Text('এই অর্ডার বাতিল করা হয়েছে।',
                  style: TextStyle(color: cs.error, fontWeight: FontWeight.w600))
            else
              StepTracker(step: o.step),
          ],
          if (mode == 'customer' && o.canCancel)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                style: TextButton.styleFrom(foregroundColor: kSale),
                onPressed: () async {
                  final ok = await confirmDialog(context, 'অর্ডার বাতিল করবেন?',
                      '${o.id} বাতিল হলে বইগুলো আবার স্টকে ফিরে যাবে।',
                      yes: 'বাতিল করুন');
                  if (!ok) return;
                  final err = s.cancelOrder(o);
                  if (context.mounted) {
                    snack(context, err ?? 'অর্ডার বাতিল হয়েছে');
                  }
                },
                child: const Text('অর্ডার বাতিল করুন'),
              ),
            ),
        ]),
      ),
    );
  }
}

// =====================================================================
// Profile (all roles): info, theme, logout
// =====================================================================
class ProfileCard extends StatelessWidget {
  const ProfileCard({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final cs = Theme.of(context).colorScheme;
    final u = s.me;
    if (u == null) return const SizedBox.shrink();

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: cs.primaryContainer,
              child: Text(
                u.name.isEmpty ? '?' : String.fromCharCode(u.name.runes.first),
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: cs.onPrimaryContainer),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(u.name,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800)),
                    Text(bn(u.phone),
                        style: TextStyle(color: cs.onSurfaceVariant)),
                    if (u.shop.isNotEmpty)
                      Text('দোকান: ${u.shop}',
                          style: TextStyle(color: cs.onSurfaceVariant)),
                    const SizedBox(height: 4),
                    Chip(
                      label: Text(roleLabel(u.role)),
                      visualDensity: VisualDensity.compact,
                    ),
                  ]),
            ),
          ]),
        ),
      ),
      const SizedBox(height: 12),
      Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('থিম',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(value: ThemeMode.system, label: Text('সিস্টেম')),
                  ButtonSegment(value: ThemeMode.light, label: Text('আলো')),
                  ButtonSegment(value: ThemeMode.dark, label: Text('অন্ধকার')),
                ],
                selected: {s.themeMode},
                onSelectionChanged: (v) => s.setTheme(v.first),
              ),
            ),
          ]),
        ),
      ),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
        onPressed: () async {
          final ok = await confirmDialog(
              context, 'লগআউট করবেন?', 'আপনার তথ্য ফোনে জমা থাকবে।',
              yes: 'লগআউট');
          if (ok) s.logout();
        },
        icon: const Icon(Icons.logout),
        label: const Text('লগআউট'),
      ),
    ]);
  }
}

// =====================================================================
// Book details sheet (customer)
// =====================================================================
void showBookDetail(BuildContext context, String id) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => BookDetail(id: id),
  );
}

class BookDetail extends StatelessWidget {
  final String id;
  const BookDetail({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final cs = Theme.of(context).colorScheme;
    final b = s.byId(id);
    if (b == null) return const SizedBox(height: 120);
    final wished = s.isWished(id);
    final rating = s.ratingOf(id);
    final inCart = s.cartQty(id);
    final soldOut = b.stock <= 0;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: 120, child: BookCover(b)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(b.title,
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w800)),
                    Text(b.author.isEmpty ? 'লেখকের নাম নেই' : b.author,
                        style: TextStyle(color: cs.onSurfaceVariant)),
                    const SizedBox(height: 8),
                    Wrap(spacing: 6, runSpacing: 6, children: [
                      Chip(
                          label: Text(b.category),
                          visualDensity: VisualDensity.compact),
                      if (b.used)
                        Chip(
                            label: Text('ব্যবহৃত · ${b.cond}'),
                            visualDensity: VisualDensity.compact),
                    ]),
                    const SizedBox(height: 6),
                    Text.rich(TextSpan(children: [
                      TextSpan(
                        text: taka(b.price),
                        style: const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.w800),
                      ),
                      if (b.mrp > b.price)
                        TextSpan(
                          text: '  ${taka(b.mrp)}',
                          style: TextStyle(
                            color: cs.onSurfaceVariant,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      if (b.off > 0)
                        TextSpan(
                          text: '  ${bn(b.off)}% ছাড়',
                          style: const TextStyle(
                              color: kSale, fontWeight: FontWeight.w700),
                        ),
                    ])),
                    const SizedBox(height: 4),
                    Text(
                      soldOut ? 'স্টক শেষ' : 'স্টকে আছে: ${bn(b.stock)}টি',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: soldOut ? kSale : kGood),
                    ),
                  ],
                ),
              ),
            ]),
            const SizedBox(height: 14),
            Text(b.desc.isEmpty ? 'বিবরণ নেই।' : b.desc,
                style: const TextStyle(height: 1.5)),
            const SizedBox(height: 8),
            Text(
              'বিক্রেতা: ${s.shopName(b.sellerId)}${b.city.isEmpty ? '' : ' · ${b.city}'}',
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 10),
            Row(children: [
              const Text('আপনার রেটিং',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const Spacer(),
              for (var n = 1; n <= 5; n++)
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: '${bn(n)} তারা',
                  onPressed: () => s.rate(id, n),
                  icon: Icon(
                    n <= rating
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: const Color(0xFFE8A21A),
                    size: 28,
                  ),
                ),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              IconButton.outlined(
                tooltip: 'উইশলিস্ট',
                onPressed: () => s.toggleWish(id),
                icon: Icon(
                  wished ? Icons.favorite : Icons.favorite_border,
                  color: wished ? const Color(0xFFD6336C) : null,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: soldOut
                      ? null
                      : () {
                          final err = s.addToCart(id);
                          snack(context, err ?? 'কার্টে যোগ হয়েছে');
                        },
                  child:
                      Text(inCart == 0 ? 'কার্টে' : 'কার্টে (${bn(inCart)})'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  onPressed: soldOut
                      ? null
                      : () {
                          if (inCart == 0) {
                            final err = s.addToCart(id);
                            if (err != null) {
                              snack(context, err);
                              return;
                            }
                          }
                          Navigator.pop(context);
                          s.goTab(2);
                        },
                  child: const Text('এখনই কিনুন'),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
// Checkout sheet (customer)
// =====================================================================
void showCheckout(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const CheckoutSheet(),
  );
}

class CheckoutSheet extends StatefulWidget {
  const CheckoutSheet({super.key});

  @override
  State<CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends State<CheckoutSheet> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  final _addr = TextEditingController();
  String _pay = 'ক্যাশ অন ডেলিভারি';
  String _err = '';
  Order? _placed;

  @override
  void initState() {
    super.initState();
    final u = Scope.read(context).me;
    _name = TextEditingController(text: u?.name ?? '');
    _phone = TextEditingController(text: u?.phone ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _addr.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    final s = Scope.read(context);
    final err = s.placeOrder(
        _name.text.trim(), normPhone(_phone.text), _addr.text.trim(), _pay);
    setState(() {
      _err = err ?? '';
      _placed = err == null ? s.lastOrder : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context);
    final cs = Theme.of(context).colorScheme;
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    if (_placed != null) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: cs.primaryContainer,
              child: Icon(Icons.check_rounded,
                  size: 36, color: cs.onPrimaryContainer),
            ),
            const SizedBox(height: 12),
            const Text('অর্ডার হয়ে গেছে',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text('অর্ডার নম্বর ${_placed!.id}',
                style: const TextStyle(fontWeight: FontWeight.w600)),
            Text('মোট ${taka(_placed!.total)} · ${_placed!.pay}',
                style: TextStyle(color: cs.onSurfaceVariant)),
            const SizedBox(height: 18),
            FilledButton(
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48)),
              onPressed: () {
                Navigator.pop(context);
                s.goTab(3);
              },
              child: const Text('অর্ডার ট্র্যাক করুন'),
            ),
          ]),
        ),
      );
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + bottom),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('ডেলিভারির তথ্য',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              TextFormField(
                controller: _name,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                    labelText: 'নাম', border: OutlineInputBorder()),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'নাম লিখুন।' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                    labelText: 'মোবাইল নম্বর',
                    hintText: '০১৭XXXXXXXX',
                    border: OutlineInputBorder()),
                validator: (v) => validPhone(v ?? '')
                    ? null
                    : '১১ সংখ্যার মোবাইল নম্বর দিন, যেমন ০১৭১২৩৪৫৬৭৮।',
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _addr,
                maxLines: 2,
                decoration: const InputDecoration(
                    labelText: 'ঠিকানা',
                    hintText: 'বাড়ি, রাস্তা, এলাকা, জেলা',
                    border: OutlineInputBorder()),
                validator: (v) =>
                    (v ?? '').trim().length >= 8 ? null : 'পুরো ঠিকানা লিখুন।',
              ),
              const SizedBox(height: 14),
              const Text('পেমেন্ট',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Wrap(spacing: 8, children: [
                for (final p in ['ক্যাশ অন ডেলিভারি', 'বিকাশ', 'নগদ'])
                  ChoiceChip(
                    label: Text(p),
                    selected: _pay == p,
                    onSelected: (_) => setState(() => _pay = p),
                  ),
              ]),
              const SizedBox(height: 14),
              Row(children: [
                const Text('মোট',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const Spacer(),
                Text(taka(s.totals.total),
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 6),
              Text('ডেমো অ্যাপ: আসল পেমেন্ট হয় না, কোনো টাকা কাটা হবে না।',
                  style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
              if (_err.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(_err, style: const TextStyle(color: kSale)),
                ),
              const SizedBox(height: 14),
              FilledButton(
                style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50)),
                onPressed: _submit,
                child: const Text('অর্ডার নিশ্চিত করুন'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
