import unittest

from fastapi.testclient import TestClient


class ReviewAnalysisApiTest(unittest.TestCase):
    def setUp(self) -> None:
        from app.main import app

        self.client = TestClient(app)

    def test_batch_analyze_endpoint(self) -> None:
        response = self.client.post(
            "/api/ai/stores/12345/analyze",
            json={
                "analysisMode": "LIGHT",
                "reviews": [
                    {
                        "reviewId": 101,
                        "content": "치킨이 바삭하고 양도 많아서 만족했어요. 배달도 빨랐습니다.",
                    },
                    {
                        "reviewId": 102,
                        "content": "포장이 깔끔하고 음식도 따뜻해서 좋았습니다.",
                    },
                ],
            },
        )
        self.assertEqual(response.status_code, 200)
        body = response.json()
        self.assertEqual(body["analysisMode"], "LIGHT")
        self.assertIn("ownerResult", body)
        self.assertIn("consumerResult", body)
        self.assertIn("balanceData", body["ownerResult"])
        self.assertIn("aiInsight", body["ownerResult"])
        self.assertIn("topPositiveTags", body["consumerResult"])
        self.assertEqual(body["clusterData"], [])
        self.assertIn("mentionReviewCount", body["ownerResult"]["balanceMetrics"][0])
        self.assertIn("negativeReviewRate", body["ownerResult"]["balanceMetrics"][0])
        self.assertIn("statusLabel", body["ownerResult"]["balanceMetrics"][0])
        self.assertIn("negativeRatePercents", body["ownerResult"]["balanceData"])

    def test_batch_analyze_clustering_endpoint(self) -> None:
        response = self.client.post(
            "/api/ai/stores/12345/analyze",
            json={
                "analysisMode": "CLUSTERING",
                "forceRecluster": True,
                "includeDebugPreview": True,
                "reviews": [
                    {
                        "reviewId": index,
                        "content": "치킨이 바삭하고 양도 많아서 만족했어요. 배달도 빨랐습니다.",
                    }
                    for index in range(1, 31)
                ],
                "clusters": [],
            },
        )
        self.assertEqual(response.status_code, 200)
        body = response.json()
        self.assertEqual(body["analysisMode"], "CLUSTERING")
        self.assertEqual(len(body["vectorData"]), 30)
        self.assertGreaterEqual(len(body["clusterData"]), 1)
        self.assertIn("reportContext", body)
        self.assertIn("balanceMetrics", body["reportContext"])
        self.assertIn("patterns", body["reportContext"])
        self.assertIn("mentionReviewCount", body["reportContext"]["balanceMetrics"][0])
        self.assertIn("negativeReviewRate", body["reportContext"]["balanceMetrics"][0])
        self.assertNotIn("ownerResult", body)
        self.assertNotIn("consumerResult", body)

    def test_report_endpoint(self) -> None:
        response = self.client.post(
            "/api/ai/stores/12345/report",
            json={
                "analysisMode": "CLUSTERING",
                "reportContext": {
                    "balanceMetrics": [
                        {
                            "category": "taste",
                            "mentionReviewCount": 19,
                            "positiveReviewCount": 13,
                            "negativeReviewCount": 6,
                            "positiveReviewRate": 0.684,
                            "negativeReviewRate": 0.316,
                            "mentionShare": 0.633,
                            "statusLabel": "보통"
                        },
                        {
                            "category": "delivery",
                            "mentionReviewCount": 5,
                            "positiveReviewCount": 0,
                            "negativeReviewCount": 5,
                            "positiveReviewRate": 0.0,
                            "negativeReviewRate": 1.0,
                            "mentionShare": 0.167,
                            "statusLabel": "개선 필요"
                        }
                    ],
                    "patterns": [
                        {
                            "clusterId": 1,
                            "clusterLabel": "바삭함",
                            "reviewCount": 26,
                            "sentimentAvg": 0.169,
                            "positiveKeywords": ["바삭함", "가성비좋음", "양많음"],
                            "negativeKeywords": [],
                            "themeTags": ["#깔끔한포장", "#가족식사"],
                            "sampleReviews": [
                                "치킨 개바삭함;; 한입 먹자마자 이집 뭐임 싶었어요",
                                "양념이 도른자임 진짜 손에 묻는 것도 감수 가능"
                            ]
                        }
                    ]
                },
            },
        )
        self.assertEqual(response.status_code, 200)
        body = response.json()
        self.assertEqual(body["analysisMode"], "CLUSTERING")
        self.assertIn("ownerResult", body)
        self.assertIn("consumerResult", body)
        self.assertIn("aiInsight", body["ownerResult"])
        self.assertIn("lowMentionTips", body["ownerResult"]["aiInsight"])
        self.assertIn("balanceData", body["ownerResult"])
        self.assertIn("mentionReviewCount", body["ownerResult"]["balanceMetrics"][0])
        self.assertIn("negativeRatePercents", body["ownerResult"]["balanceData"])
        self.assertIn("topPositiveTags", body["consumerResult"])
        self.assertIn("situationTags", body["consumerResult"])

    def test_invalid_analysis_mode_rejected(self) -> None:
        response = self.client.post(
            "/api/ai/stores/12345/analyze",
            json={
                "analysisMode": "AAA",
                "reviews": [],
            },
        )
        self.assertEqual(response.status_code, 422)


if __name__ == "__main__":
    unittest.main()
