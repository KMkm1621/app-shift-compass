// heroes/motifs/finance.js and finance-2.js: the finance scenes as CustomPainters (PORTING.md, the scene recipe).
// One file per scene under heroes/finance/, registered below as kAuMotifs['<motif id>'].
import '../engine/hero.dart';
import 'finance/candles.dart';
import 'finance/envelopes.dart';
import 'finance/invoice.dart';
import 'finance/lighthouse.dart';
import 'finance/sendhome.dart';
import 'finance/tap.dart';

export 'finance/candles.dart';
export 'finance/envelopes.dart';
export 'finance/invoice.dart';
export 'finance/lighthouse.dart';
export 'finance/sendhome.dart';
export 'finance/tap.dart';

void registerFinanceScenes() {
  kAuMotifs['finance-envelopes'] = const FinanceEnvelopesHero();
  kAuMotifs['finance-sendhome'] = const FinanceSendHomeHero();
  kAuMotifs['finance-lighthouse'] = const FinanceLighthouseHero();
  kAuMotifs['finance-candles'] = const FinanceCandlesHero();
  kAuMotifs['finance-tap'] = const FinanceTapHero();
  kAuMotifs['finance-invoice'] = const FinanceInvoiceHero();
}
