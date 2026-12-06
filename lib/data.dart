import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';

const categories = ['উপন্যাস', 'কবিতা', 'ইতিহাস', 'শিশুতোষ', 'আত্মউন্নয়ন'];

const palettes = <List<Color>>[
  [Color(0xFF14532D), Color(0xFF0F766E)],
  [Color(0xFF1E3A5F), Color(0xFF3B82B6)],
  [Color(0xFF7C2D12), Color(0xFFC2670C)],
  [Color(0xFF5B1F3A), Color(0xFFB03A6B)],
  [Color(0xFF27303F), Color(0xFF5B6B82)],
  [Color(0xFF0B4F5C), Color(0xFFD9822B)],
  [Color(0xFF3B2F63), Color(0xFF6B5BB5)],
  [Color(0xFF5C4A12), Color(0xFFB8932B)],
];

const orderSteps = ['অর্ডার পেয়েছি', 'প্যাকেজিং', 'কুরিয়ারে', 'পৌঁছে গেছে'];
const freeShipFrom = 500;
const shipFee = 60;

/// Demo accounts, shown as quick-fill buttons on the login screen.
const demoLogins = <List<String>>[
  ['ক্রেতা', '01811111111', 'user123'],
  ['বিক্রেতা', '01711111111', 'seller123'],
  ['অ্যাডমিন', '01700000000', 'admin123'],
];

// ---------- Bangla / format helpers ----------
const _digits = '০১২৩৪৫৬৭৮৯';

String bn(Object n) => n
    .toString()
    .replaceAllMapped(RegExp(r'\d'), (m) => _digits[int.parse(m[0]!)]);

String enDigits(String s) {
  var out = s;
  for (var i = 0; i < 10; i++) {
    out = out.replaceAll(_digits[i], '$i');
  }
  return out;
}

String taka(num n) {
  final neg = n < 0;
  final s = n.abs().round().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return '${neg ? '−' : ''}৳${bn(buf.toString())}';
}

String fmtTime(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  String two(int v) => v.toString().padLeft(2, '0');
  return bn('${d.day}/${d.month}/${d.year} ${two(d.hour)}:${two(d.minute)}');
}

String normPhone(String s) =>
    enDigits(s).replaceAll(RegExp(r'[\s\-+]'), '');

bool validPhone(String s) => RegExp(r'^01\d{9}$').hasMatch(normPhone(s));

String hashPass(String phone, String pass) =>
    sha256.convert(utf8.encode('boighor|$phone|$pass')).toString();

String roleLabel(String r) =>
    r == 'admin' ? 'অ্যাডমিন' : (r == 'seller' ? 'বিক্রেতা' : 'ক্রেতা');

String statusLabel(String s) =>
    s == 'pending' ? 'অনুমোদনের অপেক্ষায়' : (s == 'blocked' ? 'বন্ধ' : 'চালু');

// ---------- Models ----------
class Book {
  final String id, title, author, category, desc, sellerId, cond, city;
  final int price, mrp, stock, pal, pop;
  final bool used;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.sellerId,
    required this.price,
    this.mrp = 0,
    this.stock = 0,
    this.desc = '',
    this.cond = '',
    this.city = '',
    this.pal = 0,
    this.pop = 0,
    this.used = false,
  });

  int get off => mrp > price ? ((mrp - price) * 100 / mrp).round() : 0;

  Book copyWith({int? stock, int? pop}) => Book(
        id: id,
        title: title,
        author: author,
        category: category,
        sellerId: sellerId,
        price: price,
        mrp: mrp,
        stock: stock ?? this.stock,
        desc: desc,
        cond: cond,
        city: city,
        pal: pal,
        pop: pop ?? this.pop,
        used: used,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'author': author,
        'category': category,
        'sellerId': sellerId,
        'price': price,
        'mrp': mrp,
        'stock': stock,
        'desc': desc,
        'cond': cond,
        'city': city,
        'pal': pal,
        'pop': pop,
        'used': used,
      };

  factory Book.fromJson(Map<String, dynamic> j) => Book(
        id: j['id'] as String,
        title: j['title'] as String,
        author: j['author'] as String,
        category: j['category'] as String,
        sellerId: j['sellerId'] as String,
        price: j['price'] as int,
        mrp: j['mrp'] as int,
        stock: j['stock'] as int,
        desc: j['desc'] as String,
        cond: j['cond'] as String,
        city: j['city'] as String,
        pal: j['pal'] as int,
        pop: j['pop'] as int,
        used: j['used'] as bool,
      );
}

class AppUser {
  final String id, name, phone, passHash, role, shop;
  final int createdAt;

  /// 'active', 'pending' (seller waiting for admin) or 'blocked'.
  String status;

  // Per-user shopping data (used by customers).
  final Map<String, int> cart;
  final List<String> wish;
  final Map<String, int> ratings;
  String coupon;

  AppUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.passHash,
    required this.role,
    required this.createdAt,
    this.shop = '',
    this.status = 'active',
    this.coupon = '',
    Map<String, int>? cart,
    List<String>? wish,
    Map<String, int>? ratings,
  })  : cart = cart ?? <String, int>{},
        wish = wish ?? <String>[],
        ratings = ratings ?? <String, int>{};

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'passHash': passHash,
        'role': role,
        'shop': shop,
        'createdAt': createdAt,
        'status': status,
        'cart': cart,
        'wish': wish,
        'ratings': ratings,
        'coupon': coupon,
      };

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: j['id'] as String,
        name: j['name'] as String,
        phone: j['phone'] as String,
        passHash: j['passHash'] as String,
        role: j['role'] as String,
        shop: j['shop'] as String,
        createdAt: j['createdAt'] as int,
        status: j['status'] as String,
        coupon: j['coupon'] as String,
        cart: (j['cart'] as Map)
            .map((k, v) => MapEntry(k as String, v as int)),
        wish: (j['wish'] as List).map((e) => e as String).toList(),
        ratings: (j['ratings'] as Map)
            .map((k, v) => MapEntry(k as String, v as int)),
      );
}

class OrderLine {
  final String bookId, title, sellerId;
  final int qty, price;

  /// 0..3 index into [orderSteps].
  int step;

  OrderLine({
    required this.bookId,
    required this.title,
    required this.sellerId,
    required this.qty,
    required this.price,
    this.step = 0,
  });

  Map<String, dynamic> toJson() => {
        'bookId': bookId,
        'title': title,
        'sellerId': sellerId,
        'qty': qty,
        'price': price,
        'step': step,
      };

  factory OrderLine.fromJson(Map<String, dynamic> j) => OrderLine(
        bookId: j['bookId'] as String,
        title: j['title'] as String,
        sellerId: j['sellerId'] as String,
        qty: j['qty'] as int,
        price: j['price'] as int,
        step: j['step'] as int,
      );
}

class Order {
  final String id, userId, name, phone, addr, pay;
  final int at, total;
  final List<OrderLine> lines;
  bool cancelled;

  Order({
    required this.id,
    required this.userId,
    required this.name,
    required this.phone,
    required this.addr,
    required this.pay,
    required this.at,
    required this.total,
    required this.lines,
    this.cancelled = false,
  });

  /// The whole order is only as far along as its slowest line.
  int get step {
    var m = 3;
    for (final l in lines) {
      if (l.step < m) m = l.step;
    }
    return m;
  }

