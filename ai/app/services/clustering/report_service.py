from collections import Counter, defaultdict

from app.schemas.review_analysis import KeywordRankingItem


class ClusteringReportService:
    # 클러스터 기반 리포트 생성 서비스
    def build(
        self,
        *,
        analyzed_reviews: list[dict],
        cluster_data: list[dict],
    ) -> dict:
        # 클러스터 메타 조회 맵 구성
        cluster_by_id = {item["clusterId"]: item for item in cluster_data}
        grouped_reviews: dict[int, list[dict]] = defaultdict(list)

        # 리뷰를 클러스터별로 그룹화
        for review in analyzed_reviews:
            cluster_id = review.get("cluster_id", -1)
            if cluster_id == -1:
                continue
            grouped_reviews[cluster_id].append(review)

        # 클러스터 패턴 집계
        patterns = [
            self._build_pattern(
                cluster_id=cluster_id,
                cluster_meta=cluster_by_id[cluster_id],
                reviews=reviews,
            )
            for cluster_id, reviews in grouped_reviews.items()
            if cluster_id in cluster_by_id
        ]
        patterns.sort(key=lambda item: item["reviewCount"], reverse=True)

        # 키워드/테마 태그 집계
        keyword_counter = Counter()
        theme_counter = Counter()
        for pattern in patterns:
            keyword_counter.update(pattern["keywords"])
            theme_counter.update(pattern["themes"])

        return {
            "owner_summary": self._build_owner_summary(patterns),
            "consumer_summary": self._build_consumer_summary(patterns),
            "action_items": self._build_action_items(patterns),
            "keyword_ranking": [
                KeywordRankingItem(tag=tag, frequency=freq)
                for tag, freq in keyword_counter.most_common(5)
            ],
            "theme_tags": [tag for tag, _ in theme_counter.most_common(3)],
        }

    def _build_pattern(self, *, cluster_id: int, cluster_meta: dict, reviews: list[dict]) -> dict:
        # 클러스터 패턴 집계 메서드
        keyword_counter = Counter()
        theme_counter = Counter()
        sentiment_scores: list[float] = []
        for review in reviews:
            keyword_counter.update(review["positive_keywords"])
            theme_counter.update(review["theme_tags"])
            sentiment_scores.append(review["sentiment_score"])
        avg_sentiment = sum(sentiment_scores) / max(len(sentiment_scores), 1)
        return {
            "clusterId": cluster_id,
            "label": cluster_meta["clusterLabel"],
            "reviewCount": len(reviews),
            "avgSentiment": round(avg_sentiment, 3),
            "keywords": keyword_counter,
            "themes": theme_counter,
        }

    def _build_owner_summary(self, patterns: list[dict]) -> str:
        # 점주 요약 생성 메서드
        if not patterns:
            return "아직 반복적으로 드러난 리뷰 패턴이 없습니다."
        positive = [item for item in patterns if item["avgSentiment"] >= 0]
        negative = [item for item in patterns if item["avgSentiment"] < 0]
        segments: list[str] = []
        if positive:
            segments.append(
                f"긍정 패턴은 {', '.join(item['label'] for item in positive[:2])} 중심으로 반복됩니다."
            )
        if negative:
            segments.append(
                f"주의할 부정 패턴은 {', '.join(item['label'] for item in negative[:2])}입니다."
            )
        return " ".join(segments) if segments else "패턴은 보이지만 감성 방향은 혼합되어 있습니다."

    def _build_consumer_summary(self, patterns: list[dict]) -> str:
        # 소비자 요약 생성 메서드
        if not patterns:
            return "대표적으로 반복되는 리뷰 패턴이 아직 없습니다."
        labels = ", ".join(item["label"] for item in patterns[:2])
        return f"이 매장은 {labels} 관련 리뷰가 반복적으로 나타납니다."

    def _build_action_items(self, patterns: list[dict]) -> list[str]:
        # 점주 액션 아이템 생성 메서드
        negative = [item for item in patterns if item["avgSentiment"] < 0]
        if not negative:
            return ["현재 반복 강점이 유지되도록 운영 품질을 지속적으로 점검하세요."]
        return [
            f"{item['label']} 관련 반복 불만이 있어 우선 점검이 필요합니다."
            for item in negative[:3]
        ]
