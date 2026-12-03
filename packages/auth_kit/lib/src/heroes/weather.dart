// heroes/motifs/weather.js and weather-2.js: the weather scenes as CustomPainters (PORTING.md, the scene recipe).
// One file per scene under heroes/weather/, registered below as kAuMotifs['<motif id>'].
import '../engine/hero.dart';
import 'weather/air.dart';
import 'weather/moon.dart';
import 'weather/radar.dart';
import 'weather/snow.dart';
import 'weather/swell.dart';
import 'weather/windsock.dart';

void registerWeatherScenes() {
  kAuMotifs['weather-radar'] = const WeatherRadarHero();
  kAuMotifs['weather-snow'] = const WeatherSnowHero();
  kAuMotifs['weather-air'] = const WeatherAirHero();
  kAuMotifs['weather-swell'] = const WeatherSwellHero();
  kAuMotifs['weather-moon'] = const WeatherMoonHero();
  kAuMotifs['weather-windsock'] = const WeatherWindsockHero();
}
