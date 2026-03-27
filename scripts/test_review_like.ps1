param(
    [string]$BaseUrl = "http://localhost:8080",
    [string]$CustomerToken = "",
    [int]$LikerCustomerId = 0,
    [int]$ReviewerCustomerId = 0,
    [int]$StoreId = 1,
    [string]$LikerWalletAddress = "",
    [string]$ReviewerWalletAddress = "",
    [string]$DbContainer = "db"
)

if ([string]::IsNullOrWhiteSpace($CustomerToken)) {
    Write-Error "CustomerToken is required. Pass -CustomerToken 'eyJ...'"
    exit 1
}
if ($LikerCustomerId -le 0 -or $ReviewerCustomerId -le 0) {
    Write-Error "Both LikerCustomerId and ReviewerCustomerId are required."
    exit 1
}
if ($LikerCustomerId -eq $ReviewerCustomerId) {
    Write-Error "LikerCustomerId and ReviewerCustomerId must be different."
    exit 1
}
if ([string]::IsNullOrWhiteSpace($LikerWalletAddress) -or [string]::IsNullOrWhiteSpace($ReviewerWalletAddress)) {
    Write-Error "Both LikerWalletAddress and ReviewerWalletAddress are required."
    exit 1
}

$CustomerToken = $CustomerToken.Trim()
$idemKey = "idem-like-" + ([guid]::NewGuid().ToString("N"))

Write-Host "0) Ensure users/customers for reviewer/liker"
$sqlUsers = @"
INSERT INTO users (user_id, email, name, password_hash, user_status, created_at, updated_at)
VALUES ($ReviewerCustomerId, 'reviewer$ReviewerCustomerId@test.com', 'reviewer', 'hash', 'ACTIVE', now(), now())
ON CONFLICT (user_id) DO NOTHING;

INSERT INTO users (user_id, email, name, password_hash, user_status, created_at, updated_at)
VALUES ($LikerCustomerId, 'liker$LikerCustomerId@test.com', 'liker', 'hash', 'ACTIVE', now(), now())
ON CONFLICT (user_id) DO NOTHING;

INSERT INTO customer (customer_id, nickname, phone1, phone2, phone3, default_address, detail_address, created_at, updated_at)
VALUES ($ReviewerCustomerId, 'reviewer', '010', '0000', '0000', 'seoul', 'detail', now(), now())
ON CONFLICT (customer_id) DO NOTHING;

INSERT INTO customer (customer_id, nickname, phone1, phone2, phone3, default_address, detail_address, created_at, updated_at)
VALUES ($LikerCustomerId, 'liker', '010', '1111', '1111', 'seoul', 'detail', now(), now())
ON CONFLICT (customer_id) DO NOTHING;
"@
docker exec -i $DbContainer psql -U postgres -d a108 -v ON_ERROR_STOP=1 -c $sqlUsers | Out-Host

Write-Host "`n1) Ensure wallets for reviewer/liker"
$sqlWallets = @"
INSERT INTO wallets (wallet_type, wallet_address, balance, user_id, created_at, updated_at)
SELECT 'CUSTOMER', '$ReviewerWalletAddress', 0, $ReviewerCustomerId, now(), now()
WHERE NOT EXISTS (SELECT 1 FROM wallets WHERE user_id = $ReviewerCustomerId);

INSERT INTO wallets (wallet_type, wallet_address, balance, user_id, created_at, updated_at)
SELECT 'CUSTOMER', '$LikerWalletAddress', 0, $LikerCustomerId, now(), now()
WHERE NOT EXISTS (SELECT 1 FROM wallets WHERE user_id = $LikerCustomerId);

UPDATE wallets SET wallet_address = '$ReviewerWalletAddress' WHERE user_id = $ReviewerCustomerId;
UPDATE wallets SET wallet_address = '$LikerWalletAddress' WHERE user_id = $LikerCustomerId;
"@
docker exec -i $DbContainer psql -U postgres -d a108 -v ON_ERROR_STOP=1 -c $sqlWallets | Out-Host

Write-Host "`n2) Create reviewer order + review"
$reviewerOrderRaw = docker exec -i $DbContainer psql -U postgres -d a108 -t -A -q -c "INSERT INTO orders (store_id, customer_id, order_amount, order_status, review_contract_agreed, delivered_at, reward_pool, like_quota, created_at, updated_at) VALUES ($StoreId, $ReviewerCustomerId, 12000, 'DELIVERED', true, now(), 300, 3, now(), now()) RETURNING order_id;"
$reviewerOrderRaw = $reviewerOrderRaw.Trim()
$reviewerOrderId = [regex]::Match($reviewerOrderRaw, "\d+").Value
if ([string]::IsNullOrWhiteSpace($reviewerOrderId)) {
    Write-Error "Failed to parse reviewer order_id from: $reviewerOrderRaw"
    exit 1
}

