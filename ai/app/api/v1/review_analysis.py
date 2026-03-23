from fastapi import APIRouter

from app.schemas.review_analysis import BatchAnalyzeRequest, BatchAnalyzeResponse
from app.services.review_analysis_service import ReviewAnalysisService


router = APIRouter()


@router.post(
    "/analyze",
    response_model=BatchAnalyzeResponse,
    response_model_exclude_none=True,
)
def analyze_reviews(request: BatchAnalyzeRequest) -> BatchAnalyzeResponse:
    # 리뷰 분석 배치 실행 엔드포인트
    service = ReviewAnalysisService()
    return service.run_batch(request)
