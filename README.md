# বইঘর (Boighor) — Flutter

বাংলা বই কেনাবেচার মোবাইল অ্যাপ। Dart + Flutter (Material 3)। তিন ধরনের ব্যবহারকারী: ক্রেতা, বিক্রেতা, অ্যাডমিন।

## Features

**সবার জন্য**
- মোবাইল নম্বর ও পাসওয়ার্ড দিয়ে লগইন/রেজিস্ট্রেশন (পাসওয়ার্ড hash করে রাখা হয়)
- লাইট / ডার্ক / সিস্টেম থিম
- সব ডেটা ফোনে জমা থাকে (অ্যাপ বন্ধ করে খুললেও থাকে)

**ক্রেতা**
- বই/লেখক সার্চ, ক্যাটাগরি, সাজানো, ব্যবহৃত বই
- বইয়ের বিস্তারিত, স্টক দেখা, রেটিং
- উইশলিস্ট, কার্ট, কুপন, ডেলিভারি চার্জ
- চেকআউট (যাচাই সহ), অর্ডার ইতিহাস, ৪ ধাপের ট্র্যাকিং, অর্ডার বাতিল

**বিক্রেতা** (অ্যাডমিনের অনুমোদন লাগে)
- ড্যাশবোর্ড: মোট বিক্রি, বিক্রি হওয়া বই, নতুন অর্ডার, স্টক কম
- বই যোগ/সম্পাদনা/মোছা, স্টক ও দাম
- নিজের বইয়ের অর্ডার দেখা ও ধাপ এগিয়ে দেওয়া (প্যাকেজিং, কুরিয়ার, পৌঁছেছে)

**অ্যাডমিন**
- ড্যাশবোর্ড ও পরিসংখ্যান
- বিক্রেতা অনুমোদন, ব্যবহারকারী বন্ধ/চালু
- সব বই ও সব অর্ডার দেখা, বই মোছা, অর্ডার ধাপ বদলানো
- কুপন যোগ/বন্ধ/মোছা
- ডেমো ডেটা রিসেট

বই, দাম ও ব্যবহারকারী নমুনা তথ্য। আসল পেমেন্ট বা ডেলিভারি নেই। কোনো সার্ভার নেই, তাই সব অ্যাকাউন্ট একই ফোনে থাকে।

## Run
`RUN_IN_VSCODE.md` file-e shob step ache (VS Code, APK, GitHub diye APK).

## Files
- `lib/main.dart`  app, theme, login-er por role onujayi screen (`Root`), 3 ta navigation
- `lib/data.dart`  Book, AppUser, Order, Coupon model, sample data, Bangla helpers
- `lib/state.dart` AppState: login, cart, order, stock, seller/admin kaj, phone-e save
- `lib/auth.dart`  login ar register screen
- `lib/widgets.dart` BookCard, detail sheet, checkout, OrderCard, tracker, profile
- `lib/customer_pages.dart` Home, Wishlist, Cart, Orders, Account
- `lib/seller_pages.dart` Dashboard, My books (form), Orders, Profile, approval-wait screen
- `lib/admin_pages.dart` Dashboard, Users, Books, Orders, Coupons
- `.github/workflows/build_apk.yml` GitHub-e APK build
