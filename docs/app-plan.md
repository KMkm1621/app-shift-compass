# SchichtZeit — App plan

Factory shift companion: clock in, see today’s hours, open machines, faults and reports from one dark night-floor desk.

## Design direction

| Key | Value |
| --- | --- |
| Concept | Night-floor shift desk: dark navy ground, galaxy wash, tinted action tiles — stamp today’s hours with one tap |
| Palette | Deep navy ground (#111D2C), translucent slate panels (#152337), electric blue (#2582F5), soft ink (#F4F6F9), muted steel (#98A7BC); early green / late cyan / night pink for shift accents |
| Type | Figtree — bold wordmark and titles, clear body for gloves-on reading |
| Layout | nav: tabs · cards: tinted · header: logo-bar |
| Navigation | 5 bottom tabs with animated top indicator: Home · Zeit · Maschinen · Berichte · Mehr |
| Motion | Technical, snappy; content slides in from the end; pages fade |
| Motion style | fgm-0195 Kernel Thread (technical) |
| Signature move | Live clock stamp — ring fills while the shift runs; primary CTA punches into Zeiterfassung |
| Continuity | Galaxy + stars shell, logo bar, tinted panels and accent icon boxes travel every screen |
| Art | Soft factory photos on machine and line cards; icon boxes for tools; no stock marketing posters |


## Reference map

| # | Image | Screen | Route | Bottom tab? |
| --- | --- | --- | --- | --- |
| 1 | mx5d6kbs-IMG_1148.png | Home | `/` | Yes — Home |
| 2 | mx5d6l5j-IMG_1149.jpeg | Home (full dashboard) | `/` | Yes — Home |
| 3 | mx5d6lff-IMG_1150.jpeg | Zeiterfassung | `/zeit` | Yes — Zeit |
| 4 | mx5d6ljr-IMG_1151.jpeg | Maschinen | `/maschinen` | Yes — Maschinen |
| 5 | mx5d6lm2-IMG_1152.jpeg | Wochenbericht / Berichte | `/berichte` | Yes — Berichte |
| 6 | mx5d6lop-IMG_1153.png | Mehr / Einstellungen (unten) | `/einstellungen` | Yes — Mehr |
| 7 | mx5d6m01-IMG_1154.png | Mehr — Zuschläge (Scroll) | `/einstellungen` | Yes — Mehr |
| 8 | mx5d6m3d-IMG_1155.png | Mehr — Zuschläge (Scroll) | `/einstellungen` | Yes — Mehr |
| 9 | mx5d6mdx-IMG_1156.png | Mehr — Zuschläge (Scroll) | `/einstellungen` | Yes — Mehr |
| 10 | mx5d6mk9-IMG_1157.png | Mehr — Zuschläge (Scroll) | `/einstellungen` | Yes — Mehr |
| 11 | mx5d6nkv-IMG_1158.png | Mehr — Einstellungen (oben) | `/einstellungen` | Yes — Mehr |
| 12 | mx5d6not-IMG_1144.jpeg | Splash / Logo | launch splash | No |

## Screens

| Screen | Skeleton | Status |
| --- | --- | --- |
| Home | H8 Action tiles + time status hero | Matched to refs 1–2 |
| Zeiterfassung | Digital timer + Zuschlag rows | Matched to ref 3 |
| Maschinen | Empty state + add machine | Matched to ref 4 |
| Berichte | Wochenbericht DIN A6 + PDF actions | Matched to ref 5 |
| Mehr | Einstellungen: Zuschläge, Schichtzeiten, Weltraum | Matched to refs 6–11 |
| Splash | Factory mark + SchichtZeit on galaxy | Matched to ref 12 |
| Schichtplan | H5 Agenda day strip + slots | Built (tile route; no ref frame) |
| Störung melden | F1 Form flow | Built (tile route; no ref frame) |
| Linienübersicht | L2 Grid of line cards | Built (tile route; no ref frame) |
| Statistik | H1 Metric hero + week bars | Built (tile route; no ref frame) |
| Nachrichten | H9 Inbox rows | Built (tile route; no ref frame) |
| Leitung | L1 Open faults queue | Built (tile route; no ref frame) |
| Entwickler | L1 Tool rows (demo diagnostics) | Built (tile route; no ref frame) |
| Krankmeldung | F1 Form + attachment upload | Built |
