import unittest

from app.services.sentiment_service import SentimentService


class SentimentServiceTest(unittest.TestCase):
    def test_extracts_positive_signals(self) -> None:
        service = SentimentService()
        result = service.analyze(
            review_id=1,
            content="바삭하고 푸짐하고 깔끔해서 야식으로 최고예요",
        )

        self.assertGreater(result["hint_sentiment"], 0)
        self.assertIn("바삭함", result["tag_hints"])
        self.assertIn("#야식추천", result["theme_hints"])


if __name__ == "__main__":
    unittest.main()
