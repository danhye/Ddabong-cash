param(
    [string]$BaseUrl = "http://localhost:8080",
    [string]$RpcUrl = "https://eth-sepolia.g.alchemy.com/v2/YOUR_API_KEY",
    [string]$TokenAddress = "",
    [int]$StoreId = 1,
    [string]$DbContainer = "db",
    [string]$Password = "password1234!"
)

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

if ([string]::IsNullOrWhiteSpace($TokenAddress)) {
    Write-Error "TokenAddress is required. Pass -TokenAddress 0x..."
    exit 1
}

Write-Host "0) Check store exists (storeId=$StoreId)"
$storeCheck = docker exec -i $DbContainer psql -U postgres -d a108 -t -A -q -c "SELECT store_id FROM stores WHERE store_id = $StoreId;"
if ([string]::IsNullOrWhiteSpace($storeCheck)) {
    Write-Error "StoreId $StoreId not found. Create a store first or pass an existing storeId."
    exit 1
}

function New-CustomerSignupBody([string]$email, [string]$name, [string]$nickname, [string]$password) {
    return @{
        email = $email
        password = $password
        name = $name
        nickname = $nickname
        phone1 = "010"
        phone2 = "1234"
        phone3 = "5678"
        defaultAddress = "seoul"
        detailAddress = "detail"
    } | ConvertTo-Json
}

$suffix1 = (Get-Random -Maximum 999999).ToString("D6")
$suffix2 = (Get-Random -Maximum 999999).ToString("D6")

Write-Host "`n1) Sign up reviewer customer"
$reviewerBody = New-CustomerSignupBody "reviewer$suffix1@test.com" "reviewer$suffix1" "reviewer$suffix1" $Password
$reviewerResp = Invoke-RestMethod -Method Post -Uri "$BaseUrl/api/customers/auth/signup" `
    -Headers @{ "Content-Type" = "application/json" } `
    -Body $reviewerBody
$reviewerResp | ConvertTo-Json -Depth 10
$reviewerId = $reviewerResp.data.customerId
$reviewerWallet = $reviewerResp.data.walletAddress

Write-Host "`n2) Sign up liker customer"
$likerBody = New-CustomerSignupBody "liker$suffix2@test.com" "liker$suffix2" "liker$suffix2" $Password
$likerResp = Invoke-RestMethod -Method Post -Uri "$BaseUrl/api/customers/auth/signup" `
    -Headers @{ "Content-Type" = "application/json" } `
    -Body $likerBody
$likerResp | ConvertTo-Json -Depth 10
$likerId = $likerResp.data.customerId
$likerWallet = $likerResp.data.walletAddress

Write-Host "`n3) Create reviewer order + review"
$reviewerOrderRaw = docker exec -i $DbContainer psql -U postgres -d a108 -t -A -q -c "INSERT INTO orders (store_id, customer_id, order_amount, order_status, review_contract_agreed, delivered_at, reward_pool, like_quota, created_at, updated_at) VALUES ($StoreId, $reviewerId, 12000, 'DELIVERED', true, now(), 300, 3, now(), now()) RETURNING order_id;"
$reviewerOrderRaw = $reviewerOrderRaw.Trim()
$reviewerOrderId = [regex]::Match($reviewerOrderRaw, "\d+").Value
if ([string]::IsNullOrWhiteSpace($reviewerOrderId)) {
    Write-Error "Failed to parse reviewer order_id from: $reviewerOrderRaw"
    exit 1
}

$reviewIdRaw = docker exec -i $DbContainer psql -U postgres -d a108 -t -A -q -c "INSERT INTO reviews (review_content, is_analyzed, review_status, order_id, created_at) VALUES ('e2e review', false, 'ACTIVE', $reviewerOrderId, now()) RETURNING review_id;"
$reviewIdRaw = $reviewIdRaw.Trim()
$reviewId = [regex]::Match($reviewIdRaw, "\d+").Value
if ([string]::IsNullOrWhiteSpace($reviewId)) {
    Write-Error "Failed to parse review_id from: $reviewIdRaw"
    exit 1
}
Write-Host "Review created. reviewId=$reviewId"

Write-Host "`n4) Create liker order for like quota"
$likerOrderRaw = docker exec -i $DbContainer psql -U postgres -d a108 -t -A -q -c "INSERT INTO orders (store_id, customer_id, order_amount, order_status, review_contract_agreed, delivered_at, reward_pool, like_quota, created_at, updated_at) VALUES ($StoreId, $likerId, 8000, 'DELIVERED', true, now(), 300, 3, now(), now()) RETURNING order_id;"
$likerOrderRaw = $likerOrderRaw.Trim()
$likerOrderId = [regex]::Match($likerOrderRaw, "\d+").Value
if ([string]::IsNullOrWhiteSpace($likerOrderId)) {
    Write-Error "Failed to parse liker order_id from: $likerOrderRaw"
    exit 1
}
Write-Host "Liker order created. orderId=$likerOrderId"

Write-Host "`n5) Generate liker JWT"
$likerToken = & "$PSScriptRoot\\gen_jwt.ps1" -UserId $likerId -NeverExpire
$likerToken = $likerToken.Trim()
Write-Host "Liker token generated"

Write-Host "`n6) Call POST /api/reviews/$reviewId/likes"
$idemKey = "idem-like-" + ([guid]::NewGuid().ToString("N"))
$likeResp = Invoke-RestMethod -Method Post -Uri "$BaseUrl/api/reviews/$reviewId/likes" `
    -Headers @{
        "Authorization" = "Bearer $likerToken"
        "Idempotency-Key" = $idemKey
        "Content-Type" = "application/json"
    } `
    -Body (@{ orderId = [int]$likerOrderId } | ConvertTo-Json)
$likeResp | ConvertTo-Json -Depth 10

Write-Host "`n7) Check token balance onchain (balanceOf)"
& "$PSScriptRoot\\test_balance_of.ps1" -RpcUrl $RpcUrl -TokenAddress $TokenAddress -WalletAddress $reviewerWallet
& "$PSScriptRoot\\test_balance_of.ps1" -RpcUrl $RpcUrl -TokenAddress $TokenAddress -WalletAddress $likerWallet

Write-Host "`n8) Wait 90s and re-check balances"
Start-Sleep -Seconds 90
& "$PSScriptRoot\\test_balance_of.ps1" -RpcUrl $RpcUrl -TokenAddress $TokenAddress -WalletAddress $reviewerWallet
& "$PSScriptRoot\\test_balance_of.ps1" -RpcUrl $RpcUrl -TokenAddress $TokenAddress -WalletAddress $likerWallet

Write-Host "`nReviewer wallet: $reviewerWallet"
Write-Host "Liker wallet: $likerWallet"
