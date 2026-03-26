param(
    [Parameter(Mandatory = $true)]
    [int]$UserId,
    [string]$Secret = "localSecretKeyForDevelopmentMinimum256BitsRequired!!",
    [int]$ExpiresInSeconds = 3600,
    [switch]$NeverExpire
)

function Base64UrlEncode([byte[]]$bytes) {
    $s = [Convert]::ToBase64String($bytes)
    $s = $s.TrimEnd('=').Replace('+', '-').Replace('/', '_')
    return $s
}

$header = @{ alg = "HS256"; typ = "JWT" } | ConvertTo-Json -Compress
$now = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
$expSeconds = if ($NeverExpire) { 60 * 60 * 24 * 365 * 10 } else { $ExpiresInSeconds }
$payload = @{
    userId = $UserId
    sub = "$UserId"
    iat = $now
    exp = $now + $expSeconds
} | ConvertTo-Json -Compress

$headerB64 = Base64UrlEncode([Text.Encoding]::UTF8.GetBytes($header))
$payloadB64 = Base64UrlEncode([Text.Encoding]::UTF8.GetBytes($payload))
$signingInput = "$headerB64.$payloadB64"

$hmac = New-Object System.Security.Cryptography.HMACSHA256
$hmac.Key = [Text.Encoding]::UTF8.GetBytes($Secret)
$sig = $hmac.ComputeHash([Text.Encoding]::UTF8.GetBytes($signingInput))
$sigB64 = Base64UrlEncode($sig)

$token = "$signingInput.$sigB64"
Write-Output $token
