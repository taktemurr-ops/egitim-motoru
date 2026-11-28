// Bağımsız QA test vektörleri (28.11.2026). Beklenen değerler resmî
// kaynaklardan (Diyanet vakitleri ve dini günler takvimi) alındı.
import 'package:egitim_motoru/egitim_motoru.dart';
import 'package:egitim_motoru/src/fold.dart';
import 'package:flutter_test/flutter_test.dart';

String _hm(DateTime? d) => d == null ? '--' : '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
int _min(String s) => int.parse(s.substring(0, 2)) * 60 + int.parse(s.substring(3));

void main() {
  test('namaz vakitleri: Diyanet 28.11.2026 (Ankara, İzmir, Erzurum; ±1 dk)', () {
    // Kaynak: Diyanet vakitleri (haberturk.com/namaz-vakitleri, 28.11.2026).
    final cases = {
      (39.93, 32.86): '06:12 07:41 12:41 15:10 17:32 18:56',
      (38.42, 27.14): '06:33 07:59 13:04 15:37 17:59 19:20',
      (39.90, 41.27): '05:38 07:07 12:08 14:37 16:59 18:22',
    };
    for (final e in cases.entries) {
      final d = prayerTimes(DateTime(2026, 11, 28), e.key.$1, e.key.$2, 3, methodById('diyanet'));
      final want = e.value.split(' ');
      for (var i = 0; i < 6; i++) {
        expect((_min(_hm(d.times[i])) - _min(want[i])).abs(), lessThanOrEqualTo(1), reason: '${e.key} vakit $i: ${_hm(d.times[i])} ≠ ${want[i]}');
      }
    }
  });

  test('Hicri ay başları: 28 resmî Diyanet tarihi (2022–2027)', () {
    // (miladi ilk gün, hicri yıl, ay)
    const starts = [
      (2022, 4, 2, 1443, 9), (2022, 5, 2, 1443, 10), (2022, 6, 30, 1443, 12), (2022, 7, 30, 1444, 1),
      (2023, 3, 23, 1444, 9), (2023, 4, 21, 1444, 10), (2023, 6, 19, 1444, 12), (2023, 7, 19, 1445, 1),
      (2024, 3, 11, 1445, 9), (2024, 4, 10, 1445, 10), (2024, 6, 7, 1445, 12), (2024, 7, 7, 1446, 1),
      (2025, 3, 1, 1446, 9), (2025, 3, 30, 1446, 10), (2025, 5, 28, 1446, 12), (2025, 6, 26, 1447, 1),
      (2025, 8, 24, 1447, 3), (2026, 2, 19, 1447, 9), (2026, 3, 20, 1447, 10), (2026, 5, 18, 1447, 12),
      (2026, 6, 16, 1448, 1), (2026, 12, 10, 1448, 7), (2027, 2, 8, 1448, 9), (2027, 3, 9, 1448, 10),
      (2027, 5, 7, 1448, 12), (2027, 6, 6, 1449, 1), (2027, 8, 3, 1449, 3), (2027, 11, 29, 1449, 7),
    ];
    for (final (y, m, d, hy, hm) in starts) {
      expect(toHijri(DateTime(y, m, d)), (hy, hm, 1), reason: '$y-$m-$d');
      expect(fromHijri(hy, hm, 1), DateTime(y, m, d), reason: '$hy/$hm');
    }
  });

  test('dini günler 2027: Diyanet takvimi', () {
    // Kaynak: Diyanet 2027 dini günler takvimi (milligazete.com.tr, 2026).
    final up = <String, DateTime>{};
    for (final (h, d) in upcomingHolyDays(DateTime(2026, 11, 28), count: 14)) {
      up.putIfAbsent(h.name.first, () => d);
    }
    expect(up['Regaib Kandili'], DateTime(2026, 12, 10));
    expect(up['Ramazan Başlangıcı'], DateTime(2027, 2, 8));
    expect(up['Kadir Gecesi'], DateTime(2027, 3, 5));
    expect(up['Ramazan Bayramı'], DateTime(2027, 3, 9));
    expect(up['Arefe'], DateTime(2027, 5, 15));
    expect(up['Kurban Bayramı'], DateTime(2027, 5, 16));
    expect(up['Hicri Yılbaşı'], DateTime(2027, 6, 6));
    expect(up['Aşure Günü'], DateTime(2027, 6, 15));
    expect(up['Mevlid Kandili'], DateTime(2027, 8, 13));
  });

  test('Hicri gidiş-dönüş 1440–1460, ay 29/30 gün', () {
    for (var y = 1440; y < 1460; y++) {
      for (var m = 1; m <= 12; m++) {
        final l = hijriMonthLength(y, m);
        expect(l, inInclusiveRange(29, 30));
        for (final d in [1, l]) {
          expect(toHijri(fromHijri(y, m, d)), (y, m, d));
        }
      }
    }
  });

  test('kıble açıları (büyük daire)', () {
    expect(qiblaBearing(40.71, -74.01), closeTo(58.48, 0.1)); // New York
    expect(qiblaBearing(-6.21, 106.85), closeTo(295.15, 0.1)); // Cakarta
    expect(qiblaBearing(39.93, 32.86), closeTo(160.17, 0.1)); // Ankara
  });

  test('Türkçe alfabetik sıralama', () {
    final l = ['Zimbabve', 'Çin', 'İran', 'Irak', 'Özbekistan', 'Ürdün', 'Cezayir', 'Şili', 'Sudan', 'Almanya'];
    l.sort((a, b) => compareText(a, b, 'tr'));
    expect(l, ['Almanya', 'Cezayir', 'Çin', 'Irak', 'İran', 'Özbekistan', 'Sudan', 'Şili', 'Ürdün', 'Zimbabve']);
    final f = ['Égypte', 'Espagne', 'Allemagne', 'Zambie'];
    f.sort((a, b) => compareText(a, b, 'fr'));
    expect(f, ['Allemagne', 'Égypte', 'Espagne', 'Zambie']);
  });

  test('alışveriş listesi: İncir = incir, Türkçe sıra, yedek gidiş-dönüş', () {
    final sum = aggregate([
      (const Ingredient('İncir', 2, 'adet'), 1.0),
      (const Ingredient('incir', 3, 'adet'), 1.0),
      (const Ingredient('Zeytin', 100, 'g'), 1.0),
      (const Ingredient('Çay', 50, 'g'), 1.0),
      (const Ingredient('Un', 100, 'g'), 1.0),
    ]);
    expect(sum.map((e) => e.name).toList(), ['Çay', 'İncir', 'Un', 'Zeytin']);
    expect(sum[1].qty, 5);
    final r = Recipe('1', 'Şakşuka', 2, const [Ingredient('patlıcan', 2, 'adet')], const ['Kızart'], const ['sebze']);
    final back = importRecipes(exportRecipes([r]));
    expect(back.single.title, 'Şakşuka');
    expect(back.single.ingredients.single.name, 'patlıcan');
    expect(() => importRecipes('bozuk'), throwsFormatException);
  });

  test('kutup bölgesi: "—" yerine en yakın enlem yöntemiyle sıralı vakitler', () {
    for (final (date, lat, lng, tz) in [
      (DateTime(2026, 6, 21), 69.65, 18.96, 2.0), // Tromsø, gece yarısı güneşi
      (DateTime(2026, 12, 21), 69.65, 18.96, 1.0), // Tromsø, kutup gecesi
      (DateTime(2026, 12, 21), 78.22, 15.65, 1.0), // Svalbard
      (DateTime(2026, 6, 21), -75.0, 0.0, 0.0), // Antarktika
    ]) {
      final d = prayerTimes(date, lat, lng, tz, methodById('diyanet'));
      expect(d.approximated, isTrue, reason: '$lat');
      expect(d.nearestLat!.abs(), lessThan(lat.abs()));
      expect(d.nearestLat!.sign, lat.sign);
      for (var i = 0; i < 6; i++) {
        expect(d.times[i], isNotNull);
        expect(d.times[i]!.day, date.day);
        if (i > 0) expect(d.times[i]!.isAfter(d.times[i - 1]!), isTrue, reason: '$lat vakit $i');
      }
    }
    // Normal enlemde yöntem devreye girmez.
    expect(prayerTimes(DateTime(2026, 6, 21), 41.01, 28.98, 3, methodById('diyanet')).approximated, isFalse);
  });
}
