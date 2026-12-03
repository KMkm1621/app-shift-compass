// heroes/motifs/music.js and music-2.js: the music scenes as CustomPainters (PORTING.md, the scene recipe).
// One file per scene under music/, registered below as kAuMotifs['<motif id>'].
import '../engine/hero.dart';
import 'music/decks.dart';
import 'music/pads.dart';
import 'music/phones.dart';
import 'music/pitch.dart';
import 'music/radio.dart';
import 'music/vinyl.dart';

void registerMusicScenes() {
  kAuMotifs['music-radio'] = const MusicRadioHero();
  kAuMotifs['music-pads'] = const MusicPadsHero();
  kAuMotifs['music-phones'] = const MusicPhonesHero();
  kAuMotifs['music-pitch'] = const MusicPitchHero();
  kAuMotifs['music-decks'] = const MusicDecksHero();
  kAuMotifs['music-vinyl'] = const MusicVinylHero();
}
