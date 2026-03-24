from __future__ import annotations

from collections import Counter
from math import ceil, sqrt

import numpy as np
from sklearn.cluster import AgglomerativeClustering, HDBSCAN
from sklearn.metrics import silhouette_score

from app.core.config import settings
from app.schemas.review_analysis import ClusterPayload
from app.services.clustering.text_embedding_service import TextEmbeddingService


class ClusteringService:
    BROAD_LABELS = {"맛있음", "가성비", "가성비좋음", "재주문각", "배달"}
    POSITIVE_DELIVERY_TAGS = {"배달빠름"}
    NEGATIVE_DELIVERY_TAGS = {"배달늦음", "식음"}

    def __init__(self) -> None:
        self.embedding_service = TextEmbeddingService()

    def analyze(
        self,
        *,
        review_hints: list[dict],
        existing_clusters: list[ClusterPayload],
        force_recluster: bool,
    ) -> dict:
        embeddings = self.embedding_service.embed_texts(
            [hint["normalized_content"] for hint in review_hints]
        )

        embedded_reviews = [
            {
                "review_id": hint["review_id"],
                "embedding": self._normalize_embedding(embeddings[index]),
                "hint": hint,
            }
            for index, hint in enumerate(review_hints)
        ]

        if force_recluster or not existing_clusters:
            clusters, primary_cluster_by_review = self._cluster_reviews(embedded_reviews)
        else:
            clusters = [self._from_payload(payload) for payload in existing_clusters]
            primary_cluster_by_review = self._assign_embedded_reviews(embedded_reviews, clusters)

        cluster_ids_by_review = self._build_multi_cluster_memberships(
            embedded_reviews=embedded_reviews,
            clusters=clusters,
            primary_cluster_by_review=primary_cluster_by_review,
        )

        vector_data: list[dict] = []
        noise_count = 0
        for review in embedded_reviews:
            primary_cluster_id = primary_cluster_by_review.get(review["review_id"], -1)
            cluster_ids = cluster_ids_by_review.get(review["review_id"], [])
            if primary_cluster_id == -1:
                noise_count += 1
            vector_data.append(
                {
                    "reviewId": review["review_id"],
                    "embedding": review["embedding"],
                    "clusterId": primary_cluster_id,
                    "clusterIds": cluster_ids,
                }
            )

        total_count = max(len(embedded_reviews), 1)
        noise_ratio = round(noise_count / total_count, 3)

        return {
            "vector_data": vector_data,
            "cluster_data": [self._serialize_cluster(cluster) for cluster in clusters],
            "noise_ratio": noise_ratio,
        }

    def _cluster_reviews(self, embedded_reviews: list[dict]) -> tuple[list[dict], dict[int, int]]:
        if not embedded_reviews:
            return [], {}

        matrix = np.array([item["embedding"] for item in embedded_reviews], dtype=np.float32)
        # 1차 군집 -> 노이즈 제거 -> 혼합 군집 재분할 순서로 정리한다.
        labels = self._select_best_labels(matrix, embedded_reviews)
        labels = self._prune_low_confidence_labels(embedded_reviews, labels)
        labels = self._refine_mixed_clusters(embedded_reviews, labels)

        primary_cluster_by_review: dict[int, int] = {}
        grouped_reviews: dict[int, list[dict]] = {}
        for review, label in zip(embedded_reviews, labels, strict=False):
            if int(label) == -1:
                primary_cluster_by_review[review["review_id"]] = -1
                continue
            cluster_id = int(label) + 1
            primary_cluster_by_review[review["review_id"]] = cluster_id
            grouped_reviews.setdefault(cluster_id, []).append(review)

        clusters: list[dict] = []
        for cluster_id, reviews in grouped_reviews.items():
            sorted_reviews = self._sort_reviews_by_centroid_distance(reviews)
            clusters.append(
                {
                    "cluster_id": cluster_id,
                    "label": self._build_label([item["hint"] for item in sorted_reviews]),
                    "centroid": self._mean_vector([item["embedding"] for item in reviews]),
                    "review_count": len(reviews),
                }
            )

        clusters.sort(key=lambda item: item["cluster_id"])
        return clusters, primary_cluster_by_review

    def _select_best_labels(self, matrix: np.ndarray, embedded_reviews: list[dict]) -> np.ndarray:
        candidates = self._generate_candidate_labels(matrix)
        if not candidates:
            return np.full(matrix.shape[0], -1, dtype=int)

        scored_candidates = [
            (self._score_labels(matrix, labels, embedded_reviews), labels)
            for labels in candidates
        ]
        scored_candidates.sort(key=lambda item: item[0], reverse=True)
        return scored_candidates[0][1]

    def _generate_candidate_labels(self, matrix: np.ndarray) -> list[np.ndarray]:
        review_count = matrix.shape[0]
        candidates: list[np.ndarray] = []

        hdbscan_specs = [
            ("leaf", False, self._resolve_min_cluster_size(review_count), self._resolve_min_samples(review_count)),
            ("eom", False, max(2, self._resolve_min_cluster_size(review_count) - 1), self._resolve_min_samples(review_count)),
            ("eom", True, settings.cluster_min_size, settings.cluster_min_samples),
        ]
        for selection_method, allow_single, min_cluster_size, min_samples in hdbscan_specs:
            labels = self._fit_hdbscan(
                matrix,
                review_count=review_count,
                allow_single_cluster=allow_single,
                cluster_selection_method=selection_method,
                min_cluster_size=min_cluster_size,
                min_samples=min_samples,
            )
            candidates.append(labels)

        max_k = min(6, max(2, review_count // 4))
        for cluster_count in range(2, max_k + 1):
            candidates.append(self._fit_agglomerative(matrix, cluster_count))

        return candidates

    def _score_labels(
        self,
        matrix: np.ndarray,
        labels: np.ndarray,
        embedded_reviews: list[dict],
    ) -> float:
        cluster_labels = [int(label) for label in labels if int(label) != -1]
        cluster_count = len(set(cluster_labels))
        if cluster_count < 2:
            return float("-inf")

        clustered_indexes = [index for index, label in enumerate(labels) if int(label) != -1]
        clustered_count = len(clustered_indexes)
        if clustered_count < 3:
            return float("-inf")

        clustered_matrix = matrix[clustered_indexes]
        clustered_labels = np.array([int(labels[index]) for index in clustered_indexes], dtype=int)

        try:
            silhouette = float(silhouette_score(clustered_matrix, clustered_labels, metric="euclidean"))
        except Exception:
            silhouette = -1.0

        coverage = clustered_count / matrix.shape[0]
        counts = Counter(clustered_labels.tolist())
        dominant_ratio = counts.most_common(1)[0][1] / clustered_count
        separation = 1.0 - dominant_ratio
        purity = self._score_cluster_purity(labels, embedded_reviews)

        target_cluster_count = min(5, max(2, round(sqrt(max(matrix.shape[0], 4) / 2))))
        cluster_count_penalty = abs(cluster_count - target_cluster_count) / max(target_cluster_count, 1)

        return (
            silhouette * 0.45
            + coverage * 0.12
            + separation * 0.13
            + purity * 0.4
            - cluster_count_penalty * 0.15
        )

    def _refine_mixed_clusters(
        self,
        embedded_reviews: list[dict],
        labels: np.ndarray,
    ) -> np.ndarray:
        # 한 군집 안에 상반된 주제나 배달 극성이 섞이면 2차 분할을 시도한다.
        refined_labels = np.array(labels, dtype=int)
        grouped_reviews = self._group_reviews_by_label(refined_labels, embedded_reviews)
        if not grouped_reviews:
            return refined_labels

        next_label = max((int(label) for label in refined_labels if int(label) != -1), default=-1) + 1

        for label, reviews in grouped_reviews.items():
            if not self._should_refine_cluster(reviews):
                continue

            submatrix = np.array([review["embedding"] for review in reviews], dtype=np.float32)
            candidates = self._generate_candidate_labels(submatrix)
            candidates = [candidate for candidate in candidates if len({int(v) for v in candidate if int(v) != -1}) >= 2]
            if not candidates:
                continue

            baseline_score = self._score_single_cluster_purity(reviews)
            candidate_scores = [
                (self._score_refined_cluster_labels(submatrix, candidate, reviews), candidate)
                for candidate in candidates
            ]
            candidate_scores.sort(key=lambda item: item[0], reverse=True)
            best_score, best_candidate = candidate_scores[0]

            if best_score < baseline_score + 0.08:
                continue

            review_indexes = [
                index for index, review in enumerate(embedded_reviews)
                if int(refined_labels[index]) == label
            ]
            sublabel_to_global: dict[int, int] = {}
            first_assigned = True

            for review_index, sublabel in zip(review_indexes, best_candidate, strict=False):
                sublabel_value = int(sublabel)
                if sublabel_value == -1:
                    refined_labels[review_index] = -1
                    continue

                if sublabel_value not in sublabel_to_global:
                    if first_assigned:
                        sublabel_to_global[sublabel_value] = label
                        first_assigned = False
                    else:
                        sublabel_to_global[sublabel_value] = next_label
                        next_label += 1
                refined_labels[review_index] = sublabel_to_global[sublabel_value]

        return refined_labels

    def _should_refine_cluster(self, reviews: list[dict]) -> bool:
        if len(reviews) < 5:
            return False

        mixture_score = self._compute_cluster_mixture_score(reviews)
        delivery_polarity_counter = Counter(
            self._resolve_review_delivery_polarity(review["hint"])
            for review in reviews
        )
        delivery_polarity_counter.pop("neutral", None)
        delivery_polarity_counter.pop("mixed", None)
        delivery_mixed = len(delivery_polarity_counter) >= 2

        return mixture_score >= 0.4 or delivery_mixed

    def _collect_cluster_signals(self, reviews: list[dict]) -> dict:
        review_count = max(len(reviews), 1)
        unique_tag_reviews = Counter()
        unique_category_reviews = Counter()
        delivery_polarity_reviews = Counter()

        for review in reviews:
            tag_hints = review["hint"]["tag_hints"]
            tags = set(tag_hints.keys())
            categories = {
                str(meta.get("category", ""))
                for meta in tag_hints.values()
                if str(meta.get("category", ""))
            }

            for tag in tags:
                unique_tag_reviews[tag] += 1
            for category in categories:
                unique_category_reviews[category] += 1

            delivery_polarity = self._resolve_review_delivery_polarity(review["hint"])
            if delivery_polarity != "neutral":
                delivery_polarity_reviews[delivery_polarity] += 1

        dominant_tag_share = (
            unique_tag_reviews.most_common(1)[0][1] / review_count
            if unique_tag_reviews else 1.0
        )
        dominant_category_share = (
            unique_category_reviews.most_common(1)[0][1] / review_count
            if unique_category_reviews else 1.0
        )
        delivery_consistency = (
            max(delivery_polarity_reviews.values()) / sum(delivery_polarity_reviews.values())
            if delivery_polarity_reviews else 1.0
        )

        return {
            "review_count": review_count,
            "dominant_tag_share": dominant_tag_share,
            "dominant_category_share": dominant_category_share,
            "delivery_consistency": delivery_consistency,
        }

    def _compute_cluster_mixture_score(self, reviews: list[dict]) -> float:
        signals = self._collect_cluster_signals(reviews)

        return 1.0 - (
            signals["dominant_tag_share"] * 0.45
            + signals["dominant_category_share"] * 0.2
            + signals["delivery_consistency"] * 0.35
        )

    def _score_single_cluster_purity(self, reviews: list[dict]) -> float:
        return 1.0 - self._compute_cluster_mixture_score(reviews)

    def _score_refined_cluster_labels(
        self,
        matrix: np.ndarray,
        labels: np.ndarray,
        embedded_reviews: list[dict],
    ) -> float:
        cluster_labels = [int(label) for label in labels if int(label) != -1]
        cluster_count = len(set(cluster_labels))
        if cluster_count < 2:
            return float("-inf")

        clustered_indexes = [index for index, label in enumerate(labels) if int(label) != -1]
        clustered_count = len(clustered_indexes)
        if clustered_count < 3:
            return float("-inf")

        clustered_matrix = matrix[clustered_indexes]
        clustered_labels = np.array([int(labels[index]) for index in clustered_indexes], dtype=int)

        try:
            silhouette = float(silhouette_score(clustered_matrix, clustered_labels, metric="euclidean"))
        except Exception:
            silhouette = -1.0

        grouped_reviews = self._group_reviews_by_label(labels, embedded_reviews)
        if not grouped_reviews:
            return float("-inf")

        weighted_purity = sum(
            self._score_single_cluster_purity(reviews) * len(reviews)
            for reviews in grouped_reviews.values()
        ) / max(clustered_count, 1)
        coverage = clustered_count / max(matrix.shape[0], 1)

        return weighted_purity * 0.65 + coverage * 0.1 + silhouette * 0.25

    def _score_cluster_purity(self, labels: np.ndarray, embedded_reviews: list[dict]) -> float:
        grouped_reviews = self._group_reviews_by_label(labels, embedded_reviews)
        if not grouped_reviews:
            return 0.0

        total_reviews = sum(len(reviews) for reviews in grouped_reviews.values())
        weighted_score = 0.0

        for reviews in grouped_reviews.values():
            signals = self._collect_cluster_signals(reviews)
            cluster_score = (
                signals["dominant_tag_share"] * 0.45
                + signals["dominant_category_share"] * 0.2
                + signals["delivery_consistency"] * 0.35
            )
            weighted_score += cluster_score * signals["review_count"]

        return weighted_score / max(total_reviews, 1)

    def _fit_hdbscan(
        self,
        matrix: np.ndarray,
        *,
        review_count: int,
        allow_single_cluster: bool,
        cluster_selection_method: str,
        min_cluster_size: int,
        min_samples: int,
    ) -> np.ndarray:
        safe_min_cluster_size = max(2, min(min_cluster_size, review_count))
        safe_min_samples = max(1, min(min_samples, safe_min_cluster_size))
        clusterer = HDBSCAN(
            min_cluster_size=safe_min_cluster_size,
            min_samples=safe_min_samples,
            metric="euclidean",
            cluster_selection_method=cluster_selection_method,
            allow_single_cluster=allow_single_cluster,
        )
        return clusterer.fit_predict(matrix)

    def _fit_agglomerative(self, matrix: np.ndarray, cluster_count: int) -> np.ndarray:
        try:
            clusterer = AgglomerativeClustering(
                n_clusters=cluster_count,
                metric="euclidean",
                linkage="ward",
            )
        except TypeError:
            clusterer = AgglomerativeClustering(
                n_clusters=cluster_count,
                affinity="euclidean",
                linkage="ward",
            )
        return clusterer.fit_predict(matrix)

    def _prune_low_confidence_labels(
        self,
        embedded_reviews: list[dict],
        labels: np.ndarray,
    ) -> np.ndarray:
        # 중심점과의 거리 차이가 약한 리뷰는 노이즈로 보내서 군집 순도를 지킨다.
        pruned_labels = np.array(labels, dtype=int)
        grouped_reviews = self._group_reviews_by_label(pruned_labels, embedded_reviews)
        if not grouped_reviews:
            return pruned_labels

        centroids = {
            label: np.array(self._mean_vector([review["embedding"] for review in reviews]), dtype=np.float32)
            for label, reviews in grouped_reviews.items()
        }
        cluster_delivery_polarity = {
            label: self._resolve_cluster_delivery_polarity(reviews)
            for label, reviews in grouped_reviews.items()
        }

        for index, review in enumerate(embedded_reviews):
            label = int(pruned_labels[index])
            if label == -1:
                continue

            reviews_in_cluster = grouped_reviews.get(label, [])
            if len(reviews_in_cluster) <= 2:
                pruned_labels[index] = -1
                continue

            target = np.array(review["embedding"], dtype=np.float32)
            scored_clusters = []
            for cluster_label, centroid in centroids.items():
                scored_clusters.append((cluster_label, float(np.dot(target, centroid))))
            scored_clusters.sort(key=lambda item: item[1], reverse=True)

            own_score = next((score for cluster_label, score in scored_clusters if cluster_label == label), -1.0)
            second_score = next(
                (score for cluster_label, score in scored_clusters if cluster_label != label),
                own_score,
            )
            margin = own_score - second_score

            review_delivery_polarity = self._resolve_review_delivery_polarity(review["hint"])
            cluster_polarity = cluster_delivery_polarity.get(label, "neutral")
            has_delivery_conflict = (
                review_delivery_polarity in {"positive", "negative"}
                and cluster_polarity in {"positive", "negative"}
                and review_delivery_polarity != cluster_polarity
            )

            if own_score < settings.cluster_assignment_threshold + 0.03 and margin < 0.02:
                pruned_labels[index] = -1
                continue

            if has_delivery_conflict and margin < 0.05:
                pruned_labels[index] = -1

        remaining_counts = Counter(int(label) for label in pruned_labels if int(label) != -1)
        for index, label in enumerate(pruned_labels):
            if int(label) != -1 and remaining_counts[int(label)] < 2:
                pruned_labels[index] = -1

        return pruned_labels

    def _assign_embedded_reviews(
        self,
        embedded_reviews: list[dict],
        clusters: list[dict],
    ) -> dict[int, int]:
        assigned_vectors: dict[int, list[list[float]]] = {
            cluster["cluster_id"]: [] for cluster in clusters
        }
        primary_cluster_by_review: dict[int, int] = {}

        for review in embedded_reviews:
            cluster_id = self._assign_cluster(review["embedding"], clusters)
            primary_cluster_by_review[review["review_id"]] = cluster_id
            if cluster_id != -1:
                assigned_vectors[cluster_id].append(review["embedding"])

        for cluster in clusters:
            vectors = assigned_vectors[cluster["cluster_id"]]
            if not vectors:
                continue
            cluster["centroid"] = self._weighted_centroid_update(
                current_centroid=cluster["centroid"],
                current_count=cluster["review_count"],
                new_vectors=vectors,
            )
            cluster["review_count"] += len(vectors)
        return primary_cluster_by_review

    def _build_multi_cluster_memberships(
        self,
        *,
        embedded_reviews: list[dict],
        clusters: list[dict],
        primary_cluster_by_review: dict[int, int],
    ) -> dict[int, list[int]]:
        memberships: dict[int, list[int]] = {}
        if not clusters:
            return memberships

        for review in embedded_reviews:
            review_id = review["review_id"]
            primary_cluster_id = primary_cluster_by_review.get(review_id, -1)
            if primary_cluster_id == -1:
                memberships[review_id] = []
                continue

            scores = self._score_clusters(review["embedding"], clusters)
            primary_score = next(
                (score for cluster_id, score in scores if cluster_id == primary_cluster_id),
                -1.0,
            )
            score_threshold = max(
                settings.cluster_assignment_threshold + 0.1,
                round(primary_score - 0.02, 3),
            )
            matched_ids = [
                cluster_id
                for cluster_id, score in scores
                if score >= score_threshold
            ]
            memberships[review_id] = list(dict.fromkeys([primary_cluster_id, *matched_ids]))[:2]
        return memberships

    def _score_clusters(self, embedding: list[float], clusters: list[dict]) -> list[tuple[int, float]]:
        target = np.array(embedding, dtype=np.float32)
        scores: list[tuple[int, float]] = []
        for cluster in clusters:
            centroid = np.array(cluster["centroid"], dtype=np.float32)
            similarity = float(np.dot(target, centroid))
            scores.append((cluster["cluster_id"], similarity))
        scores.sort(key=lambda item: item[1], reverse=True)
        return scores

    def _assign_cluster(self, embedding: list[float], clusters: list[dict]) -> int:
        scored_clusters = self._score_clusters(embedding, clusters)
        if not scored_clusters:
            return -1
        best_cluster_id, best_score = scored_clusters[0]
        if best_score < settings.cluster_assignment_threshold:
            return -1
        return best_cluster_id

    def _serialize_cluster(self, cluster: dict) -> dict:
        return {
            "clusterId": cluster["cluster_id"],
            "clusterLabel": cluster["label"],
            "centroid": cluster["centroid"],
            "reviewCount": cluster["review_count"],
        }

    def _from_payload(self, payload: ClusterPayload) -> dict:
        return {
            "cluster_id": payload.clusterId,
            "label": payload.clusterLabel,
            "centroid": payload.centroid,
            "review_count": payload.reviewCount,
        }

    def _group_reviews_by_label(
        self,
        labels: np.ndarray,
        embedded_reviews: list[dict],
    ) -> dict[int, list[dict]]:
        grouped_reviews: dict[int, list[dict]] = {}
        for review, label in zip(embedded_reviews, labels, strict=False):
            label_value = int(label)
            if label_value == -1:
                continue
            grouped_reviews.setdefault(label_value, []).append(review)
        return grouped_reviews

    def _resolve_review_delivery_polarity(self, hint: dict) -> str:
        tags = set(hint["tag_hints"].keys())
        has_positive = bool(tags & self.POSITIVE_DELIVERY_TAGS)
        has_negative = bool(tags & self.NEGATIVE_DELIVERY_TAGS)

        if has_positive and not has_negative:
            return "positive"
        if has_negative and not has_positive:
            return "negative"
        if has_positive and has_negative:
            return "mixed"
        return "neutral"

    def _resolve_cluster_delivery_polarity(self, reviews: list[dict]) -> str:
        polarity_counter = Counter(
            self._resolve_review_delivery_polarity(review["hint"])
            for review in reviews
        )
        polarity_counter.pop("neutral", None)
        polarity_counter.pop("mixed", None)
        if not polarity_counter:
            return "neutral"
        return polarity_counter.most_common(1)[0][0]

    def _build_label(self, review_hints: list[dict]) -> str:
        keyword_review_counter = Counter()
        keyword_count_counter = Counter()
        delivery_polarity_counter = Counter()

        for hint in review_hints:
            seen_keywords = set()
            for tag, meta in hint["tag_hints"].items():
                keyword_count_counter[tag] += int(meta["count"])
                seen_keywords.add(tag)
            for tag in seen_keywords:
                keyword_review_counter[tag] += 1

            delivery_polarity = self._resolve_review_delivery_polarity(hint)
            if delivery_polarity != "neutral":
                delivery_polarity_counter[delivery_polarity] += 1

        if keyword_review_counter:
            total_delivery_mentions = sum(delivery_polarity_counter.values())
            if total_delivery_mentions > 0:
                _, dominant_count = delivery_polarity_counter.most_common(1)[0]
                delivery_consistency = dominant_count / total_delivery_mentions
                if delivery_consistency < 0.75:
                    return "배달이슈"

            ranked_keywords = sorted(
                keyword_review_counter.items(),
                key=lambda item: (
                    item[1],
                    keyword_count_counter[item[0]],
                    item[0] not in self.BROAD_LABELS,
                ),
                reverse=True,
            )
            for keyword, _ in ranked_keywords:
                if keyword not in self.BROAD_LABELS:
                    return keyword
            return ranked_keywords[0][0]

        return "기타"

    def _resolve_min_cluster_size(self, review_count: int) -> int:
        if review_count < 8:
            return settings.cluster_min_size
        return max(settings.cluster_min_size, min(4, ceil(review_count * 0.12)))

    def _resolve_min_samples(self, review_count: int) -> int:
        if review_count < 10:
            return settings.cluster_min_samples
        return max(settings.cluster_min_samples, 2)

    def _sort_reviews_by_centroid_distance(self, reviews: list[dict]) -> list[dict]:
        if not reviews:
            return reviews
        centroid = np.array(self._mean_vector([item["embedding"] for item in reviews]), dtype=np.float32)
        distances = []
        for review in reviews:
            embedding = np.array(review["embedding"], dtype=np.float32)
            distance = float(np.linalg.norm(embedding - centroid))
            distances.append((distance, review))
        distances.sort(key=lambda item: item[0])
        return [review for _, review in distances]

    def _weighted_centroid_update(
        self,
        *,
        current_centroid: list[float],
        current_count: int,
        new_vectors: list[list[float]],
    ) -> list[float]:
        current = np.array(current_centroid, dtype=np.float32)
        incoming = np.array(self._mean_vector(new_vectors), dtype=np.float32)
        updated = (current * max(current_count, 1) + incoming * len(new_vectors)) / (
            max(current_count, 1) + len(new_vectors)
        )
        return self._normalize(updated)

    def _mean_vector(self, vectors: list[list[float]]) -> list[float]:
        if not vectors:
            return [0.0] * self.embedding_service.dimension
        matrix = np.array(vectors, dtype=np.float32)
        return self._normalize(matrix.mean(axis=0))

    def _normalize(self, vector: np.ndarray) -> list[float]:
        norm = float(np.linalg.norm(vector))
        if norm == 0.0:
            return [0.0] * len(vector)
        normalized = vector / norm
        return [round(float(value), 6) for value in normalized]

    def _normalize_embedding(self, embedding: list[float]) -> list[float]:
        vector = np.array(embedding, dtype=np.float32)
        return self._normalize(vector)
