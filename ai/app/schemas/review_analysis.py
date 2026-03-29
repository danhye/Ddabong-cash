from typing import Literal

from pydantic import BaseModel, Field, field_validator


class ReviewPayload(BaseModel):
    reviewId: int
    content: str


class ClusterPayload(BaseModel):
    clusterId: int
    clusterLabel: str
    centroid: list[float]
    reviewCount: int = 0


class BatchAnalyzeRequest(BaseModel):
    analysisMode: Literal["LIGHT", "CLUSTERING"]
    forceRecluster: bool = False
    includeEmbeddings: bool = False
    includeDebugPreview: bool = False
    reviews: list[ReviewPayload] = Field(default_factory=list)
    clusters: list[ClusterPayload] = Field(default_factory=list)
    existingAnalyzedReviews: list[dict] = Field(default_factory=list)

    @field_validator("existingAnalyzedReviews", mode="before")
    @classmethod
    def coerce_none_to_list(cls, v: object) -> list:
        return [] if v is None else v


class VectorDataItem(BaseModel):
    reviewId: int
    embedding: list[float] | None = None
    clusterId: int = -1
    clusterIds: list[int] = Field(default_factory=list)


class ClusterDataItem(BaseModel):
    clusterId: int
    clusterLabel: str
    centroid: list[float]
    reviewCount: int


class BalanceMetric(BaseModel):
    category: str
    mentionReviewCount: int
    positiveReviewCount: int
    negativeReviewCount: int
    positiveReviewRate: float
    negativeReviewRate: float
    mentionShare: float
    statusLabel: str


class FeedbackResult(BaseModel):
    summary: str
    lowMentionCats: list[str]
    actionItems: list[str]


class BalanceData(BaseModel):
    radarLabels: list[str]
    negativeRatePercents: list[int]
    mentionSharePercents: list[int]
    mentionReviewCounts: list[int]
    statusLabels: list[str]


class AiInsight(BaseModel):
    summaryText: str
    lowMentionTips: list[str]
    improvementPoints: list[str]


class OwnerResult(BaseModel):
    sentimentAvg: float
    balanceMetrics: list[BalanceMetric]
    feedback: FeedbackResult
    balanceData: BalanceData | None = None
    aiInsight: AiInsight | None = None


class KeywordRankingItem(BaseModel):
    tag: str
    frequency: int


class PositiveTagItem(BaseModel):
    name: str
    freq: int


class ConsumerResult(BaseModel):
    overallSummary: str
    keywordRanking: list[KeywordRankingItem]
    themeTags: list[str]
    topPositiveTags: list[PositiveTagItem] | None = None
    situationTags: list[str] | None = None


class ClusteringMeta(BaseModel):
    noiseRatio: float


class DebugClusterPreviewItem(BaseModel):
    clusterId: int
    clusterLabel: str
    reviewCount: int
    sampleReviews: list[str]


class DebugPreview(BaseModel):
    clusterPreview: list[DebugClusterPreviewItem]


class ClusterPatternPayload(BaseModel):
    clusterId: int
    clusterLabel: str
    reviewCount: int
    sentimentAvg: float = 0.0
    positiveKeywords: list[str] = Field(default_factory=list)
    negativeKeywords: list[str] = Field(default_factory=list)
    themeTags: list[str] = Field(default_factory=list)
    sampleReviews: list[str] = Field(default_factory=list)


class ReportContext(BaseModel):
    balanceMetrics: list[BalanceMetric] = Field(default_factory=list)
    patterns: list[ClusterPatternPayload] = Field(default_factory=list)


class BatchAnalyzeResponse(BaseModel):
    analysisMode: str
    vectorData: list[VectorDataItem]
    clusterData: list[ClusterDataItem]
    reportContext: ReportContext | None = None
    ownerResult: OwnerResult | None = None
    consumerResult: ConsumerResult | None = None
    clusteringMeta: ClusteringMeta
    debug: DebugPreview | None = None
    reviewDetails: list[dict] = Field(default_factory=list)


class ReportGenerateRequest(BaseModel):
    analysisMode: Literal["CLUSTERING"]
    reportContext: ReportContext


class ReportGenerateResponse(BaseModel):
    analysisMode: str
    ownerResult: OwnerResult
    consumerResult: ConsumerResult
