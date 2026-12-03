// heroes/motifs/jobs.js and jobs-2.js: the jobs scenes as CustomPainters (PORTING.md, the scene recipe).
// One file per scene under heroes/jobs/ (auto/kit.dart: the shared helpers; jobs/jkit.dart: this
// category's own), each registered below as kAuMotifs['<motif id>'].
import '../engine/hero.dart';
import 'jobs/badge.dart';
import 'jobs/invoice.dart';
import 'jobs/orgchart.dart';
import 'jobs/panel.dart';
import 'jobs/pipeline.dart';
import 'jobs/punch.dart';

void registerJobsScenes() {
  kAuMotifs['jobs-badge'] = const JobsBadgeHero();
  kAuMotifs['jobs-pipeline'] = const JobsPipelineHero();
  kAuMotifs['jobs-invoice'] = const JobsInvoiceHero();
  kAuMotifs['jobs-orgchart'] = const JobsOrgchartHero();
  kAuMotifs['jobs-panel'] = const JobsPanelHero();
  kAuMotifs['jobs-punch'] = const JobsPunchHero();
}
