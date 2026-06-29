import 'package:private_email_agent/ai/domain/ai_models.dart';
import 'package:private_email_agent/core/domain/domain.dart';

abstract interface class AiAnalyzer {
  Future<DomainResult<TriageResult>> triage(TriageRequest request);

  Future<DomainResult<ThreadAnalysisResult>> analyzeThread(
    ThreadAnalysisRequest request,
  );

  Future<DomainResult<DraftResult>> prepareDraft(DraftRequest request);

  Future<DomainResult<DraftResult>> transformDraft(
    DraftTransformRequest request,
  );
}
