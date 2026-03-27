param(
    [string]$BaseUrl = "http://localhost:8080",
    [string]$CustomerToken = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VySWQiOjEsInN1YiI6IjEiLCJleHAiOjIwODk2OTk2MTIsImlhdCI6MTc3NDMzOTYxMn0.Xc4CYd0xj5tKnj6ukR-xc7kGjX2NCNLRdDyklw1JIME",
    [string]$BusinessToken = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VySWQiOjIsInN1YiI6IjIiLCJleHAiOjIwODk2OTk2NzQsImlhdCI6MTc3NDMzOTY3NH0.xHeYRpR3KRzuwQmEstZ3-1-WIZ2YFZU8R-9UW53dsv4",
    [int]$OrderIdForCreate = 1,
    [int]$ContractId = 1,
    [int]$StoreId = 1
)

if ([string]::IsNullOrWhiteSpace($CustomerToken)) {
    Write-Error "CustomerToken is required. Pass -CustomerToken 'eyJ...'"
    exit 1
}
if ([string]::IsNullOrWhiteSpace($BusinessToken)) {
    Write-Error "BusinessToken is required. Pass -BusinessToken 'eyJ...'"
    exit 1
}

Write-Host "1) Create review contract"
$createdContractId = $null
try {
    $createResp = Invoke-RestMethod -Method Post -Uri "$BaseUrl/api/contracts" `
        -Headers @{
            "Authorization" = "Bearer $CustomerToken"
            "Idempotency-Key" = "idem-ps-001"
            "Content-Type" = "application/json"
        } `
        -Body (@{ orderId = $OrderIdForCreate } | ConvertTo-Json)
    $createResp | ConvertTo-Json -Depth 10
    $createdContractId = $createResp.data.contractId
} catch {
    Write-Host "Create failed:"
    if ($_.Exception.Response -and $_.Exception.Response.GetResponseStream()) {
        $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
        $reader.ReadToEnd()
    } else {
        $_.Exception.Message
    }
}

Write-Host "`n2) Get review contract detail"
$detailId = $ContractId
if ($createdContractId) { $detailId = $createdContractId }
try {
    Invoke-RestMethod -Method Get -Uri "$BaseUrl/api/contracts/${detailId}" `
        -Headers @{ "Authorization" = "Bearer $CustomerToken" } | ConvertTo-Json -Depth 10
} catch {
    Write-Host "Detail failed:"
    if ($_.Exception.Response -and $_.Exception.Response.GetResponseStream()) {
        $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
        $reader.ReadToEnd()
    } else {
        $_.Exception.Message
    }
}

Write-Host "`n3) Get customer review contract list"
Invoke-RestMethod -Method Get -Uri "$BaseUrl/api/contracts?page=0&size=20" `
    -Headers @{ "Authorization" = "Bearer $CustomerToken" } | ConvertTo-Json -Depth 10

Write-Host "`n4) Get store review contract list"
Invoke-RestMethod -Method Get -Uri "$BaseUrl/api/contracts/stores/${StoreId}?page=0&size=20" `
    -Headers @{ "Authorization" = "Bearer $BusinessToken" } | ConvertTo-Json -Depth 10

Write-Host "`n5) Get onchain info"
$onchainId = $detailId
try {
    Invoke-RestMethod -Method Get -Uri "$BaseUrl/api/contracts/${onchainId}/onchain" `
        -Headers @{ "Authorization" = "Bearer $CustomerToken" } | ConvertTo-Json -Depth 10
} catch {
    Write-Host "Onchain failed:"
    if ($_.Exception.Response -and $_.Exception.Response.GetResponseStream()) {
        $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
        $reader.ReadToEnd()
    } else {
        $_.Exception.Message
    }
}
