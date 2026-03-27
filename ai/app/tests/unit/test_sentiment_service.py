import unittest

from app.services.sentiment_service import SentimentService


class SentimentServiceTest(unittest.TestCase):
    def test_prepare_returns_required_keys(self) -> None:
        service = SentimentService()
        result = service.prepare(review_id=1, content="바삭하고 푸짐해서 야식으로 최고예요")

        self.assertEqual(result["review_id"], 1)
        self.assertIn("content", result)
        self.assertIn("normalized_content", result)

    def test_normalize_lowercases_and_strips(self) -> None:
        service = SentimentService()
        result = service.prepare(review_id=2, content="  맛있어요  ")

        self.assertEqual(result["normalized_content"], "맛있어요")

    def test_analyze_delegates_to_prepare(self) -> None:
        service = SentimentService()
        result = service.analyze(review_id=3, content="좋아요")

        self.assertEqual(result["review_id"], 3)
        self.assertIn("normalized_content", result)


if __name__ == "__main__":
    unittest.main()
