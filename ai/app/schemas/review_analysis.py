from typing import Literal

from pydantic import BaseModel, Field


class ReviewPayload(BaseModel):
    reviewId: int
    content: str


class ClusterPayload(BaseModel):
    clusterId: int
    clusterLabel: str
    centroid: list[float]
    reviewCount: int = 0


class BatchAnalyzeRequest(BaseModel):
    storeId: int
    analysisMode: Literal["LIGHT", "CLUSTERING"]
    forceRecluster: bool = False
    includeEmbeddings: bool = False
    includeDebugPreview: bool = False
    reviews: list[ReviewPayload] = Field(default_factory=list)
    clusters: list[ClusterPayload] = Field(default_factory=list)


class VectorDataItem(BaseModel):
    reviewId: int
    embedding: list[float] | None = None
    clusterId: int = -1


class ClusterDataItem(BaseModel):
    clusterId: int
    clusterLabel: str
    centroid: list[float]
    reviewCount: int


class BalanceMetric(BaseModel):
    category: str
    positiveCount: int
    negativeCount: int
    score: float


class FeedbackResult(BaseModel):
    summary: str
    lowMentionCats: list[str]
    actionItems: list[str]


class OwnerResult(BaseModel):
    sentimentAvg: float
    balanceMetrics: list[BalanceMetric]
    feedback: FeedbackResult


class KeywordRankingItem(BaseModel):
    tag: str
    frequency: int


class ConsumerResult(BaseModel):
    overallSummary: str
    keywordRanking: list[KeywordRankingItem]
    themeTags: list[str]


class ClusteringMeta(BaseModel):
    noiseRatio: float


class DebugClusterPreviewItem(BaseModel):
    clusterId: int
    clusterLabel: str
    reviewCount: int
    sampleReviews: list[str]


class DebugPreview(BaseModel):
    clusterPreview: list[DebugClusterPreviewItem]


class BatchAnalyzeResponse(BaseModel):
    analysisMode: str
    vectorData: list[VectorDataItem]
    clusterData: list[ClusterDataItem]
    ownerResult: OwnerResult
    consumerResult: ConsumerResult
    clusteringMeta: ClusteringMeta
    debug: DebugPreview | None = None
