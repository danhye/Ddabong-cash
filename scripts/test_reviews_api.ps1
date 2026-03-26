param(
    [string]$BaseUrl = "http://localhost:8080",
    [string]$CustomerToken = "",
    [int]$CustomerId = 0,
    [int]$StoreId = 1,
    [int]$Rating = 5,
    [string]$ReviewContent = "정말 맛있었어요!",
    [string]$ImageUrl1 = "https://example.com/review1.jpg",
    [string]$ImageUrl2 = "https://example.com/review2.jpg",
    [string]$DbContainer = "db",
    [string]$LikerToken = "",
    [int]$LikerCustomerId = 0,
    [string]$LikerWalletAddress = "",
    [string]$ReviewerWalletAddress = ""
)

[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new()
$OutputEncoding = [Console]::OutputEncoding

if ([string]::IsNullOrWhiteSpace($CustomerToken)) {
    Write-Error "CustomerToken is required. Pass -CustomerToken 'eyJ...'"
    exit 1
}
if ($CustomerId -le 0) {
    Write-Error "CustomerId is required. Pass -CustomerId 1"
    exit 1
}
if ($StoreId -le 0) {
    Write-Error "StoreId is required. Pass -StoreId 1"
    exit 1
}
if ($Rating -lt 1 -or $Rating -gt 5) {
    Write-Error "Rating must be between 1 and 5."
    exit 1
}

$CustomerToken = $CustomerToken.Trim()

Write-Host "0) Ensure reviewer user/customer"
$sqlReviewer = @"
INSERT INTO users (user_id, email, name, password_hash, user_status, created_at, updated_at)
VALUES ($CustomerId, 'reviewer$CustomerId@test.com', 'reviewer', 'hash', 'ACTIVE', now(), now())
ON CONFLICT (user_id) DO NOTHING;

INSERT INTO customer (customer_id, nickname, phone1, phone2, phone3, default_address, detail_address, created_at, updated_at)
VALUES ($CustomerId, 'reviewer', '010', '0000', '0000', 'seoul', 'detail', now(), now())
ON CONFLICT (customer_id) DO NOTHING;
"@
docker exec -i $DbContainer psql -U postgres -d a108 -v ON_ERROR_STOP=1 -c $sqlReviewer | Out-Host

if (-not [string]::IsNullOrWhiteSpace($ReviewerWalletAddress)) {
    Write-Host "`n0-1) Ensure reviewer wallet"
    $sqlReviewerWallet = @"
INSERT INTO wallets (wallet_type, wallet_address, balance, user_id, created_at, updated_at)
SELECT 'CUSTOMER', '$ReviewerWalletAddress', 0, $CustomerId, now(), now()
WHERE NOT EXISTS (SELECT 1 FROM wallets WHERE user_id = $CustomerId);

UPDATE wallets SET wallet_address = '$ReviewerWalletAddress' WHERE user_id = $CustomerId;
"@
    docker exec -i $DbContainer psql -U postgres -d a108 -v ON_ERROR_STOP=1 -c $sqlReviewerWallet | Out-Host
}

Write-Host "`n1) Create delivered order + review contract (empty review)"
$orderRaw = docker exec -i $DbContainer psql -U postgres -d a108 -t -A -q -c "INSERT INTO orders (store_id, customer_id, order_amount, order_status, review_contract_agreed, delivered_at, reward_pool, like_quota, created_at, updated_at) VALUES ($StoreId, $CustomerId, 12000, 'DELIVERED', true, now(), 300, 3, now(), now()) RETURNING order_id;"
$orderRaw = $orderRaw.Trim()
$orderId = [regex]::Match($orderRaw, "\d+").Value
if ([string]::IsNullOrWhiteSpace($orderId)) {
    Write-Error "Failed to parse order_id from: $orderRaw"
    exit 1
}

$reviewIdRaw = docker exec -i $DbContainer psql -U postgres -d a108 -t -A -q -c "INSERT INTO reviews (review_content, is_analyzed, review_status, order_id, created_at) VALUES ('', false, 'ACTIVE', $orderId, now()) RETURNING review_id;"
$reviewIdRaw = $reviewIdRaw.Trim()
$reviewId = [regex]::Match($reviewIdRaw, "\d+").Value
if ([string]::IsNullOrWhiteSpace($reviewId)) {
    Write-Error "Failed to parse review_id from: $reviewIdRaw"
    exit 1
}
Write-Host "Order created. orderId=$orderId"
Write-Host "Review contract created. reviewId=$reviewId"

Write-Host "`n2) Call POST /api/reviews (write review)"
$createResp = $null
try {
    $body = @{
        orderId = [int]$orderId
        reviewContent = $ReviewContent
        rating = [int]$Rating
        images = @(
            @{ imageUrl = $ImageUrl1; sortOrder = 1 },
            @{ imageUrl = $ImageUrl2; sortOrder = 2 }
        )
    } | ConvertTo-Json

    $createResp = Invoke-RestMethod -Method Post -Uri "$BaseUrl/api/reviews" `
        -Headers @{ "Authorization" = "Bearer $CustomerToken"; "Content-Type" = "application/json" } `
        -Body $body
    $createResp | ConvertTo-Json -Depth 10
} catch {
    Write-Host "Create review failed:"
    if ($_.Exception.Response -and $_.Exception.Response.GetResponseStream()) {
        $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
        $body = $reader.ReadToEnd()
        if ($body) { $body } else { $_.Exception.Message }
    } else {
        $_.Exception.Message
    }
    exit 1
}

$writtenReviewId = $createResp.data.reviewId
if (-not $writtenReviewId) { $writtenReviewId = $reviewId }

Write-Host "`n3) Call GET /api/reviews/$writtenReviewId"
Invoke-RestMethod -Method Get -Uri "$BaseUrl/api/reviews/$writtenReviewId" `
    -Headers @{ "Authorization" = "Bearer $CustomerToken" } | ConvertTo-Json -Depth 10

Write-Host "`n4) Call GET /api/reviews/$writtenReviewId/likes (reviewer view)"
Invoke-RestMethod -Method Get -Uri "$BaseUrl/api/reviews/$writtenReviewId/likes" `
    -Headers @{ "Authorization" = "Bearer $CustomerToken" } | ConvertTo-Json -Depth 10

Write-Host "`n5) Call GET /api/customers/me/reviews"
Invoke-RestMethod -Method Get -Uri "$BaseUrl/api/customers/me/reviews?page=0&size=20" `
    -Headers @{ "Authorization" = "Bearer $CustomerToken" } | ConvertTo-Json -Depth 10

Write-Host "`n5-1) Call GET /api/customers/me/wallet/onchain-balance (reviewer)"
Invoke-RestMethod -Method Get -Uri "$BaseUrl/api/customers/me/wallet/onchain-balance" `
    -Headers @{ "Authorization" = "Bearer $CustomerToken" } | ConvertTo-Json -Depth 10

$canLike = -not [string]::IsNullOrWhiteSpace($LikerToken) -and $LikerCustomerId -gt 0 `
    -and -not [string]::IsNullOrWhiteSpace($LikerWalletAddress) -and -not [string]::IsNullOrWhiteSpace($ReviewerWalletAddress)

