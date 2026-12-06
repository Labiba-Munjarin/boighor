import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data.dart';

class CartLine {
  final Book book;
  final int qty;
  const CartLine(this.book, this.qty);
}

class Totals {
  final int sub, disc, ship, total, count, pct;
  const Totals(this.sub, this.disc, this.ship, this.total, this.count, this.pct);
}

/// Lets any widget read the app state: `Scope.of(context)` in build methods
/// (rebuilds on change), `Scope.read(context)` inside callbacks.
class Scope extends InheritedNotifier<AppState> {
  const Scope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext c) =>
      c.dependOnInheritedWidgetOfExactType<Scope>()!.notifier!;

  static AppState read(BuildContext c) =>
      c.getInheritedWidgetOfExactType<Scope>()!.notifier!;
}

class AppState extends ChangeNotifier {
  late SharedPreferences _p;

  // ---- database (saved on the phone as JSON) ----
  final List<AppUser> users = [];
  final List<Book> books = [];
  final List<Order> orders = [];
  final List<Coupon> coupons = [];
  String? sessionId;

  // ---- UI state (not saved) ----
  int tab = 0;
  String query = '';
  String cat = 'সব';
  String sort = 'pop';
  Order? lastOrder;
  ThemeMode themeMode = ThemeMode.system;

  // =====================================================================
  // Load / save
  // =====================================================================
  Future<void> load() async {
    _p = await SharedPreferences.getInstance();
    final t = _p.getString('theme');
    themeMode = ThemeMode.values
        .firstWhere((e) => e.name == t, orElse: () => ThemeMode.system);

    var ok = false;
    final raw = _p.getString('db1');
    if (raw != null) {
      try {
        final m = jsonDecode(raw) as Map<String, dynamic>;
        users.addAll((m['users'] as List)
            .map((e) => AppUser.fromJson(e as Map<String, dynamic>)));
        books.addAll((m['books'] as List)
            .map((e) => Book.fromJson(e as Map<String, dynamic>)));
        orders.addAll((m['orders'] as List)
            .map((e) => Order.fromJson(e as Map<String, dynamic>)));
        coupons.addAll((m['coupons'] as List)
            .map((e) => Coupon.fromJson(e as Map<String, dynamic>)));
        sessionId = m['session'] as String?;
        ok = true;
      } catch (_) {
        ok = false;
      }
    }
    if (!ok) {
      _seed();
      _save();
    }
  }

  void _seed() {
    users
      ..clear()
      ..addAll(seedUsers());
    books
      ..clear()
      ..addAll(seedBooks());
    orders.clear();
    coupons
      ..clear()
      ..addAll(seedCoupons());
    sessionId = null;
  }

  void _save() {
    _p.setString(
      'db1',
      jsonEncode({
        'users': users.map((e) => e.toJson()).toList(),
        'books': books.map((e) => e.toJson()).toList(),
        'orders': orders.map((e) => e.toJson()).toList(),
        'coupons': coupons.map((e) => e.toJson()).toList(),
        'session': sessionId,
      }),
    );
    _p.setString('theme', themeMode.name);
  }

  void _commit() {
    _save();
    notifyListeners();
  }

  // =====================================================================
  // Login / register
  // =====================================================================
  AppUser? get me {
    final id = sessionId;
    if (id == null) return null;
    for (final u in users) {
      if (u.id == id) return u;
    }
    return null;
  }

  AppUser? _byPhone(String phone) {
    for (final u in users) {
      if (u.phone == phone) return u;
    }
    return null;
  }

  void _openSession(AppUser u) {
    sessionId = u.id;
    tab = 0;
    query = '';
    cat = 'সব';
  }

  /// Returns an error message, or null on success.
  String? login(String phoneRaw, String pass) {
    final phone = normPhone(phoneRaw);
    final u = _byPhone(phone);
    if (u == null || u.passHash != hashPass(phone, pass)) {
      return 'মোবাইল নম্বর বা পাসওয়ার্ড ভুল।';
    }
    if (u.status == 'blocked') {
      return 'এই অ্যাকাউন্টটি বন্ধ করা হয়েছে। অ্যাডমিনের সাথে যোগাযোগ করুন।';
    }
    _openSession(u);
    _commit();
    return null;
  }

