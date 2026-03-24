from collections import Counter, defaultdict


class ClusteringReportContextService:
    def build_report_context(
        self,
        *,
        analyzed_reviews: list[dict],
        cluster_data: list[dict],
    ) -> dict:
        cluster_by_id = {item["clusterId"]: item for item in cluster_data}
        grouped_reviews: dict[int, list[dict]] = defaultdict(list)

        for review in analyzed_reviews:
            cluster_ids = review.get("cluster_ids") or []
            if not cluster_ids:
                cluster_id = review.get("cluster_id", -1)
                if cluster_id != -1:
                    cluster_ids = [cluster_id]

            for cluster_id in cluster_ids:
                if cluster_id == -1:
                    continue
                grouped_reviews[cluster_id].append(review)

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
        return {"patterns": patterns}

    def _build_pattern(self, *, cluster_id: int, cluster_meta: dict, reviews: list[dict]) -> dict:
        positive_keyword_counter = Counter()
        negative_keyword_counter = Counter()
        theme_counter = Counter()
        sentiment_scores: list[float] = []
        sample_reviews: list[str] = []

        for review in reviews:
            sentiment_score = float(review["sentiment_score"])
            sentiment_scores.append(sentiment_score)
            categories = review["categories"]

            for tag, count in review["positive_keywords"].items():
                tag_meta = review.get("tag_hints", {}).get(tag, {})
                category = str(tag_meta.get("category", ""))
                category_stats = categories.get(category, {})
                positive_count = int(category_stats.get("positive_count", 0))
                negative_count = int(category_stats.get("negative_count", 0))

                if positive_count > negative_count:
                    positive_keyword_counter[tag] += count
                elif negative_count > positive_count:
                    negative_keyword_counter[tag] += count
                elif sentiment_score >= 0:
                    positive_keyword_counter[tag] += count
                else:
                    negative_keyword_counter[tag] += count

            if sentiment_score >= 0:
                theme_counter.update(review["theme_tags"].keys())

            if len(sample_reviews) < 3:
                sample_reviews.append(review["content"])

        avg_sentiment = sum(sentiment_scores) / max(len(sentiment_scores), 1)

        return {
            "clusterId": cluster_id,
            "clusterLabel": cluster_meta["clusterLabel"],
            "reviewCount": len(reviews),
            "sentimentAvg": round(avg_sentiment, 3),
            "positiveKeywords": [tag for tag, _ in positive_keyword_counter.most_common(5)],
            "negativeKeywords": [tag for tag, _ in negative_keyword_counter.most_common(5)],
            "themeTags": [tag for tag, _ in theme_counter.most_common(5)],
            "sampleReviews": sample_reviews,
        }