if ($canLike) {
    Write-Host "`n6) Ensure liker user/customer + wallet"
    $sqlLiker = @"
INSERT INTO users (user_id, email, name, password_hash, user_status, created_at, updated_at)
VALUES ($LikerCustomerId, 'liker$LikerCustomerId@test.com', 'liker', 'hash', 'ACTIVE', now(), now())
ON CONFLICT (user_id) DO NOTHING;

INSERT INTO customer (customer_id, nickname, phone1, phone2, phone3, default_address, detail_address, created_at, updated_at)
VALUES ($LikerCustomerId, 'liker', '010', '1111', '1111', 'seoul', 'detail', now(), now())
ON CONFLICT (customer_id) DO NOTHING;
"@
    docker exec -i $DbContainer psql -U postgres -d a108 -v ON_ERROR_STOP=1 -c $sqlLiker | Out-Host

    $sqlLikerWallet = @"
INSERT INTO wallets (wallet_type, wallet_address, balance, user_id, created_at, updated_at)
SELECT 'CUSTOMER', '$LikerWalletAddress', 0, $LikerCustomerId, now(), now()
WHERE NOT EXISTS (SELECT 1 FROM wallets WHERE user_id = $LikerCustomerId);

UPDATE wallets SET wallet_address = '$LikerWalletAddress' WHERE user_id = $LikerCustomerId;
"@
    docker exec -i $DbContainer psql -U postgres -d a108 -v ON_ERROR_STOP=1 -c $sqlLikerWallet | Out-Host

    Write-Host "`n7) Create liker order for like quota"
    $likerOrderRaw = docker exec -i $DbContainer psql -U postgres -d a108 -t -A -q -c "INSERT INTO orders (store_id, customer_id, order_amount, order_status, review_contract_agreed, delivered_at, reward_pool, like_quota, created_at, updated_at) VALUES ($StoreId, $LikerCustomerId, 8000, 'DELIVERED', true, now(), 300, 3, now(), now()) RETURNING order_id;"
    $likerOrderRaw = $likerOrderRaw.Trim()
    $likerOrderId = [regex]::Match($likerOrderRaw, "\d+").Value
    if ([string]::IsNullOrWhiteSpace($likerOrderId)) {
        Write-Error "Failed to parse liker order_id from: $likerOrderRaw"
        exit 1
    }
    Write-Host "Liker order created. orderId=$likerOrderId"

    Write-Host "`n8) Call POST /api/reviews/$writtenReviewId/likes"
    $idemKey = "idem-like-" + ([guid]::NewGuid().ToString("N"))
    $likeResp = Invoke-RestMethod -Method Post -Uri "$BaseUrl/api/reviews/$writtenReviewId/likes" `
        -Headers @{
            "Authorization" = "Bearer $LikerToken"
            "Idempotency-Key" = $idemKey
            "Content-Type" = "application/json"
        } `
        -Body (@{ orderId = [int]$likerOrderId } | ConvertTo-Json)
    $likeResp | ConvertTo-Json -Depth 10

    Write-Host "`n9) Call GET /api/reviews/$writtenReviewId/likes (liker view)"
    Invoke-RestMethod -Method Get -Uri "$BaseUrl/api/reviews/$writtenReviewId/likes" `
        -Headers @{ "Authorization" = "Bearer $LikerToken" } | ConvertTo-Json -Depth 10

    Write-Host "`n10) Call GET /api/customers/me/likes (liker)"
    Invoke-RestMethod -Method Get -Uri "$BaseUrl/api/customers/me/likes?page=0&size=20" `
        -Headers @{ "Authorization" = "Bearer $LikerToken" } | ConvertTo-Json -Depth 10

    Write-Host "`n11) Call GET /api/customers/me/wallet/onchain-balance (liker)"
    Invoke-RestMethod -Method Get -Uri "$BaseUrl/api/customers/me/wallet/onchain-balance" `
        -Headers @{ "Authorization" = "Bearer $LikerToken" } | ConvertTo-Json -Depth 10
} else {
    Write-Host "`n6) Skip like flow (provide -LikerToken, -LikerCustomerId, -LikerWalletAddress, -ReviewerWalletAddress to test likes history)"
}
