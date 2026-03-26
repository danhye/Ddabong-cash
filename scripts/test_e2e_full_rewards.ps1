param(
    [string]$BaseUrl = "http://localhost:8080",
    [string]$RpcUrl = "",
    [string]$TokenAddress = "",
    [int]$StoreId = 1,
    [string]$DbContainer = "db",
    [string]$DbUser = "postgres",
    [string]$DbName = "a108",
    [string]$Password = "password1234!",
    [int]$WaitSeconds = 20,
    [string]$ReviewerWalletAddress = "",
    [string]$LikerWalletAddress = ""
)

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

if ([string]::IsNullOrWhiteSpace($TokenAddress)) {
    Write-Error "TokenAddress is required. Pass -TokenAddress 0x..."
    exit 1
}
if ([string]::IsNullOrWhiteSpace($RpcUrl)) {
    Write-Error "RpcUrl is required. Pass -RpcUrl https://..."
    exit 1
}

function Invoke-Api([string]$Method, [string]$Url, [hashtable]$Headers, $Body) {
    try {
        if ($null -ne $Body) {
            return Invoke-RestMethod -Method $Method -Uri $Url -Headers $Headers -Body $Body
        }
        return Invoke-RestMethod -Method $Method -Uri $Url -Headers $Headers
    } catch {
        if ($_.Exception.Response) {
            $resp = $_.Exception.Response
            Write-Host ("Status: {0} {1}" -f $resp.StatusCode.value__, $resp.StatusDescription)
            if ($resp.GetResponseStream()) {
                $body = (New-Object System.IO.StreamReader($resp.GetResponseStream())).ReadToEnd()
                if (-not [string]::IsNullOrWhiteSpace($body)) {
                    Write-Host $body
                } else {
                    Write-Host "[no body]"
                }
            } else {
                Write-Host "[no body]"
            }
        }
        throw
    }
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

Write-Host "0) Check store exists (storeId=$StoreId)"
$storeCheck = docker exec -i $DbContainer psql -U $DbUser -d $DbName -t -A -q -c "SELECT store_id FROM stores WHERE store_id = $StoreId;"
if ([string]::IsNullOrWhiteSpace($storeCheck)) {
    Write-Error "StoreId $StoreId not found. Create a store first or pass an existing storeId."
    exit 1
}

$suffix1 = (Get-Random -Maximum 999999).ToString("D6")
$suffix2 = (Get-Random -Maximum 999999).ToString("D6")

Write-Host "`n1) Sign up reviewer customer"
$reviewerBody = New-CustomerSignupBody "reviewer$suffix1@test.com" "reviewer$suffix1" "reviewer$suffix1" $Password
$reviewerResp = Invoke-Api -Method Post -Url "$BaseUrl/api/customers/auth/signup" -Headers @{ "Content-Type" = "application/json" } -Body $reviewerBody
$reviewerResp | ConvertTo-Json -Depth 10
$reviewerId = $reviewerResp.data.customerId
$reviewerEmail = $reviewerResp.data.email
$reviewerWallet = $reviewerResp.data.walletAddress

Write-Host "`n2) Sign up liker customer"
$likerBody = New-CustomerSignupBody "liker$suffix2@test.com" "liker$suffix2" "liker$suffix2" $Password
$likerResp = Invoke-Api -Method Post -Url "$BaseUrl/api/customers/auth/signup" -Headers @{ "Content-Type" = "application/json" } -Body $likerBody
$likerResp | ConvertTo-Json -Depth 10
$likerId = $likerResp.data.customerId
$likerEmail = $likerResp.data.email
$likerWallet = $likerResp.data.walletAddress

Write-Host "`n3) Login reviewer/liker to get JWT"
$reviewerLoginBody = @{ email = $reviewerEmail; password = $Password } | ConvertTo-Json
$reviewerLoginResp = Invoke-Api -Method Post -Url "$BaseUrl/api/customers/auth/login" -Headers @{ "Content-Type" = "application/json" } -Body $reviewerLoginBody
$reviewerLoginResp | ConvertTo-Json -Depth 5
$reviewerToken = $reviewerLoginResp.data.accessToken

$likerLoginBody = @{ email = $likerEmail; password = $Password } | ConvertTo-Json
$likerLoginResp = Invoke-Api -Method Post -Url "$BaseUrl/api/customers/auth/login" -Headers @{ "Content-Type" = "application/json" } -Body $likerLoginBody
$likerLoginResp | ConvertTo-Json -Depth 5
$likerToken = $likerLoginResp.data.accessToken

Write-Host "`n3-1) Update reviewer/liker wallet addresses (optional)"
if (-not [string]::IsNullOrWhiteSpace($ReviewerWalletAddress)) {
    $updateReviewer = Invoke-Api -Method Post -Url "$BaseUrl/api/customers/me/wallet/address" `
        -Headers @{ "Authorization" = "Bearer $reviewerToken"; "Content-Type" = "application/json" } `
        -Body (@{ walletAddress = $ReviewerWalletAddress } | ConvertTo-Json)
    $updateReviewer | ConvertTo-Json -Depth 5
    $reviewerWallet = $ReviewerWalletAddress
}
if (-not [string]::IsNullOrWhiteSpace($LikerWalletAddress)) {
    $updateLiker = Invoke-Api -Method Post -Url "$BaseUrl/api/customers/me/wallet/address" `
        -Headers @{ "Authorization" = "Bearer $likerToken"; "Content-Type" = "application/json" } `
        -Body (@{ walletAddress = $LikerWalletAddress } | ConvertTo-Json)
    $updateLiker | ConvertTo-Json -Depth 5
    $likerWallet = $LikerWalletAddress
}

Write-Host "`n4) Create reviewer order (DELIVERED, agreed)"
$reviewerOrderRaw = docker exec -i $DbContainer psql -U $DbUser -d $DbName -t -A -q -c "INSERT INTO orders (store_id, customer_id, order_amount, order_status, review_contract_agreed, delivered_at, reward_pool, like_quota, created_at, updated_at) VALUES ($StoreId, $reviewerId, 12000, 'DELIVERED', true, now(), 300, 3, now(), now()) RETURNING order_id;"
$reviewerOrderId = [regex]::Match($reviewerOrderRaw.Trim(), "\d+").Value
if ([string]::IsNullOrWhiteSpace($reviewerOrderId)) { Write-Error "Failed to parse reviewer order_id"; exit 1 }
Write-Host "Reviewer orderId: $reviewerOrderId"

Write-Host "`n5) Call POST /api/contracts (create review contract)"
$idemContract = "idem-" + ([guid]::NewGuid().ToString("N"))
$contractResp = Invoke-Api -Method Post -Url "$BaseUrl/api/contracts" `
    -Headers @{ "Authorization" = "Bearer $reviewerToken"; "Idempotency-Key" = $idemContract; "Content-Type" = "application/json" } `
    -Body (@{ orderId = [int]$reviewerOrderId } | ConvertTo-Json)
$contractResp | ConvertTo-Json -Depth 10
$reviewId = $contractResp.data.contractId
if ([string]::IsNullOrWhiteSpace($reviewId)) { Write-Error "Failed to get contractId"; exit 1 }
Write-Host "Review contractId(reviewId): $reviewId"

Write-Host "`n6) Call POST /api/reviews (write review)"
$reviewBody = @{
    orderId = [int]$reviewerOrderId
    reviewContent = "E2E review $suffix1"
    rating = 5
    images = @(
        @{ imageUrl = "https://example.com/review1.jpg"; sortOrder = 1 }
    )
} | ConvertTo-Json -Depth 5
$reviewResp = Invoke-Api -Method Post -Url "$BaseUrl/api/reviews" `
    -Headers @{ "Authorization" = "Bearer $reviewerToken"; "Content-Type" = "application/json" } `
    -Body $reviewBody
$reviewResp | ConvertTo-Json -Depth 10

Write-Host "`n7) Create liker order for like quota"
$likerOrderRaw = docker exec -i $DbContainer psql -U $DbUser -d $DbName -t -A -q -c "INSERT INTO orders (store_id, customer_id, order_amount, order_status, review_contract_agreed, delivered_at, reward_pool, like_quota, created_at, updated_at) VALUES ($StoreId, $likerId, 8000, 'DELIVERED', true, now(), 300, 3, now(), now()) RETURNING order_id;"
$likerOrderId = [regex]::Match($likerOrderRaw.Trim(), "\d+").Value
if ([string]::IsNullOrWhiteSpace($likerOrderId)) { Write-Error "Failed to parse liker order_id"; exit 1 }
Write-Host "Liker orderId: $likerOrderId"

Write-Host "`n8) Call POST /api/reviews/$reviewId/likes"
$idemLike = "idem-like-" + ([guid]::NewGuid().ToString("N"))
$likeResp = Invoke-Api -Method Post -Url "$BaseUrl/api/reviews/$reviewId/likes" `
    -Headers @{ "Authorization" = "Bearer $likerToken"; "Idempotency-Key" = $idemLike; "Content-Type" = "application/json" } `
    -Body (@{ orderId = [int]$likerOrderId } | ConvertTo-Json)
$likeResp | ConvertTo-Json -Depth 10

Write-Host "`n9) Check token balance onchain (balanceOf)"
& "$PSScriptRoot\test_balance_of.ps1" -RpcUrl $RpcUrl -TokenAddress $TokenAddress -WalletAddress $reviewerWallet
& "$PSScriptRoot\test_balance_of.ps1" -RpcUrl $RpcUrl -TokenAddress $TokenAddress -WalletAddress $likerWallet

Write-Host "`n10) Wait $WaitSeconds seconds and re-check balances"
Start-Sleep -Seconds $WaitSeconds
& "$PSScriptRoot\test_balance_of.ps1" -RpcUrl $RpcUrl -TokenAddress $TokenAddress -WalletAddress $reviewerWallet
& "$PSScriptRoot\test_balance_of.ps1" -RpcUrl $RpcUrl -TokenAddress $TokenAddress -WalletAddress $likerWallet

Write-Host "`nReviewer wallet: $reviewerWallet"
Write-Host "Liker wallet:    $likerWallet"
