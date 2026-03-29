from __future__ import annotations

from collections import defaultdict
from dataclasses import dataclass, field

import numpy as np

from app.core.config import settings
from app.services.clustering.text_embedding_service import TextEmbeddingService


@dataclass
class ReviewEmbeddingItem:
    review_id: int
    content: str
    keywords: list[str] = field(default_factory=list)
    themes: list[str] = field(default_factory=list)
    sentiment_score: float = 0.0
    embedding: list[float] | None = None
    cluster_id: int = -1


class ClusteringService:
    """순수 의미 기반 클러스터링 서비스.

    하드코딩된 카테고리 가드·태그 목록·극성 모순 정의 없음.
    LLM이 추출한 keywords·themes를 임베딩 텍스트로 활용해
    HDBSCAN으로 자동 클러스터 수를 결정한다.
    """

    def __init__(self) -> None:
        self.embedding_service = TextEmbeddingService()

    def analyze(
        self,
        *,
        analyzed_reviews: list[dict],
        existing_clusters: list,
        force_recluster: bool,
    ) -> dict:
        items = self._build_items(analyzed_reviews)
        if not items:
            return self._empty_result(analyzed_reviews)

        embeddings = self.embedding_service.embed_texts(
            [self._build_embedding_text(item) for item in items]
        )
        for item, emb in zip(items, embeddings, strict=False):
            item.embedding = self._normalize_embedding(emb)

        if not force_recluster and existing_clusters:
            # Path A: 증분 - 기존 클러스터에 코사인 유사도 기반 배정
            self._assign_to_existing_clusters(items, existing_clusters)
            cluster_data = [self._serialize_cluster_from_payload(c) for c in existing_clusters]
        else:
            # Path B: 전체 재클러스터링 - HDBSCAN 새로 수행
            raw_labels = self._run_hdbscan(items)
            self._remap_labels(items, raw_labels)
            clusters = self._build_clusters(items)
            self._merge_similar_clusters(items, clusters)
            cluster_data = [self._serialize_cluster(c) for c in clusters]

        vector_data, noise_ratio = self._build_vector_data(analyzed_reviews, items)
        memberships = self._build_memberships(items)

        return {
            "vector_data": vector_data,
            "cluster_data": cluster_data,
            "noise_ratio": noise_ratio,
            "cluster_memberships": memberships,
        }

    # ------------------------------------------------------------------
    # 유사 클러스터 병합
    # ------------------------------------------------------------------

    def _merge_similar_clusters(
        self,
        items: list[ReviewEmbeddingItem],
        clusters: list[dict],
        similarity_threshold: float = 0.92,
    ) -> None:
        """centroid 코사인 유사도가 threshold 이상인 클러스터를 병합한다.
        작은 클러스터(review_count 기준)를 큰 클러스터로 흡수한다.
        """
        if len(clusters) < 2:
            return

        merged = True
        while merged:
            merged = False
            centroids = np.array(
                [c["centroid"] for c in clusters], dtype=np.float32
            )
            # 정규화된 벡터 간 내적 = 코사인 유사도
            norms = np.linalg.norm(centroids, axis=1, keepdims=True)
            norms = np.where(norms == 0, 1.0, norms)
            normalized = centroids / norms
            similarity_matrix = normalized @ normalized.T

            for i in range(len(clusters)):
                for j in range(i + 1, len(clusters)):
                    if similarity_matrix[i, j] < similarity_threshold:
                        continue

                    # 작은 클러스터 → 큰 클러스터로 흡수
                    keep, absorb = (
                        (i, j)
                        if clusters[i]["review_count"] >= clusters[j]["review_count"]
                        else (j, i)
                    )
                    keep_id = clusters[keep]["cluster_id"]
                    absorb_id = clusters[absorb]["cluster_id"]

                    # 아이템 cluster_id 재매핑
                    for item in items:
                        if item.cluster_id == absorb_id:
                            item.cluster_id = keep_id

                    # centroid·review_count 갱신
                    keep_items = [it for it in items if it.cluster_id == keep_id]
                    clusters[keep]["centroid"] = self._mean_vector(
                        [it.embedding for it in keep_items if it.embedding]
                    )
                    clusters[keep]["review_count"] = len(
                        {it.review_id for it in keep_items}
                    )
                    clusters.pop(absorb)
                    merged = True
                    break
                if merged:
                    break

    # ------------------------------------------------------------------
    # 증분 클러스터 배정
    # ------------------------------------------------------------------

    def _assign_to_existing_clusters(
        self,
        items: list[ReviewEmbeddingItem],
        existing_clusters: list,
    ) -> None:
        """Path A: 각 리뷰를 기존 클러스터 centroid에 코사인 유사도로 배정한다.

        임베딩과 centroid 모두 L2 정규화 벡터이므로 내적 = 코사인 유사도.
        최고 유사도가 cluster_assignment_threshold 미만이면 노이즈(-1)로 처리한다.
        """
        centroids = np.array(
            [
                self._normalize_vec(np.array(c.centroid, dtype=np.float32))
                for c in existing_clusters
            ],
            dtype=np.float32,
        )
        cluster_ids = [c.clusterId for c in existing_clusters]

        for item in items:
            if item.embedding is None:
                item.cluster_id = -1
                continue
            emb = np.array(item.embedding, dtype=np.float32)
            similarities = centroids @ emb
            best_idx = int(np.argmax(similarities))
            if float(similarities[best_idx]) >= settings.cluster_assignment_threshold:
                item.cluster_id = cluster_ids[best_idx]
            else:
                item.cluster_id = -1

    def _serialize_cluster_from_payload(self, cluster_payload) -> dict:
        """ClusterPayload 객체를 cluster_data 출력 포맷으로 변환한다."""
        return {
            "clusterId": cluster_payload.clusterId,
            "clusterLabel": cluster_payload.clusterLabel,
            "centroid": cluster_payload.centroid,
            "reviewCount": cluster_payload.reviewCount,
        }

    # ------------------------------------------------------------------
    # 임베딩 텍스트 구성
    # ------------------------------------------------------------------

    def _build_items(self, analyzed_reviews: list[dict]) -> list[ReviewEmbeddingItem]:
        items: list[ReviewEmbeddingItem] = []
        for r in analyzed_reviews:
            content = str(r.get("content", "")).strip()
            if not content:
                continue
            items.append(
                ReviewEmbeddingItem(
                    review_id=r["review_id"],
                    content=content,
                    keywords=list(r.get("positive_keywords", {}).keys()),
                    themes=list(r.get("theme_tags", {}).keys()),
                    sentiment_score=float(r.get("sentiment_score", 0.0)),
                )
            )
        return items

    def _build_embedding_text(self, item: ReviewEmbeddingItem) -> str:
        """원문 + 극성 힌트 + LLM 추출 키워드·테마로 임베딩 텍스트 구성.

        극성 힌트를 문장 앞에 배치해 임베딩 공간에서 긍정/부정 리뷰가
        같은 주제라도 멀어지도록 유도한다.
        """
        if item.sentiment_score > 0.2:
            polarity = "이것은 긍정적인 경험을 담은 리뷰입니다"
        elif item.sentiment_score < -0.2:
            polarity = "이것은 부정적인 경험을 담은 리뷰입니다"
        else:
            polarity = "이것은 복합적인 경험을 담은 리뷰입니다"

        parts = [polarity, item.content]
        if item.keywords:
            parts.append(" ".join(item.keywords))
        if item.themes:
            parts.append(" ".join(item.themes))
        return " ".join(parts).strip()

    # ------------------------------------------------------------------
    # HDBSCAN 클러스터링
    # ------------------------------------------------------------------

    def _run_hdbscan(self, items: list[ReviewEmbeddingItem]) -> list[int]:
        if len(items) < 2:
            return [-1] * len(items)

        matrix = np.array(
            [item.embedding for item in items if item.embedding], dtype=np.float32
        )
        if matrix.shape[0] != len(items):
            return [-1] * len(items)

        min_cluster_size = max(2, min(settings.cluster_min_size, len(items) // 3))
        min_samples = max(1, settings.cluster_min_samples)

        clusterer = self._make_hdbscan(min_cluster_size, min_samples)
        return list(map(int, clusterer.fit_predict(matrix)))

    @staticmethod
    def _make_hdbscan(min_cluster_size: int, min_samples: int):
        try:
            from sklearn.cluster import HDBSCAN  # sklearn >= 1.3
            return HDBSCAN(
                min_cluster_size=min_cluster_size,
                min_samples=min_samples,
                metric="euclidean",
                cluster_selection_method="eom",
            )
        except ImportError:
            import hdbscan as _hdb
            return _hdb.HDBSCAN(
                min_cluster_size=min_cluster_size,
                min_samples=min_samples,
                metric="euclidean",
                cluster_selection_method="eom",
            )

    def _remap_labels(self, items: list[ReviewEmbeddingItem], raw_labels: list[int]) -> None:
        """HDBSCAN raw label(0-based, -1=noise) → 1-indexed cluster_id로 변환.
        단일 리뷰만 있는 클러스터는 노이즈(-1)로 처리한다.
        """
        grouped: dict[int, list[int]] = defaultdict(list)
        for idx, label in enumerate(raw_labels):
            if label >= 0:
                grouped[label].append(idx)

        valid_labels: set[int] = set()
        for label, indices in grouped.items():
            review_ids = {items[i].review_id for i in indices}
            if len(review_ids) >= 2:
                valid_labels.add(label)

        sorted_valid = sorted(valid_labels)
        label_to_cluster_id = {label: (i + 1) for i, label in enumerate(sorted_valid)}

        for item, raw in zip(items, raw_labels, strict=False):
            item.cluster_id = label_to_cluster_id.get(raw, -1)

    # ------------------------------------------------------------------
    # 클러스터·벡터·멤버십 빌드
    # ------------------------------------------------------------------

    def _build_clusters(self, items: list[ReviewEmbeddingItem]) -> list[dict]:
        grouped: dict[int, list[ReviewEmbeddingItem]] = defaultdict(list)
        for item in items:
            if item.cluster_id >= 0:
                grouped[item.cluster_id].append(item)

        clusters: list[dict] = []
        for cluster_id, cluster_items in sorted(grouped.items()):
            centroid = self._mean_vector(
                [i.embedding for i in cluster_items if i.embedding]
            )
            distinct_count = len({i.review_id for i in cluster_items})
            clusters.append(
                {
                    "cluster_id": cluster_id,
                    "label": f"클러스터-{cluster_id}",  # LLM이 이후에 덮어씀
                    "centroid": centroid,
                    "review_count": distinct_count,
                }
            )
        return clusters

    def _build_vector_data(
        self,
        analyzed_reviews: list[dict],
        items: list[ReviewEmbeddingItem],
    ) -> tuple[list[dict], float]:
        item_by_review: dict[int, ReviewEmbeddingItem] = {i.review_id: i for i in items}
        vector_data: list[dict] = []
        noise_count = 0

        for r in analyzed_reviews:
            review_id = r["review_id"]
            item = item_by_review.get(review_id)
            if not item or item.cluster_id < 0:
                noise_count += 1
                vector_data.append(
                    {
                        "reviewId": review_id,
                        "embedding": None,
                        "clusterId": -1,
                        "clusterIds": [],
                    }
                )
            else:
                vector_data.append(
                    {
                        "reviewId": review_id,
                        "embedding": item.embedding,
                        "clusterId": item.cluster_id,
                        "clusterIds": [item.cluster_id],
                    }
                )

        noise_ratio = round(noise_count / max(len(analyzed_reviews), 1), 3)
        return vector_data, noise_ratio

    def _build_memberships(self, items: list[ReviewEmbeddingItem]) -> list[dict]:
        return [
            {
                "reviewId": item.review_id,
                "clusterId": item.cluster_id,
                "keywords": list(dict.fromkeys(item.keywords)),
                "themes": list(dict.fromkeys(item.themes)),
                "sentimentScore": item.sentiment_score,
                "isPrimary": True,
            }
            for item in items
            if item.cluster_id >= 0
        ]

    def _serialize_cluster(self, cluster: dict) -> dict:
        return {
            "clusterId": cluster["cluster_id"],
            "clusterLabel": cluster["label"],
            "centroid": cluster["centroid"],
            "reviewCount": cluster["review_count"],
        }

    # ------------------------------------------------------------------
    # 벡터 연산 유틸
    # ------------------------------------------------------------------

    def _mean_vector(self, vectors: list[list[float] | None]) -> list[float]:
        valid = [v for v in vectors if v]
        if not valid:
            return [0.0] * self.embedding_service.dimension
        matrix = np.array(valid, dtype=np.float32)
        return self._normalize_vec(matrix.mean(axis=0))

    def _normalize_embedding(self, embedding: list[float]) -> list[float]:
        return self._normalize_vec(np.array(embedding, dtype=np.float32))

    def _normalize_vec(self, vector: np.ndarray) -> list[float]:
        norm = float(np.linalg.norm(vector))
        if norm == 0.0:
            return [0.0] * len(vector)
        return [round(float(v / norm), 6) for v in vector]

    def _empty_result(self, analyzed_reviews: list[dict]) -> dict:
        return {
            "vector_data": [
                {
                    "reviewId": r["review_id"],
                    "embedding": None,
                    "clusterId": -1,
                    "clusterIds": [],
                }
                for r in analyzed_reviews
            ],
            "cluster_data": [],
            "noise_ratio": 1.0 if analyzed_reviews else 0.0,
            "cluster_memberships": [],
        }