  bool get canCancel => !cancelled && lines.every((l) => l.step == 0);

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'name': name,
        'phone': phone,
        'addr': addr,
        'pay': pay,
        'at': at,
        'total': total,
        'cancelled': cancelled,
        'lines': lines.map((l) => l.toJson()).toList(),
      };

  factory Order.fromJson(Map<String, dynamic> j) => Order(
        id: j['id'] as String,
        userId: j['userId'] as String,
        name: j['name'] as String,
        phone: j['phone'] as String,
        addr: j['addr'] as String,
        pay: j['pay'] as String,
        at: j['at'] as int,
        total: j['total'] as int,
        cancelled: j['cancelled'] as bool,
        lines: (j['lines'] as List)
            .map((e) => OrderLine.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class Coupon {
  final String code;
  final int percent;
  bool active;
  Coupon({required this.code, required this.percent, this.active = true});

  Map<String, dynamic> toJson() =>
      {'code': code, 'percent': percent, 'active': active};

  factory Coupon.fromJson(Map<String, dynamic> j) => Coupon(
        code: j['code'] as String,
        percent: j['percent'] as int,
        active: j['active'] as bool,
      );
}

// ---------- Seed data (sample) ----------
List<AppUser> seedUsers() {
  final now = DateTime.now().millisecondsSinceEpoch;
  AppUser u(String id, String name, String phone, String pass, String role,
          {String shop = ''}) =>
      AppUser(
        id: id,
        name: name,
        phone: phone,
        passHash: hashPass(phone, pass),
        role: role,
        shop: shop,
        createdAt: now,
      );
  return [
    u('u_admin', 'অ্যাডমিন', '01700000000', 'admin123', 'admin'),
    u('s1', 'ডেমো বিক্রেতা', '01711111111', 'seller123', 'seller',
        shop: 'বইঘর স্টোর'),
    u('c1', 'ডেমো ক্রেতা', '01811111111', 'user123', 'customer'),
  ];
}

List<Coupon> seedCoupons() => [
      Coupon(code: 'BOI10', percent: 10),
      Coupon(code: 'WELCOME5', percent: 5),
    ];

List<Book> seedBooks() {
  Book nb(String id, String title, String author, String cat, int mrp,
          int off, int pal, int pop, String desc) =>
      Book(
        id: id,
        title: title,
        author: author,
        category: cat,
        sellerId: 's1',
        price: (mrp * (100 - off) / 100).round(),
        mrp: mrp,
        stock: 20,
        pal: pal,
        pop: pop,
        desc: desc,
      );
  Book ub(String id, String title, String author, String cat, int price,
          String cond, String city, int pal) =>
      Book(
        id: id,
        title: title,
        author: author,
        category: cat,
        sellerId: 's1',
        price: price,
        stock: 1,
        used: true,
        cond: cond,
        city: city,
        pal: pal,
        desc: '$cond অবস্থায় আছে। এলাকা: $city।',
      );
  return [
    nb('b1', 'লালসালু', 'সৈয়দ ওয়ালীউল্লাহ', 'উপন্যাস', 260, 20, 0, 12,
        'গ্রামে একটি ভুয়া মাজারকে ঘিরে গড়ে ওঠা ক্ষমতা আর কুসংস্কারের কাহিনি।'),
    nb('b2', 'পথের পাঁচালী', 'বিভূতিভূষণ বন্দ্যোপাধ্যায়', 'উপন্যাস', 320, 25, 1, 11,
        'অপু ও দুর্গার শৈশব আর গ্রামবাংলার জীবনের কাহিনি।'),
    nb('b3', 'দেবদাস', 'শরৎচন্দ্র চট্টোপাধ্যায়', 'উপন্যাস', 180, 20, 3, 7,
        'দেবদাস ও পার্বতীর অপূর্ণ ভালোবাসার বিখ্যাত উপন্যাস।'),
    nb('b4', 'হাজার বছর ধরে', 'জহির রায়হান', 'উপন্যাস', 300, 20, 5, 8,
        'গ্রামবাংলার মানুষের জীবন, সংগ্রাম আর টিকে থাকার গল্প।'),
    nb('b5', 'নন্দিত নরকে', 'হুমায়ূন আহমেদ', 'উপন্যাস', 240, 15, 4, 10,
        'হুমায়ূন আহমেদের প্রথম উপন্যাস, এক মধ্যবিত্ত পরিবারের গল্প।'),
    nb('b6', 'পদ্মা নদীর মাঝি', 'মানিক বন্দ্যোপাধ্যায়', 'উপন্যাস', 280, 20, 1, 6,
        'পদ্মাপারের জেলেদের জীবন নিয়ে লেখা মানিক বন্দ্যোপাধ্যায়ের উপন্যাস।'),
    nb('b7', 'গীতাঞ্জলি', 'রবীন্দ্রনাথ ঠাকুর', 'কবিতা', 220, 15, 7, 9,
        'রবীন্দ্রনাথ ঠাকুরের গান ও কবিতার সংকলন।'),
    nb('b8', 'অগ্নিবীণা', 'কাজী নজরুল ইসলাম', 'কবিতা', 200, 20, 2, 8,
        'নজরুলের প্রথম কাব্যগ্রন্থ, যেখানে আছে “বিদ্রোহী” কবিতা।'),
    nb('b9', 'একাত্তরের দিনগুলি', 'জাহানারা ইমাম', 'ইতিহাস', 350, 25, 0, 9,
        'মুক্তিযুদ্ধের সময়ের দিনলিপি আর স্মৃতি নিয়ে জাহানারা ইমামের লেখা।'),
    nb('b10', 'সেপিয়েন্স', 'ইউভাল নোয়া হারারি', 'ইতিহাস', 650, 30, 6, 10,
        'মানুষের ইতিহাস নিয়ে ইউভাল নোয়া হারারির বইয়ের বাংলা অনুবাদ।'),
    nb('b11', 'ঠাকুরমার ঝুলি', 'দক্ষিণারঞ্জন মিত্র মজুমদার', 'শিশুতোষ', 230, 20, 3, 7,
        'বাংলার রূপকথার গল্পের সংকলন, ছোটদের জন্য।'),
    nb('b12', 'আটমিক হ্যাবিটস', 'জেমস ক্লিয়ার', 'আত্মউন্নয়ন', 480, 30, 4, 11,
        'ছোট ছোট অভ্যাস গড়ে জীবন বদলানোর পদ্ধতি নিয়ে বইয়ের বাংলা অনুবাদ।'),
    ub('u1', 'লালসালু', 'সৈয়দ ওয়ালীউল্লাহ', 'উপন্যাস', 140, 'ভালো', 'ঢাকা', 2),
    ub('u2', 'পথের পাঁচালী', 'বিভূতিভূষণ বন্দ্যোপাধ্যায়', 'উপন্যাস', 170, 'নতুনের মতো', 'চট্টগ্রাম', 6),
    ub('u3', 'আটমিক হ্যাবিটস', 'জেমস ক্লিয়ার', 'আত্মউন্নয়ন', 250, 'মোটামুটি', 'সিলেট', 0),
    ub('u4', 'অগ্নিবীণা', 'কাজী নজরুল ইসলাম', 'কবিতা', 90, 'ভালো', 'রাজশাহী', 3),
  ];
}
