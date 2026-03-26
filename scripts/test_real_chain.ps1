param(
    [string]$BaseUrl = "http://localhost:8080",
    [string]$CustomerToken = "",
    [string]$BusinessToken = "",
    [int]$CustomerId = 0,
    [int]$StoreId = 1,
    [string]$DbContainer = "db"
)

if ([string]::IsNullOrWhiteSpace($CustomerToken)) {
    Write-Error "CustomerToken is required. Pass -CustomerToken 'eyJ...'"
    exit 1
}
if ($CustomerId -le 0) {
    Write-Error "CustomerId is required. Pass -CustomerId <id>"
    exit 1
}

$CustomerToken = $CustomerToken.Trim()
$BusinessToken = $BusinessToken.Trim()

Write-Host "1) Cleanup old review/blockchain records"
docker exec -i $DbContainer psql -U postgres -d a108 -v ON_ERROR_STOP=1 -c "DELETE FROM blockchain_transactions; DELETE FROM reviews;"

Write-Host "`n2) Create new order eligible for review contract"
$orderRaw = docker exec -i $DbContainer psql -U postgres -d a108 -t -A -q -c "INSERT INTO orders (store_id, customer_id, order_amount, order_status, review_contract_agreed, delivered_at, reward_pool, like_quota, created_at, updated_at) VALUES ($StoreId, $CustomerId, 12000, 'DELIVERED', true, now(), 300, 3, now(), now()) RETURNING order_id;"
$orderRaw = $orderRaw.Trim()
$orderId = [regex]::Match($orderRaw, "\d+").Value
if ([string]::IsNullOrWhiteSpace($orderId)) {
    Write-Error "Failed to parse order_id from: $orderRaw"
    exit 1
}
Write-Host "New order_id: $orderId"

Write-Host "`n3) Call POST /api/contracts"
$idemKey = "idem-real-" + ([guid]::NewGuid().ToString("N"))
Write-Host "Idempotency-Key: $idemKey"
$createResp = $null
try {
    $createResp = Invoke-RestMethod -Method Post -Uri "$BaseUrl/api/contracts" `
        -Headers @{
            "Authorization" = "Bearer $CustomerToken"
            "Idempotency-Key" = $idemKey
            "Content-Type" = "application/json"
        } `
        -Body (@{ orderId = [int]$orderId } | ConvertTo-Json)
    $createResp | ConvertTo-Json -Depth 10
} catch {
    Write-Host "Create failed:"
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

$txHash = $createResp.data.blockchainTxHash
Write-Host "`nTxHash: $txHash"

Write-Host "`n4) Verify DB stored tx_hash"
docker exec -i $DbContainer psql -U postgres -d a108 -c "SELECT blockchain_transaction_id, tx_hash, contract_address, tx_type, reference_id, created_at FROM blockchain_transactions ORDER BY blockchain_transaction_id DESC LIMIT 1;"

Write-Host "`n5) Call onchain info API"
$contractId = $createResp.data.contractId
$onchainToken = if (-not [string]::IsNullOrWhiteSpace($BusinessToken)) { $BusinessToken } else { $CustomerToken }
Invoke-RestMethod -Method Get -Uri "$BaseUrl/api/contracts/${contractId}/onchain" `
    -Headers @{ "Authorization" = "Bearer $onchainToken" } | ConvertTo-Json -Depth 10

Write-Host "`n6) Check on Etherscan"
Write-Host "https://sepolia.etherscan.io/tx/$txHash"
