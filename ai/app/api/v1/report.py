from fastapi import APIRouter

from app.schemas.review_analysis import ReportGenerateRequest, ReportGenerateResponse
from app.services.report_generation_service import ReportGenerationService


router = APIRouter()
service = ReportGenerationService()


@router.post(
    "/stores/{store_id}/report",
    response_model=ReportGenerateResponse,
    response_model_exclude_none=True,
)
def generate_report(store_id: int, request: ReportGenerateRequest) -> ReportGenerateResponse:
    return service.generate(request)
