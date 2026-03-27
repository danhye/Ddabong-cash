param(
    [string]$BaseUrl = "http://localhost:8080",
    [string]$DbContainer = "db",
    [string]$Password = "password1234!"
)

$suffix = (Get-Random -Maximum 999999).ToString("D6")
$email = "cust$suffix@test.com"
$name = "user$suffix"
$nickname = "nick$suffix"

$body = @{
    email = $email
    password = $Password
    name = $name
    nickname = $nickname
    phone1 = "010"
    phone2 = "1234"
    phone3 = "5678"
    defaultAddress = "seoul"
    detailAddress = "detail"
} | ConvertTo-Json

Write-Host "1) Sign up customer ($email)"
$resp = Invoke-RestMethod -Method Post -Uri "$BaseUrl/api/customers/auth/signup" `
    -Headers @{ "Content-Type" = "application/json" } `
    -Body $body
$resp | ConvertTo-Json -Depth 10

$customerId = $resp.data.customerId
Write-Host "`n2) Verify wallet_private_key_enc stored (customerId=$customerId)"
docker exec -i $DbContainer psql -U postgres -d a108 -c "SELECT wallet_id, user_id, wallet_address, wallet_private_key_enc IS NOT NULL AS has_private_key FROM wallets WHERE user_id = $customerId;"
