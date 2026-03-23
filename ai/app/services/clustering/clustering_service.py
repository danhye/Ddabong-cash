from __future__ import annotations

from collections import Counter

import numpy as np
from sklearn.cluster import HDBSCAN

from app.core.config import settings
from app.schemas.review_analysis import ClusterPayload
from app.services.clustering.text_embedding_service import TextEmbeddingService


class ClusteringService:
    STOPWORDS = {
        "이",
        "가",
        "은",
        "는",
        "을",
        "를",
        "에",
        "의",
        "도",
        "고",
        "와",
        "과",
        "한",
        "좀",
        "더",
        "정말",
        "너무",
        "진짜",
        "아주",
        "그냥",
        "그리고",
        "하지만",
        "에서",
        "으로",
        "하게",
        "해서",
        "입니다",
        "있어요",
        "좋아요",
        "같아요",
    }

    def __init__(self) -> None:
        # 임베딩 서비스 초기화
        self.embedding_service = TextEmbeddingService()

    def analyze(
        self,
        *,
        review_hints: list[dict],
        existing_clusters: list[ClusterPayload],
        force_recluster: bool,
    ) -> dict:
        # 클러스터링 분석 진입 메서드
        embeddings = self.embedding_service.embed_texts(
            [hint["normalized_content"] for hint in review_hints]
        )
        embedded_reviews = [
            {
                "review_id": hint["review_id"],
                "embedding": embeddings[index],
                "hint": hint,
            }
            for index, hint in enumerate(review_hints)
        ]

        # 최초 클러스터링 또는 재클러스터링 처리
        if force_recluster or not existing_clusters:
            clusters, cluster_id_by_review = self._cluster_with_hdbscan(embedded_reviews)
        else:
            clusters = [self._from_payload(payload) for payload in existing_clusters]
            cluster_id_by_review = self._assign_embedded_reviews(embedded_reviews, clusters)

        # 리뷰별 벡터 결과 생성
        vector_data: list[dict] = []
        noise_count = 0
        for review in embedded_reviews:
            cluster_id = cluster_id_by_review.get(review["review_id"], -1)
            if cluster_id == -1:
                noise_count += 1
            vector_data.append(
                {
                    "reviewId": review["review_id"],
                    "embedding": review["embedding"],
                    "clusterId": cluster_id,
                }
            )

        # noise 비율 계산
        total_count = max(len(embedded_reviews), 1)
        noise_ratio = round(noise_count / total_count, 3)

        return {
            "vector_data": vector_data,
            "cluster_data": [self._serialize_cluster(cluster) for cluster in clusters],
            "noise_ratio": noise_ratio,
        }

    def _cluster_with_hdbscan(self, embedded_reviews: list[dict]) -> tuple[list[dict], dict[int, int]]:
        # HDBSCAN 군집 생성 메서드
        if not embedded_reviews:
            return [], {}

        matrix = np.array([item["embedding"] for item in embedded_reviews], dtype=np.float32)
        clusterer = HDBSCAN(
            min_cluster_size=settings.cluster_min_size,
            min_samples=settings.cluster_min_samples,
            metric="euclidean",
            cluster_selection_method="eom",
            allow_single_cluster=True,
        )
        labels = clusterer.fit_predict(matrix)

        # 군집별 리뷰 그룹화
        cluster_id_by_review: dict[int, int] = {}
        groups: dict[int, list[dict]] = {}
        for review, label in zip(embedded_reviews, labels, strict=False):
            if int(label) == -1:
                cluster_id_by_review[review["review_id"]] = -1
                continue
            cluster_id = int(label) + 1
            cluster_id_by_review[review["review_id"]] = cluster_id
            groups.setdefault(cluster_id, []).append(review)

        # 클러스터 메타 생성
        clusters: list[dict] = []
        for cluster_id, reviews in groups.items():
            clusters.append(
                {
                    "cluster_id": cluster_id,
                    "label": self._build_label([item["hint"] for item in reviews]),
                    "centroid": self._mean_vector([item["embedding"] for item in reviews]),
                    "review_count": len(reviews),
                }
            )
        return clusters, cluster_id_by_review

    def _assign_embedded_reviews(
        self,
        embedded_reviews: list[dict],
        clusters: list[dict],
    ) -> dict[int, int]:
        # 기존 클러스터 증분 할당 메서드
        assigned_vectors: dict[int, list[list[float]]] = {
            cluster["cluster_id"]: [] for cluster in clusters
        }
        cluster_id_by_review: dict[int, int] = {}

        # centroid 기반 리뷰 할당
        for review in embedded_reviews:
            cluster_id = self._assign_cluster(review["embedding"], clusters)
            cluster_id_by_review[review["review_id"]] = cluster_id
            if cluster_id != -1:
                assigned_vectors[cluster_id].append(review["embedding"])

        # reviewCount 가중 평균으로 centroid 갱신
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
        return cluster_id_by_review

    def _assign_cluster(self, embedding: list[float], clusters: list[dict]) -> int:
        # 단일 리뷰 클러스터 할당 메서드
        target = np.array(embedding, dtype=np.float32)
        best_cluster_id = -1
        best_score = -1.0
        for cluster in clusters:
            centroid = np.array(cluster["centroid"], dtype=np.float32)
            similarity = float(np.dot(target, centroid))
            if similarity > best_score:
                best_score = similarity
                best_cluster_id = cluster["cluster_id"]
        if best_score < settings.cluster_assignment_threshold:
            return -1
        return best_cluster_id

    def _serialize_cluster(self, cluster: dict) -> dict:
        # 클러스터 응답 변환 메서드
        return {
            "clusterId": cluster["cluster_id"],
            "clusterLabel": cluster["label"],
            "centroid": cluster["centroid"],
            "reviewCount": cluster["review_count"],
        }

    def _from_payload(self, payload: ClusterPayload) -> dict:
        # 클러스터 payload 변환 메서드
        return {
            "cluster_id": payload.clusterId,
            "label": payload.clusterLabel,
            "centroid": payload.centroid,
            "review_count": payload.reviewCount,
        }

    def _build_label(self, review_hints: list[dict]) -> str:
        # 클러스터 라벨 생성 메서드
        keyword_counter = Counter()
        token_counter = Counter()
        for hint in review_hints:
            keyword_counter.update(hint["tag_hints"])
            for token in self._extract_tokens(hint["normalized_content"]):
                token_counter[token] += 1
        if keyword_counter:
            return keyword_counter.most_common(1)[0][0]
        if token_counter:
            return " ".join(token for token, _ in token_counter.most_common(2))
        return "리뷰 패턴"

    def _extract_tokens(self, text: str) -> list[str]:
        # 라벨 토큰 추출 메서드
        return [
            token
            for token in self.embedding_service.TOKEN_PATTERN.findall(text)
            if len(token) > 1 and token not in self.STOPWORDS
        ]

    def _weighted_centroid_update(
        self,
        *,
        current_centroid: list[float],
        current_count: int,
        new_vectors: list[list[float]],
    ) -> list[float]:
        # 가중 centroid 갱신 메서드
        current = np.array(current_centroid, dtype=np.float32)
        incoming = np.array(self._mean_vector(new_vectors), dtype=np.float32)
        updated = (current * max(current_count, 1) + incoming * len(new_vectors)) / (
            max(current_count, 1) + len(new_vectors)
        )
        return self._normalize(updated)

    def _mean_vector(self, vectors: list[list[float]]) -> list[float]:
        # 평균 벡터 계산 메서드
        if not vectors:
            return [0.0] * self.embedding_service.dimension
        matrix = np.array(vectors, dtype=np.float32)
        return self._normalize(matrix.mean(axis=0))

    def _normalize(self, vector: np.ndarray) -> list[float]:
        # 벡터 정규화 메서드
        norm = float(np.linalg.norm(vector))
        if norm == 0.0:
            return [0.0] * len(vector)
        normalized = vector / norm
        return [round(float(value), 6) for value in normalized]
