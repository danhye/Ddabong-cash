param(
  [string]$BaseUrl = "http://localhost:8080",
  [string]$Email,
  [string]$Password,
  [int]$AccountId,
  [string]$AccountNo,
  [string]$BankCode = "",
  [int]$ExchangeAmount = 1,
  [string]$Status = "",
  [string]$IdempotencyKey = ""
)

function Invoke-Api([string]$Method, [string]$Url, [hashtable]$Headers, [object]$Body) {
  try {
    if ($null -ne $Body) {
      return Invoke-RestMethod -Method $Method -Uri $Url -Headers $Headers `
        -Body ($Body | ConvertTo-Json -Depth 10) -ContentType "application/json"
    } else {
      return Invoke-RestMethod -Method $Method -Uri $Url -Headers $Headers
    }
  } catch {
    $resp = $_.Exception.Response
    if ($resp -and $resp.GetResponseStream()) {
      $body = (New-Object System.IO.StreamReader($resp.GetResponseStream())).ReadToEnd()
      Write-Host "HTTP $($resp.StatusCode.value__) $($resp.StatusDescription)"
      Write-Host $body
    } else {
      Write-Host $_.Exception.Message
    }
    throw
  }
}

if (-not $Email -or -not $Password) {
  Write-Host "Usage:"
  Write-Host "  .\scripts\test_exchange_e2e.ps1 -Email `"<email>`" -Password `"<password>`" [-AccountId <id>] [-ExchangeAmount 200]"
  Write-Host "  Optional: -AccountNo `"<accountNo>`" -BankCode `"<bankCode>`" (required if no account registered)"
  exit 1
}

if (-not $IdempotencyKey) {
  $IdempotencyKey = "exch-" + [Guid]::NewGuid().ToString("N").Substring(0, 16)
}

Write-Host "1) Login customer"
$loginBody = @{ email = $Email; password = $Password }
$loginResp = Invoke-Api "Post" "$BaseUrl/api/customers/auth/login" @{} $loginBody
$accessToken = $loginResp.data.accessToken
if (-not $accessToken) { throw "Failed to get access token." }

$authHeaders = @{
  "Authorization" = "Bearer $accessToken"
}

Write-Host "1-0) Check account (if missing, register)"
$accountResp = $null
try {
  $accountResp = Invoke-Api "Get" "$BaseUrl/api/customers/me/account" $authHeaders $null
} catch {
  # ignore, handled below
}

if (-not $accountResp -and $AccountNo) {
  Write-Host "Account not found. Registering account..."
  if (-not $BankCode -and $AccountNo.Length -ge 3) {
    $BankCode = $AccountNo.Substring(0, 3)
  }
  $authReqBody = @{
    accountNo = $AccountNo
    bankCode = $BankCode
  }
  $authReqResp = Invoke-Api "Post" "$BaseUrl/api/customers/me/account/auth" $authHeaders $authReqBody
  $authCode = $authReqResp.data.authCode
  if (-not $authCode) { throw "Failed to get auth code from auth request." }

  $confirmBody = @{
    accountNo = $AccountNo
    authCode = $authCode
  }
  $accountResp = Invoke-Api "Post" "$BaseUrl/api/customers/me/account" $authHeaders $confirmBody
  Write-Host ($accountResp | ConvertTo-Json -Depth 10)
} elseif (-not $accountResp) {
  Write-Host "Account not found and no AccountNo provided. Please pass -AccountNo and -BankCode."
  exit 1
}

if (-not $AccountId -and $accountResp -and $accountResp.data.accountId) {
  $AccountId = [int]$accountResp.data.accountId
  Write-Host "Using accountId from profile: $AccountId"
}

if (-not $AccountId) {
  Write-Host "AccountId is required (use -AccountId or register account)."
  exit 1
}

Write-Host "2) Check wallet balance (before)"
$walletResp = Invoke-Api "Get" "$BaseUrl/api/customers/me/wallet" $authHeaders $null
Write-Host ($walletResp | ConvertTo-Json -Depth 10)

Write-Host "3) Request exchange"
$exchangeHeaders = @{
  "Authorization" = "Bearer $accessToken"
  "Idempotency-Key" = $IdempotencyKey
}
$exchangeBody = @{
  exchangeAmount = $ExchangeAmount
  accountId = $AccountId
}
$exchangeResp = Invoke-Api "Post" "$BaseUrl/api/exchanges" $exchangeHeaders $exchangeBody
Write-Host ($exchangeResp | ConvertTo-Json -Depth 10)

Write-Host "4) Check exchange history"
$qs = ""
if ($Status) {
  $qs = "?status=$Status"
}
$historyResp = Invoke-Api "Get" "$BaseUrl/api/exchanges/me$qs" $authHeaders $null
Write-Host ($historyResp | ConvertTo-Json -Depth 10)

Write-Host "5) Check wallet balance (after)"
$walletAfter = Invoke-Api "Get" "$BaseUrl/api/customers/me/wallet" $authHeaders $null
Write-Host ($walletAfter | ConvertTo-Json -Depth 10)

Write-Host "Done. Idempotency-Key: $IdempotencyKey"
