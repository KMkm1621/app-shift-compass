import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bitte_genau_diese_zusammensetzun/providers/schicht_provider.dart';
import 'package:bitte_genau_diese_zusammensetzun/providers/settings_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('monday 30.11 nachtrag 11:00-17:00 is stored', () async {
    SharedPreferences.setMockInitialValues({});
    final a = TimeClockNotifier();
    await Future<void>.delayed(const Duration(milliseconds: 120));

    final err = a.addManualRange('11:00', '17:00', dayRaw: '30.11.2026');
    expect(err, isNull);
    expect(
      a.state.stamps.any(
        (s) => s.day.contains('30.11.2026') && s.time == '11:00',
      ),
      isTrue,
    );
    expect(
      a.state.stamps.any(
        (s) => s.day.contains('30.11.2026') && s.time == '17:00',
      ),
      isTrue,
    );

    await Future<void>.delayed(const Duration(milliseconds: 40));
    final b = TimeClockNotifier();
    await Future<void>.delayed(const Duration(milliseconds: 120));
    expect(
      b.state.stamps.any((s) => s.day.contains('30.11.2026')),
      isTrue,
    );
  });

  test('week summary sums monday nachtrag into week total', () async {
    SharedPreferences.setMockInitialValues({
      'schichtzeit_nachtrag_2026_11_30_v1': true,
      'schichtzeit_nachtrag_2026_12_06_v4': true,
    });
    final a = TimeClockNotifier();
    await Future<void>.delayed(const Duration(milliseconds: 120));

    final err = a.addManualRange('11:00', '17:00', dayRaw: '30.11.2026');
    expect(err, isNull);

    final weekNow = DateTime(2026, 11, 30); // Monday
    final days = a.state.weekDayBreakdown(now: weekNow);
    expect(days.length, 7);
    expect(days.first.label.startsWith('Mo'), isTrue);
    expect(days.first.hours, const Duration(hours: 6));
    expect(a.state.weekTotal(now: weekNow), const Duration(hours: 6));
    expect(a.state.weekTotalLabel(now: weekNow), '6:00 h');
  });

  test('removeRange drops entry and unpaired list stays clean', () async {
    SharedPreferences.setMockInitialValues({
      'schichtzeit_nachtrag_2026_11_30_v1': true,
      'schichtzeit_nachtrag_2026_12_06_v4': true,
    });
    final a = TimeClockNotifier();
    await Future<void>.delayed(const Duration(milliseconds: 120));

    final err = a.addManualRange('08:00', '12:00', dayRaw: '05.12.2026');
    expect(err, isNull);
    expect(a.state.loggedRanges.length, 1);
    expect(a.state.unpairedStamps, isEmpty);

    final r = a.state.loggedRanges.first;
    a.removeRange(day: r.day, from: r.from, to: r.to, span: r.span);
    expect(a.state.loggedRanges, isEmpty);
    expect(a.state.stamps.where((s) => s.time == '08:00'), isEmpty);
  });

  test('sunday 6.12.2026 nachtrag appears in week with surcharge euro', () async {
    SharedPreferences.setMockInitialValues({
      'schichtzeit_nachtrag_2026_11_30_v1': true,
    });
    final a = TimeClockNotifier();
    await Future<void>.delayed(const Duration(milliseconds: 160));

    expect(
      a.state.stamps.any(
        (s) => s.day.contains('06.12.2026') && s.time == '18:00' && s.isCome,
      ),
      isTrue,
    );
    expect(
      a.state.stamps.any(
        (s) => s.day.contains('06.12.2026') && s.time == '11:00',
      ),
      isFalse,
    );
    final weekNow = DateTime(2026, 12, 6); // Sunday
    final days = a.state.weekDayBreakdown(now: weekNow);
    expect(days.last.label.startsWith('So'), isTrue);
    // nur 18–00 (6h)
    expect(days.last.hours, const Duration(hours: 6));

    const settings = AppSettingsState(
      hourlyWage: 20,
      nightPercent: 25,
      nightFrom: '18:00',
      nightTo: '06:00',
      overtimePercent: 0,
      targetDayHours: 8,
      extraRules: kStatutorySurchargeRules,
    );
    final euro = settings.surchargeEuroForDay(
      day: DateTime(2026, 12, 6),
      ranges: a.state.loggedRanges,
      parseDay: TimeClockNotifier.parseDayPublic,
      now: weekNow,
    );
    // Abend: 6h * 20 * 105% * (1-18,3%)
    final eveningNet = 6 * 20 * 1.05 * (1 - 0.183);
    expect(euro, closeTo(eveningNet, 0.2));
  });

  test('surcharge euro for overnight span uses night percent', () {
    const settings = AppSettingsState(
      nightFrom: '22:00',
      nightTo: '06:00',
      nightPercent: 25,
      hourlyWage: 20,
      targetDayHours: 8,
      overtimePercent: 0,
      extraRules: [],
    );
    // 20:00–02:00 → 4h night (22–02)
    final euro = settings.surchargeEuroForSpan(
      day: DateTime(2026, 12, 5),
      from: '20:00',
      span: const Duration(hours: 6),
    );
    expect(euro, closeTo(20.0, 0.01)); // 4h * 20€ * 25%
    expect(formatSurchargeEuro(euro), '20,00 €');
  });

  test('Sunday 6.12.2026 uses tariff 80% Sunday day surcharge', () {
    const settings = AppSettingsState(
      hourlyWage: 20,
      nightPercent: 25,
      nightFrom: '18:00',
      nightTo: '06:00',
      overtimePercent: 0,
      targetDayHours: 8,
      extraRules: kStatutorySurchargeRules,
    );
    // So 6.12.2026 10:00–14:00 → 4h * 20€ * 80% = 64€ brutto,
    // Steuerabzug 13,1 % → 55,616 €
    final sunday = DateTime(2026, 12, 6);
    expect(sunday.weekday, DateTime.sunday);
    final euro = settings.surchargeEuroForSpan(
      day: sunday,
      from: '10:00',
      span: const Duration(hours: 4),
    );
    expect(euro, closeTo(64.0 * (1 - 0.131), 0.05));
  });
}
