param(
    [string]$RpcUrl = "https://eth-sepolia.g.alchemy.com/v2/YOUR_API_KEY",
    [string]$TokenAddress,
    [string]$WalletAddress
)

if ([string]::IsNullOrWhiteSpace($TokenAddress) -or [string]::IsNullOrWhiteSpace($WalletAddress)) {
    Write-Error "Usage: .\\scripts\\test_balance_of.ps1 -RpcUrl <rpc> -TokenAddress 0x... -WalletAddress 0x..."
    exit 1
}

function PadAddress([string]$addr) {
    $a = $addr.ToLower().Replace("0x","")
    return $a.PadLeft(64, "0")
}

function EthCall([string]$to, [string]$data) {
    $body = @{
        jsonrpc = "2.0"
        id = 1
        method = "eth_call"
        params = @(
            @{ to = $to; data = $data },
            "latest"
        )
    } | ConvertTo-Json -Compress
    return Invoke-RestMethod -Method Post -Uri $RpcUrl -ContentType "application/json" -Body $body
}

function HexToBigInt([string]$hex) {
    if ([string]::IsNullOrWhiteSpace($hex) -or $hex -eq "0x") {
        return [System.Numerics.BigInteger]::Zero
    }
    $h = $hex.Replace("0x","")
    return [System.Numerics.BigInteger]::Parse("0" + $h, [System.Globalization.NumberStyles]::AllowHexSpecifier)
}

function FormatAmount([System.Numerics.BigInteger]$value, [int]$decimals) {
    $s = $value.ToString()
    if ($decimals -le 0) { return $s }
    if ($s.Length -le $decimals) {
        return "0." + $s.PadLeft($decimals, "0")
    }
    $intPart = $s.Substring(0, $s.Length - $decimals)
    $fracPart = $s.Substring($s.Length - $decimals)
    return "$intPart.$fracPart"
}

$balanceOfSelector = "0x70a08231"
$decimalsSelector = "0x313ce567"

Write-Host "Token: $TokenAddress"
Write-Host "Wallet: $WalletAddress"

$decimalsResp = EthCall -to $TokenAddress -data $decimalsSelector
if ($decimalsResp.error) {
    Write-Host "decimals() call error: $($decimalsResp.error.message)"
    $decimals = 0
} else {
    $decimals = [int](HexToBigInt $decimalsResp.result)
}
Write-Host "Decimals: $decimals"

$data = $balanceOfSelector + (PadAddress $WalletAddress)
$balResp = EthCall -to $TokenAddress -data $data
if ($balResp.error) {
    Write-Error "balanceOf call error: $($balResp.error.message)"
    exit 1
}
$raw = HexToBigInt $balResp.result
Write-Host "Raw balance: $raw"
Write-Host "Human balance: $(FormatAmount $raw $decimals)"
