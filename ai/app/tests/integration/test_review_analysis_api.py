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
                "analysisMode": "LIGHT",
                "reviews": [
                    {
                        "reviewId": 101,
                        "content": "치킨이 바삭하고 양도 많아서 만족했어요. 배달도 빨랐습니다.",
                    },
                    {
                        "reviewId": 102,
                        "content": "음식이 혜자스럽고 포장도 깔끔해서 좋았습니다.",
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
        self.assertEqual(batch_body["clusterData"], [])

    def test_batch_analyze_clustering_endpoint(self) -> None:
        batch_response = self.client.post(
            "/api/ai/analyze",
            json={
                "storeId": 12345,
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
        self.assertEqual(batch_response.status_code, 200)
        batch_body = batch_response.json()
        self.assertEqual(batch_body["analysisMode"], "CLUSTERING")
        self.assertEqual(len(batch_body["vectorData"]), 30)
        self.assertTrue(isinstance(batch_body["clusterData"], list))
        self.assertGreaterEqual(len(batch_body["clusterData"]), 1)
        self.assertTrue(all("clusterId" in item for item in batch_body["vectorData"]))
        self.assertTrue(all("embedding" not in item for item in batch_body["vectorData"]))
        self.assertTrue(all("reviewCount" in item for item in batch_body["clusterData"]))
        self.assertIn("debug", batch_body)
        self.assertTrue(isinstance(batch_body["debug"]["clusterPreview"], list))

    def test_invalid_analysis_mode_rejected(self) -> None:
        batch_response = self.client.post(
            "/api/ai/analyze",
            json={
                "storeId": 12345,
                "analysisMode": "AAA",
                "reviews": [],
            },
        )
        self.assertEqual(batch_response.status_code, 422)


if __name__ == "__main__":
    unittest.main()
