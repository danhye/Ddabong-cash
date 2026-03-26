from fastapi import APIRouter

from app.api.v1 import health, report, review_analysis


router = APIRouter(prefix="/api")
router.include_router(review_analysis.router, prefix="/ai", tags=["analysis"])
router.include_router(report.router, prefix="/ai", tags=["report"])
