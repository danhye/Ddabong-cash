import unittest

from fastapi.testclient import TestClient


class ReviewAnalysisApiTest(unittest.TestCase):
    def setUp(self) -> None:
        from app.main import app

        self.client = TestClient(app)

    def test_batch_analyze_endpoint(self) -> None:
        batch_response = self.client.post(
            "/api/ai/analyze",
            json={
                "storeId": 12345,
                "totalReviewCount": 2,
                "reviews": [
                    {
                        "reviewId": 101,
                        "content": "치킨이 정말 바삭하고 양도 푸짐해서 야식으로 최고예요. 배달도 빨랐습니다.",
                        "userId": 1,
                    },
                    {
                        "reviewId": 102,
                        "content": "음식이 혜자스러워요. 포장도 깔끔해서 만족했습니다.",
                        "userId": 2,
                    },
                ],
            },
        )
        self.assertEqual(batch_response.status_code, 200)
        batch_body = batch_response.json()
        self.assertEqual(batch_body["analysisMode"], "LIGHT")
        self.assertIn("ownerResult", batch_body)
        self.assertIn("consumerResult", batch_body)
        self.assertTrue(isinstance(batch_body["consumerResult"]["keywordRanking"], list))
        self.assertTrue(isinstance(batch_body["ownerResult"]["feedback"]["actionItems"], list))


if __name__ == "__main__":
    unittest.main()