  /// Returns an error message, or null on success (and logs the user in).
  String? register({
    required String name,
    required String phone,
    required String pass,
    required String role,
    required String shop,
  }) {
    final n = name.trim();
    final ph = normPhone(phone);
    if (n.isEmpty) return 'নাম লিখুন।';
    if (!validPhone(ph)) {
      return '১১ সংখ্যার মোবাইল নম্বর দিন, যেমন ০১৭১২৩৪৫৬৭৮।';
    }
    if (pass.length < 6) return 'পাসওয়ার্ড কমপক্ষে ৬ অক্ষরের হতে হবে।';
    if (role == 'seller' && shop.trim().isEmpty) return 'দোকানের নাম লিখুন।';
    if (_byPhone(ph) != null) return 'এই নম্বর দিয়ে আগেই অ্যাকাউন্ট খোলা আছে।';

    final u = AppUser(
      id: 'u${DateTime.now().microsecondsSinceEpoch}',
      name: n,
      phone: ph,
      passHash: hashPass(ph, pass),
      role: role == 'seller' ? 'seller' : 'customer',
      shop: shop.trim(),
      createdAt: DateTime.now().millisecondsSinceEpoch,
      status: role == 'seller' ? 'pending' : 'active',
    );
    users.add(u);
    _openSession(u);
    _commit();
    return null;
  }

  void logout() {
    sessionId = null;
    tab = 0;
    _commit();
  }

  // =====================================================================
  // Navigation / filters (customer home)
  // =====================================================================
  void goTab(int i) {
    tab = i;
    notifyListeners();
  }

  void setQuery(String q) {
    query = q;
    notifyListeners();
  }

  void setCat(String c) {
    cat = c;
    tab = 0;
    notifyListeners();
  }

  void setSort(String v) {
    sort = v;
    notifyListeners();
  }

  void clearFilters() {
    query = '';
    cat = 'সব';
    notifyListeners();
  }

  void setTheme(ThemeMode m) {
    themeMode = m;
    _commit();
  }

  // =====================================================================
  // Catalogue
  // =====================================================================
  Book? byId(String id) {
    for (final b in books) {
      if (b.id == id) return b;
    }
    return null;
  }

  String userName(String id) {
    for (final u in users) {
      if (u.id == id) return u.name;
    }
    return 'অজানা';
  }

  String shopName(String sellerId) {
    for (final u in users) {
      if (u.id == sellerId) return u.shop.isEmpty ? u.name : u.shop;
    }
    return 'অজানা';
  }

  bool _sellerActive(String id) {
    for (final u in users) {
      if (u.id == id) return u.status == 'active';
    }
    return false;
  }

  /// Books customers can see: only from active sellers.
  List<Book> get visibleBooks =>
      books.where((b) => _sellerActive(b.sellerId)).toList();

  List<Book> get popular {
    final l = visibleBooks.where((b) => !b.used).toList()
      ..sort((a, b) => b.pop.compareTo(a.pop));
    return l.take(6).toList();
  }

  List<Book> get cheapest {
    final l = visibleBooks.where((b) => !b.used).toList()
      ..sort((a, b) => a.price.compareTo(b.price));
    return l.take(6).toList();
  }

  List<Book> get usedList =>
      visibleBooks.where((b) => b.used).take(8).toList();

  List<Book> get filtered {
    final q = query.trim().toLowerCase();
    final l = visibleBooks.where((b) {
      if (cat == 'ব্যবহৃত' && !b.used) return false;
      if (cat != 'সব' && cat != 'ব্যবহৃত' && b.category != cat) return false;
      return q.isEmpty || '${b.title} ${b.author}'.toLowerCase().contains(q);
    }).toList();
    l.sort((a, b) => sort == 'low'
        ? a.price.compareTo(b.price)
        : sort == 'high'
            ? b.price.compareTo(a.price)
            : b.pop.compareTo(a.pop));
    return l;
  }

  // =====================================================================
  // Customer: wishlist, rating, cart, coupon
  // =====================================================================
  bool isWished(String id) => me?.wish.contains(id) ?? false;

