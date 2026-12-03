// heroes/motifs/news.js and news-2.js: the news scenes as CustomPainters (PORTING.md, the scene recipe).
// One file per scene under heroes/news/, registered below as kAuMotifs['<motif id>'].
import '../engine/hero.dart';
import 'news/briefing.dart';
import 'news/doorstep.dart';
import 'news/fulltime.dart';
import 'news/roller.dart';
import 'news/spread.dart';
import 'news/ticker.dart';

void registerNewsScenes() {
  kAuMotifs['news-doorstep'] = const NewsDoorstepHero();
  kAuMotifs['news-roller'] = const NewsRollerHero();
  kAuMotifs['news-ticker'] = const NewsTickerHero();
  kAuMotifs['news-fulltime'] = const NewsFulltimeHero();
  kAuMotifs['news-briefing'] = const NewsBriefingHero();
  kAuMotifs['news-spread'] = const NewsSpreadHero();
}
