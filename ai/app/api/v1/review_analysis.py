from fastapi import APIRouter

from app.schemas.review_analysis import BatchAnalyzeRequest, BatchAnalyzeResponse
from app.services.review_analysis_service import ReviewAnalysisService


router = APIRouter()
service = ReviewAnalysisService()


@router.post(
    "/stores/{store_id}/analyze",
    response_model=BatchAnalyzeResponse,
    response_model_exclude_none=True,
)
def analyze_reviews(store_id: int, request: BatchAnalyzeRequest) -> BatchAnalyzeResponse:
    return service.run_batch(request)
