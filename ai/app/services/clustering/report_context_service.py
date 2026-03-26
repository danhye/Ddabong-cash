from __future__ import annotations

from collections import Counter, defaultdict


class ClusteringReportContextService:
    """클러스터 멤버십을 집계해 리포트용 패턴을 생성한다.

    membership 형식 (ClusteringService 출력):
        reviewId, clusterId, keywords, themes, sentimentScore, isPrimary
    keywords·themes는 LLM이 자유롭게 추출한 값이므로 고정 목록으로 필터링하지 않는다.
    """

    def build_report_context(
        self,
        *,
        analyzed_reviews: list[dict],
        cluster_data: list[dict],
        cluster_memberships: list[dict],
    ) -> dict:
        review_by_id = {r["review_id"]: r for r in analyzed_reviews}
        cluster_by_id = {item["clusterId"]: item for item in cluster_data}
        memberships_by_cluster: dict[int, list[dict]] = defaultdict(list)

        for m in cluster_memberships:
            cluster_id = int(m["clusterId"])
            if cluster_id in cluster_by_id:
                memberships_by_cluster[cluster_id].append(m)

        patterns = [
            self._build_pattern(
                cluster_id=cluster_id,
                cluster_meta=cluster_by_id[cluster_id],
                memberships=memberships,
                review_by_id=review_by_id,
            )
            for cluster_id, memberships in memberships_by_cluster.items()
        ]
        patterns.sort(key=lambda p: p["reviewCount"], reverse=True)
        return {"patterns": patterns}

    def _build_pattern(
        self,
        *,
        cluster_id: int,
        cluster_meta: dict,
        memberships: list[dict],
        review_by_id: dict[int, dict],
    ) -> dict:
        positive_counter: Counter = Counter()
        negative_counter: Counter = Counter()
        theme_counter: Counter = Counter()
        sample_reviews: list[str] = []
        seen_sample_ids: set[int] = set()
        sentiment_scores: list[float] = []
        review_ids: set[int] = set()

        for m in memberships:
            review_id = int(m["reviewId"])
            review = review_by_id.get(review_id)
            if not review:
                continue

            review_ids.add(review_id)
            sentiment = float(m.get("sentimentScore", 0.0))
            keywords: list[str] = m.get("keywords", [])
            themes: list[str] = m.get("themes", [])

            sentiment_scores.append(sentiment)

            # 리뷰 개별 sentiment 기준으로 keyword 분류.
            # 0.2 이상일 때만 긍정으로 처리해 중립·혼합 리뷰의 부정 키워드가
            # positiveKeywords에 섞이는 것을 방지한다.
            review_sentiment = float(review.get("sentiment_score", sentiment))
            if review_sentiment > 0.2:
                for kw in dict.fromkeys(keywords):
                    positive_counter[kw] += 1
            elif review_sentiment < -0.2:
                for kw in dict.fromkeys(keywords):
                    negative_counter[kw] += 1

            if review_sentiment > 0.2:
                for theme in dict.fromkeys(themes):
                    theme_counter[theme] += 1

            if review_id not in seen_sample_ids and len(sample_reviews) < 3:
                content = str(review.get("content", "")).strip()
                if content:
                    sample_reviews.append(content)
                    seen_sample_ids.add(review_id)

        avg_sentiment = sum(sentiment_scores) / max(len(sentiment_scores), 1)

        return {
            "clusterId": cluster_id,
            "clusterLabel": cluster_meta["clusterLabel"],
            "reviewCount": len(review_ids),
            "sentimentAvg": round(avg_sentiment, 3),
            "positiveKeywords": [kw for kw, _ in positive_counter.most_common(5)],
            "negativeKeywords": [kw for kw, _ in negative_counter.most_common(5)],
            "themeTags": [tag for tag, _ in theme_counter.most_common(5)],
            "sampleReviews": sample_reviews,
        }