  int ratingOf(String id) => me?.ratings[id] ?? 0;

  void toggleWish(String id) {
    final u = me;
    if (u == null) return;
    if (!u.wish.remove(id)) u.wish.add(id);
    _commit();
  }

  void rate(String id, int n) {
    final u = me;
    if (u == null) return;
    if (u.ratings[id] == n) {
      u.ratings.remove(id);
    } else {
      u.ratings[id] = n;
    }
    _commit();
  }

  List<CartLine> get cartLines {
    final u = me;
    final out = <CartLine>[];
    if (u == null) return out;
    u.cart.forEach((id, q) {
      final b = byId(id);
      if (b != null && _sellerActive(b.sellerId)) out.add(CartLine(b, q));
    });
    return out;
  }

  int cartQty(String id) => me?.cart[id] ?? 0;

  int couponPercent(String code) {
    for (final c in coupons) {
      if (c.code == code && c.active) return c.percent;
    }
    return 0;
  }

  Totals get totals {
    final u = me;
    final ls = cartLines;
    var sub = 0;
    var count = 0;
    for (final l in ls) {
      sub += l.book.price * l.qty;
      count += l.qty;
    }
    final pct = u == null ? 0 : couponPercent(u.coupon);
    final disc = (sub * pct / 100).round();
    final ship = sub == 0 ? 0 : (sub - disc >= freeShipFrom ? 0 : shipFee);
    return Totals(sub, disc, ship, sub - disc + ship, count, pct);
  }

  int _maxQty(Book b) => b.used ? min(1, b.stock) : min(10, b.stock);

  /// Returns an error message, or null when added.
  String? addToCart(String id) {
    final u = me;
    final b = byId(id);
    if (u == null || b == null) return 'বইটি পাওয়া যায়নি।';
    if (b.stock <= 0) return 'বইটি স্টকে নেই।';
    final cur = u.cart[id] ?? 0;
    if (cur >= _maxQty(b)) return 'আর যোগ করা যাবে না।';
    u.cart[id] = cur + 1;
    _commit();
    return null;
  }

  void setQty(String id, int q) {
    final u = me;
    final b = byId(id);
    if (u == null) return;
    if (q <= 0 || b == null) {
      u.cart.remove(id);
    } else {
      u.cart[id] = min(q, _maxQty(b));
    }
    _commit();
  }

  void removeFromCart(String id) {
    me?.cart.remove(id);
    _commit();
  }

  /// Returns true when the code is valid and applied.
  bool applyCoupon(String code) {
    final u = me;
    if (u == null) return false;
    final c = code.trim().toUpperCase();
    final ok = couponPercent(c) > 0;
    u.coupon = ok ? c : '';
    _commit();
    return ok;
  }

  // =====================================================================
  // Orders
  // =====================================================================
  void _replaceBook(Book nb) {
    for (var i = 0; i < books.length; i++) {
      if (books[i].id == nb.id) {
        books[i] = nb;
        return;
      }
    }
  }

  /// Returns an error message, or null on success (see [lastOrder]).
  String? placeOrder(String name, String phone, String addr, String pay) {
    final u = me;
    if (u == null) return 'আগে লগইন করুন।';
    final ls = cartLines;
    if (ls.isEmpty) return 'কার্ট খালি।';
    for (final l in ls) {
      if (l.book.stock < l.qty) {
        return '“${l.book.title}” এর স্টক কম আছে। কার্ট ঠিক করে আবার চেষ্টা করুন।';
      }
    }
    final t = totals;
    final ms = DateTime.now().millisecondsSinceEpoch;
    final tail = ms.toString().substring(ms.toString().length - 6);
    final o = Order(
      id: 'BOI-${bn(tail)}',
      userId: u.id,
      name: name,
      phone: phone,
      addr: addr,
      pay: pay,
      at: ms,
      total: t.total,
      lines: [
        for (final l in ls)
          OrderLine(
            bookId: l.book.id,
            title: l.book.title,
            sellerId: l.book.sellerId,
            qty: l.qty,
            price: l.book.price,
          ),
      ],
    );
    for (final l in ls) {
      _replaceBook(
          l.book.copyWith(stock: l.book.stock - l.qty, pop: l.book.pop + l.qty));
    }
    orders.insert(0, o);
    u.cart.clear();
    u.coupon = '';
    lastOrder = o;
    _commit();
    return null;
  }

