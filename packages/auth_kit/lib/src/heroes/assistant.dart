// heroes/motifs/assistant.js and assistant-2.js: the assistant scenes as CustomPainters (PORTING.md, the scene recipe).
// One hero class per scene under heroes/assistant/, each registered below as kAuMotifs['<motif id>'].
import '../engine/hero.dart';
import 'assistant/draft.dart';
import 'assistant/errands.dart';
import 'assistant/merge.dart';
import 'assistant/minutes.dart';
import 'assistant/sources.dart';
import 'assistant/voice.dart';

void registerAssistantScenes() {
  kAuMotifs['assistant-sources'] = const AssistantSourcesHero();
  kAuMotifs['assistant-draft'] = const AssistantDraftHero();
  kAuMotifs['assistant-voice'] = const AssistantVoiceHero();
  kAuMotifs['assistant-minutes'] = const AssistantMinutesHero();
  kAuMotifs['assistant-errands'] = const AssistantErrandsHero();
  kAuMotifs['assistant-merge'] = const AssistantMergeHero();
}
