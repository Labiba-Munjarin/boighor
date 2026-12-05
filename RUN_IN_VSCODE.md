# বইঘর: কীভাবে চালাবেন ও ফোনে ইনস্টল করবেন

> আমি (Claude) ei code ekhane compile/run korte pari ni, karon session-e Flutter SDK ar internet nei.
> Tai prothombar chalale chhoto error ashte pare. Error ashle terminal-er lekha copy kore amake pathan.

## ডেমো অ্যাকাউন্ট (login screen-e chap dilei boshe jabe)
| ভূমিকা | মোবাইল | পাসওয়ার্ড |
|---|---|---|
| ক্রেতা | 01811111111 | user123 |
| বিক্রেতা | 01711111111 | seller123 |
| অ্যাডমিন | 01700000000 | admin123 |

---

## পথ ১: PC-te Flutter diye (VS Code)

### এক বারের setup
1. Flutter SDK install: https://docs.flutter.dev/get-started/install
2. Terminal-e `flutter doctor` chalan. "X" chinho thakle shegulo thik korun (Android toolchain).
3. VS Code-e **Flutter** extension install korun (Dart sathe ashe).

### project kholа
1. Terminal: `flutter create boighor`
2. Ei zip-er `lib/` folder ar `pubspec.yaml` diye `boighor/` folder-er jinish **replace** korun.
3. VS Code → File → Open Folder → `boighor`
4. Terminal: `flutter pub get`

### chalano
- **Phone (USB):** Phone-e Developer options → USB debugging on. PC-te USB diye lagan. VS Code-er niche-dane device select kore **F5**.
- **Emulator:** Android Studio → Device Manager → emulator chalu kore F5.
- **Chrome (jhotpot dekhar jonno):** device hishebe Chrome select kore F5.

### APK banano (sir-er phone-e install korar jonno)
```
flutter build apk --release
```
File: `build/app/outputs/flutter-apk/app-release.apk`
Eta phone-e pathan (WhatsApp/Drive/USB), phone-e kholen, "Install unknown apps" allow korun, install.

App-er naam "বইঘর" dekhate `android/app/src/main/AndroidManifest.xml`-e `android:label="boighor"` ke `android:label="বইঘর"` korun.

---

## পথ ২: PC-te Flutter chhara, GitHub diye APK (shohoj)
Ei zip-e `.github/workflows/build_apk.yml` ache. Eta GitHub-er server-e APK baniye dey.
1. github.com-e free account, notun repository banan.
2. Zip-er shob file (`lib/`, `pubspec.yaml`, `.github/` shoho) oi repository-te upload korun.
3. Repository-r **Actions** tab → **Build APK** → **Run workflow**.
4. 5-10 minute pore workflow-er niche **Artifacts** theke `boighor-apk` download korun, vitore `app-release.apk`.
5. APK phone-e pathiye install korun.

(Ei workflow ami chalaye dekhte pari ni. Fail korle Actions-er error log amake pathan.)

---

## sir-ke dekhanor flow (3 minute)
1. **ক্রেতা** hishebe login → boi khujun → cart-e dan → coupon `BOI10` → order korun → **অর্ডার** tab-e history dekhun.
2. Logout → **বিক্রেতা** login → **অর্ডার** tab-e notun order → "→ প্যাকেজিং" chape status bodlan → **আমার বই** theke notun boi/stock add korun.
3. Logout → **অ্যাডমিন** login → dashboard, user block/approve, shob order, coupon.
4. Abar ক্রেতা login → order tracker-e notun status.

Shob data phone-e save thake, app bondho kore abar khulleo order history thakbe.