  List<Order> get myOrders {
    final u = me;
    if (u == null) return [];
    return orders.where((o) => o.userId == u.id).toList();
  }

  String? cancelOrder(Order o) {
    if (!o.canCancel) return 'এই অর্ডার আর বাতিল করা যাবে না।';
    for (final l in o.lines) {
      final b = byId(l.bookId);
      if (b != null) _replaceBook(b.copyWith(stock: b.stock + l.qty));
    }
    o.cancelled = true;
    _commit();
    return null;
  }

  /// Seller (own lines) or admin (any line) moves a line to the next step.
  void advanceLine(Order o, OrderLine l) {
    final u = me;
    if (u == null || o.cancelled) return;
    if (u.role != 'admin' && l.sellerId != u.id) return;
    if (l.step < 3) {
      l.step++;
      _commit();
    }
  }

  // =====================================================================
  // Seller
  // =====================================================================
  List<Book> booksOf(String sellerId) =>
      books.where((b) => b.sellerId == sellerId).toList();

  List<Order> ordersForSeller(String sellerId) =>
      orders.where((o) => o.lines.any((l) => l.sellerId == sellerId)).toList();

  int revenueOf(String sellerId) {
    var s = 0;
    for (final o in orders) {
      if (o.cancelled) continue;
      for (final l in o.lines) {
        if (l.sellerId == sellerId) s += l.price * l.qty;
      }
    }
    return s;
  }

  int unitsSoldOf(String sellerId) {
    var s = 0;
    for (final o in orders) {
      if (o.cancelled) continue;
      for (final l in o.lines) {
        if (l.sellerId == sellerId) s += l.qty;
      }
    }
    return s;
  }

  /// Lines of this seller still waiting at step 0 (new orders).
  int newLinesOf(String sellerId) {
    var s = 0;
    for (final o in orders) {
      if (o.cancelled) continue;
      for (final l in o.lines) {
        if (l.sellerId == sellerId && l.step == 0) s++;
      }
    }
    return s;
  }

  String newBookId() => 'b${DateTime.now().microsecondsSinceEpoch}';

  void saveBook(Book b) {
    final i = books.indexWhere((x) => x.id == b.id);
    if (i >= 0) {
      books[i] = b;
    } else {
      books.insert(0, b);
    }
    _commit();
  }

  void deleteBook(String id) {
    books.removeWhere((b) => b.id == id);
    for (final u in users) {
      u.cart.remove(id);
      u.wish.remove(id);
    }
    _commit();
  }

  // =====================================================================
  // Admin
  // =====================================================================
  void setUserStatus(String id, String status) {
    for (final u in users) {
      if (u.id == id && u.role != 'admin') u.status = status;
    }
    _commit();
  }

  int get pendingSellers =>
      users.where((u) => u.role == 'seller' && u.status == 'pending').length;

  int get totalSales {
    var s = 0;
    for (final o in orders) {
      if (!o.cancelled) s += o.total;
    }
    return s;
  }

  /// Returns an error message, or null when added.
  String? addCoupon(String codeRaw, String percentRaw) {
    final code = codeRaw.trim().toUpperCase();
    final pct = int.tryParse(enDigits(percentRaw).trim());
    if (code.length < 3) return 'কুপন কোড কমপক্ষে ৩ অক্ষরের হতে হবে।';
    if (pct == null || pct < 1 || pct > 90) return 'ছাড় ১ থেকে ৯০ এর মধ্যে দিন।';
    if (coupons.any((c) => c.code == code)) return 'এই কোড আগেই আছে।';
    coupons.add(Coupon(code: code, percent: pct));
    _commit();
    return null;
  }

  void toggleCoupon(Coupon c) {
    c.active = !c.active;
    _commit();
  }

  void deleteCoupon(Coupon c) {
    coupons.remove(c);
    _commit();
  }

  /// Wipes everything and restores the sample data.
  void resetDemo() {
    _seed();
    tab = 0;
    _commit();
  }
}
