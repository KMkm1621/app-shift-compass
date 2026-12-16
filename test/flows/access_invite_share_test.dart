import 'package:bitte_genau_diese_zusammensetzun/providers/access_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('invite share instructions tell colleague to use Einladung then Anmelden', () {
    final ticket = InviteTicket(
      token: 'SZ-MIT-MAX-MUELLER',
      role: AccessRole.mitarbeiter,
      personName: 'Max Mueller',
      createdAt: DateTime.utc(2026, 3, 6),
    );
    expect(ticket.shareInstructions, contains('SZ-MIT-MAX-MUELLER'));
    expect(ticket.shareInstructions, contains('Tab „Einladung“'));
    expect(ticket.shareInstructions, contains('Tab „Anmelden“'));
    expect(normalizeInviteCode('sz entwicklung'), kDeveloperInvite);
  });
}
