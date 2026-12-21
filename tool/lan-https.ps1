#requires -Version 7.2
using namespace System.Security.Cryptography
using namespace System.Security.Cryptography.X509Certificates

# A single-use signing key and one IP-bound TLS identity. Only the public
# certificate is saved. Neither Windows nor any phone is enrolled here.
param([Parameter(Mandatory)][ipaddress]$Address)
$ErrorActionPreference = 'Stop'
if ($Address.AddressFamily -ne [Net.Sockets.AddressFamily]::InterNetwork -or
    $Address.ToString() -notmatch '^(10\.|192\.168\.|172\.(1[6-9]|2[0-9]|3[01])\.)') {
    throw 'Use the private Wi-Fi IPv4 address.'
}
if (!(Test-Path "$PSScriptRoot/../client/build/tilt/main.dart.js")) {
    throw 'Build the tilt web app first. See README.md.'
}
$now = [DateTimeOffset]::UtcNow
$start = $now.AddMinutes(-10)
$id = [Convert]::ToHexString([RandomNumberGenerator]::GetBytes(4))
$caKey = [ECDsa]::Create([ECCurve+NamedCurves]::nistP256)
$serverKey = [ECDsa]::Create([ECCurve+NamedCurves]::nistP256)
try {
    $caRequest = [CertificateRequest]::new("CN=Torch Together LAN $id", $caKey, [HashAlgorithmName]::SHA256)
    $caRequest.CertificateExtensions.Add([X509BasicConstraintsExtension]::new($true,$true,0,$true))
    $caRequest.CertificateExtensions.Add([X509KeyUsageExtension]::new([X509KeyUsageFlags]::KeyCertSign,$true))
    $caRequest.CertificateExtensions.Add([X509SubjectKeyIdentifierExtension]::new($caRequest.PublicKey,$false))
    $ca = $caRequest.CreateSelfSigned($start,$now.AddHours(4))

    $request = [CertificateRequest]::new("CN=$Address", $serverKey, [HashAlgorithmName]::SHA256)
    $names = [SubjectAlternativeNameBuilder]::new()
    $names.AddIpAddress($Address)
    $request.CertificateExtensions.Add($names.Build())
    $request.CertificateExtensions.Add([X509BasicConstraintsExtension]::new($false,$false,0,$true))
    $request.CertificateExtensions.Add([X509KeyUsageExtension]::new([X509KeyUsageFlags]::DigitalSignature,$true))
    $usage = [OidCollection]::new()
    [void]$usage.Add([Oid]::new('1.3.6.1.5.5.7.3.1'))
    $request.CertificateExtensions.Add([X509EnhancedKeyUsageExtension]::new($usage,$false))
    $leaf = $request.Create($ca,$start,$now.AddHours(3),[RandomNumberGenerator]::GetBytes(16))
    $cert = [ECDsaCertificateExtensions]::CopyWithPrivateKey($leaf,$serverKey)
    $pfx = [Convert]::ToBase64String($cert.Export([X509ContentType]::Pfx,''))
    $publicPath = Join-Path $env:TEMP "Torch-LAN-$id.crt"
    [IO.File]::WriteAllBytes($publicPath,$ca.RawData)
    Write-Host "Public phone certificate: $publicPath"
    Write-Host 'SHA256:' $ca.GetCertHashString([HashAlgorithmName]::SHA256)
} finally {
    $caKey.Dispose()
    $serverKey.Dispose()
    if ($ca) { $ca.Dispose() }
    if ($leaf) { $leaf.Dispose() }
    if ($cert) { $cert.Dispose() }
}
$pfx | node "$PSScriptRoot/lan.cjs" $Address tls
exit $LASTEXITCODE
