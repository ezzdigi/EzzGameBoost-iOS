# EzzGameBoost iOS

نسخه مستقل iOS برنامه EzzGameBoost. این مخزن از پروژه Android جداست و هیچ فایلی در مخزن `EzzBoostGame` تغییر نمی‌دهد.

## آنچه اکنون پیاده‌سازی شده
- رابط SwiftUI با تم تیره، نارنجی و خاکستری و تب‌های خانه، سرور گیمینگ، DNS، اشتراک پرو و آمار
- ورود حساب اشتراک با API موجود `https://ezzgame.ir/ezzsub/api.php`
- ذخیره امن توکن نشست و شناسه دستگاه در Keychain
- دریافت وضعیت اشتراک و دریافت فهرست کانفیگ‌های WireGuard از API
- دریافت فهرست عمومی DNS از `public-dns.info` و فیلتر اولیه بر اساس reliability
- اندازه‌گیری زمان برقراری TCP روی پورت HTTPS برای دامنه واردشده
- اعتبارسنجی اولیه فایل WireGuard بدون نمایش یا ثبت کلیدهای محرمانه
- گردش‌کار ساخت unsigned برای iOS Simulator در GitHub Actions

## مواردی که هنوز عملیاتی نیستند
- اتصال واقعی WireGuard / AmneziaWG: نیازمند Packet Tunnel Extension، موتور سازگار با iOS، entitlement مربوط به Network Extension و امضای معتبر است.
- اتصال واقعی Xray/V2Ray: نیازمند پورت و ادغام موتور سازگار با iOS و آزمون جداگانه است.
- تغییر DNS دستگاه: در iOS باید از مسیر مجاز Network Extension پیاده شود؛ دریافت فهرست DNS به معنی اعمال DNS نیست.
- تست پینگ ICMP و speed test کامل: آزمون فعلی زمان برقراری TCP/HTTPS است، نه پینگ ICMP یا تست سرعت دانلود/آپلود.
- همگام‌سازی و نمایش کامل همه دسته‌بندی‌های Gaming / EzzViP و کانفیگ‌های V2Ray هنوز کامل نشده است.
- تست نهایی روی iPhone واقعی و انتشار IPA امضاشده انجام نشده است.

## ساخت ابری
GitHub Actions روی macOS پروژه Xcode را با XcodeGen می‌سازد و خروجی شبیه‌ساز را به‌صورت Artifact منتشر می‌کند. این Artifact برای نصب مستقیم روی iPhone نیست.

## نیازمندی انتشار روی iPhone
برای ساخت و نصب نسخه امضاشده، باید Apple Developer provisioning و entitlementهای تأییدشده برای Network Extension تنظیم شوند. داشتن GitHub Actions به‌تنهایی این مجوزها را ایجاد نمی‌کند.

## امنیت
- کانفیگ‌ها و کلیدهای خصوصی WireGuard را داخل مخزن عمومی commit نکنید.
- توکن اشتراک در Keychain ذخیره می‌شود.
- هیچ رمز عبور یا کلید خصوصی در فایل‌های نمونه قرار داده نشده است.
