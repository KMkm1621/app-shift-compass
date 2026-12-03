// heroes/motifs/events.js and events-2.js: the events scenes as CustomPainters (PORTING.md, the scene recipe).
// One file per scene under heroes/events/, each registered below as kAuMotifs['<motif id>'].
import '../engine/hero.dart';
import 'events/counter.dart';
import 'events/mainstage.dart';
import 'events/neon.dart';
import 'events/rope.dart';
import 'events/seats.dart';
import 'events/table.dart';

void registerEventsScenes() {
  kAuMotifs['events-seats'] = const EventsSeatsHero();
  kAuMotifs['events-neon'] = const EventsNeonHero();
  kAuMotifs['events-mainstage'] = const EventsMainstageHero();
  kAuMotifs['events-table'] = const EventsTableHero();
  kAuMotifs['events-counter'] = const EventsCounterHero();
  kAuMotifs['events-rope'] = const EventsRopeHero();
}
