param(
    [string]$BaseUrl = "http://localhost:8080",
    [string]$CustomerToken = "",
    [string]$BusinessToken = "",
    [int]$StoreId = 1
)

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

if ([string]::IsNullOrWhiteSpace($CustomerToken)) {
    Write-Error "CustomerToken is required. Pass -CustomerToken 'eyJ...'"
    exit 1
}

$CustomerToken = $CustomerToken.Trim()
$BusinessToken = $BusinessToken.Trim()

Write-Host "1) Get customer wallet balance"
Invoke-RestMethod -Method Get -Uri "$BaseUrl/api/customers/me/wallet" `
    -Headers @{ Authorization = "Bearer $CustomerToken" } | ConvertTo-Json -Depth 10

Write-Host "`n2) Get customer reward history (all)"
Invoke-RestMethod -Method Get -Uri "$BaseUrl/api/customers/me/rewards?page=0&size=20" `
    -Headers @{ Authorization = "Bearer $CustomerToken" } | ConvertTo-Json -Depth 10

Write-Host "`n3) Get customer reward history (rewardType=REVIEWER)"
Invoke-RestMethod -Method Get -Uri "$BaseUrl/api/customers/me/rewards?rewardType=REVIEWER&page=0&size=20" `
    -Headers @{ Authorization = "Bearer $CustomerToken" } | ConvertTo-Json -Depth 10

Write-Host "`n4) Get customer wallet transactions (all)"
Invoke-RestMethod -Method Get -Uri "$BaseUrl/api/customers/me/wallet/transactions?page=0&size=20" `
    -Headers @{ Authorization = "Bearer $CustomerToken" } | ConvertTo-Json -Depth 10

Write-Host "`n5) Get customer wallet transactions (txType=REWARD)"
Invoke-RestMethod -Method Get -Uri "$BaseUrl/api/customers/me/wallet/transactions?txType=REWARD&page=0&size=20" `
    -Headers @{ Authorization = "Bearer $CustomerToken" } | ConvertTo-Json -Depth 10

if (-not [string]::IsNullOrWhiteSpace($BusinessToken)) {
    Write-Host "`n6) Get business reward summary (all stores)"
    Invoke-RestMethod -Method Get -Uri "$BaseUrl/api/businesses/me/rewards?page=0&size=20" `
        -Headers @{ Authorization = "Bearer $BusinessToken" } | ConvertTo-Json -Depth 10

    Write-Host "`n7) Get business reward summary (storeId=$StoreId)"
    Invoke-RestMethod -Method Get -Uri "$BaseUrl/api/businesses/me/rewards?storeId=$StoreId&page=0&size=20" `
        -Headers @{ Authorization = "Bearer $BusinessToken" } | ConvertTo-Json -Depth 10
} else {
    Write-Host "`n6) BusinessToken not provided - skip business reward summary"
}
