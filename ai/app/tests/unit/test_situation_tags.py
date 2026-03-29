import unittest

from app.schemas.review_analysis import BalanceMetric
from app.services.report_generation_service import ReportGenerationService
from app.services.review_analysis_service import ReviewAnalysisService


class SituationTagsTest(unittest.TestCase):
    def test_light_mode_falls_back_to_keywords_when_theme_tags_are_empty(self) -> None:
        service = ReviewAnalysisService()

        analyzed = [
            {
                "sentiment_score": 0.8,
                "theme_tags": {},
                "positive_keywords": {"정확한 반영": 1, "친절한 메모": 1, "빠른 답변": 1},
                "categories": {
                    "taste": {"positive_count": 0, "negative_count": 0},
                    "portion": {"positive_count": 0, "negative_count": 0},
                    "hygiene": {"positive_count": 0, "negative_count": 0},
                    "service": {"positive_count": 1, "negative_count": 0},
                    "delivery": {"positive_count": 0, "negative_count": 0},
                },
            }
        ]

        result = service._build_situation_tags(analyzed)

        self.assertEqual(
            result,
            ["#정확한반영", "#친절한메모", "#빠른답변"],
        )

    def test_report_generation_falls_back_to_keywords_when_theme_tags_are_empty(self) -> None:
        service = ReportGenerationService()

        result = service._build_situation_tags_with_fallback(
            theme_tags=[],
            keyword_tags=["정확한 반영", "친절한 메모", "빠른 답변"],
            pattern_labels=[],
            balance_metrics=[
                BalanceMetric(
                    category="service",
                    mentionReviewCount=3,
                    positiveReviewCount=3,
                    negativeReviewCount=0,
                    positiveReviewRate=1.0,
                    negativeReviewRate=0.0,
                    mentionShare=1.0,
                    statusLabel="안정",
                )
            ],
        )

        self.assertEqual(
            result,
            ["#정확한반영", "#친절한메모", "#빠른답변"],
        )


if __name__ == "__main__":
    unittest.main()