$reviewIdRaw = docker exec -i $DbContainer psql -U postgres -d a108 -t -A -q -c "INSERT INTO reviews (review_content, is_analyzed, review_status, order_id, created_at) VALUES ('좋아요 테스트 리뷰', false, 'ACTIVE', $reviewerOrderId, now()) RETURNING review_id;"
$reviewIdRaw = $reviewIdRaw.Trim()
$reviewId = [regex]::Match($reviewIdRaw, "\d+").Value
if ([string]::IsNullOrWhiteSpace($reviewId)) {
    Write-Error "Failed to parse review_id from: $reviewIdRaw"
    exit 1
}
Write-Host "Review created. reviewId=$reviewId, reviewerOrderId=$reviewerOrderId"

Write-Host "`n3) Create liker order for like quota"
$likerOrderRaw = docker exec -i $DbContainer psql -U postgres -d a108 -t -A -q -c "INSERT INTO orders (store_id, customer_id, order_amount, order_status, review_contract_agreed, delivered_at, reward_pool, like_quota, created_at, updated_at) VALUES ($StoreId, $LikerCustomerId, 8000, 'DELIVERED', true, now(), 300, 3, now(), now()) RETURNING order_id;"
$likerOrderRaw = $likerOrderRaw.Trim()
$likerOrderId = [regex]::Match($likerOrderRaw, "\d+").Value
if ([string]::IsNullOrWhiteSpace($likerOrderId)) {
    Write-Error "Failed to parse liker order_id from: $likerOrderRaw"
    exit 1
}
Write-Host "Liker order created. orderId=$likerOrderId"

Write-Host "`n4) Call POST /api/reviews/$reviewId/likes"
Write-Host "Idempotency-Key: $idemKey"
$likeResp = $null
try {
    $likeResp = Invoke-RestMethod -Method Post -Uri "$BaseUrl/api/reviews/$reviewId/likes" `
        -Headers @{
            "Authorization" = "Bearer $CustomerToken"
            "Idempotency-Key" = $idemKey
            "Content-Type" = "application/json"
        } `
        -Body (@{ orderId = [int]$likerOrderId } | ConvertTo-Json)
    $likeResp | ConvertTo-Json -Depth 10
} catch {
    Write-Host "Like failed:"
    if ($_.Exception.Response) {
        try {
            $status = $_.Exception.Response.StatusCode.value__
            Write-Host "HTTP Status: $status"
        } catch {}
    }
    if ($_.Exception.Response -and $_.Exception.Response.GetResponseStream()) {
        $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
        $body = $reader.ReadToEnd()
        if ($body) { $body } else { $_.Exception.Message }
    } else {
        $_.Exception.Message
    }
    exit 1
}

$reviewLikeId = $likeResp.data.reviewLikeId
Write-Host "`nreviewLikeId: $reviewLikeId"

Write-Host "`n5) Verify DB reward/wallet/blockchain records"
docker exec -i $DbContainer psql -U postgres -d a108 -c "SELECT review_like_id, review_id, customer_id, order_id, created_at FROM review_likes WHERE review_like_id = $reviewLikeId;"
docker exec -i $DbContainer psql -U postgres -d a108 -c "SELECT reward_transaction_id, reward_type, reward_amount, customer_id, review_id, review_like_id, created_at FROM reward_transactions WHERE review_like_id = $reviewLikeId ORDER BY reward_transaction_id;"
docker exec -i $DbContainer psql -U postgres -d a108 -c "SELECT wallet_transaction_id, wallet_id, tx_type, tx_direction, tx_amount, reference_id, created_at FROM wallet_transactions WHERE reference_id IN (SELECT reward_transaction_id FROM reward_transactions WHERE review_like_id = $reviewLikeId) ORDER BY wallet_transaction_id;"
docker exec -i $DbContainer psql -U postgres -d a108 -c "SELECT wallet_id, user_id, balance, wallet_address FROM wallets WHERE user_id IN ($ReviewerCustomerId, $LikerCustomerId);"
docker exec -i $DbContainer psql -U postgres -d a108 -c "SELECT blockchain_transaction_id, tx_hash, contract_address, tx_type, reference_id, created_at FROM blockchain_transactions WHERE tx_type = 'REWARD_TRANSFER' AND reference_id IN (SELECT reward_transaction_id FROM reward_transactions WHERE review_like_id = $reviewLikeId) ORDER BY blockchain_transaction_id;"

Write-Host "`n6) Check on Etherscan (Reward transfers)"
Write-Host "Query the tx_hash values above in https://sepolia.etherscan.io/tx/<hash>"
