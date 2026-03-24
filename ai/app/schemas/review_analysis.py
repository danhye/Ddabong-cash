from pydantic import BaseModel, Field


class ReviewPayload(BaseModel):
    reviewId: int
    content: str
    userId: int = 0


class BatchAnalyzeRequest(BaseModel):
    storeId: int
    totalReviewCount: int | None = None
    forceRecluster: bool = False
    reviews: list[ReviewPayload] = Field(default_factory=list)


class VectorDataItem(BaseModel):
    reviewId: int
    embedding: list[float]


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


class BatchAnalyzeResponse(BaseModel):
    analysisMode: str
    vectorData: list[VectorDataItem]
    ownerResult: OwnerResult
    consumerResult: ConsumerResult
    clusteringMeta: ClusteringMeta
