# One short-lived, non-CA test identity. Private material is piped to Node only.
param([Parameter(Mandatory)][ipaddress]$Address)
$ErrorActionPreference='Stop'
$ecdsa=[Security.Cryptography.ECDsa]::Create([Security.Cryptography.ECCurve+NamedCurves]::nistP256)
$request=[Security.Cryptography.X509Certificates.CertificateRequest]::new("CN=$Address",$ecdsa,[Security.Cryptography.HashAlgorithmName]::SHA256)
$names=[Security.Cryptography.X509Certificates.SubjectAlternativeNameBuilder]::new()
$names.AddIpAddress($Address)
$request.CertificateExtensions.Add($names.Build())
$request.CertificateExtensions.Add([Security.Cryptography.X509Certificates.X509BasicConstraintsExtension]::new($false,$false,0,$true))
$usage=[Security.Cryptography.OidCollection]::new()
[void]$usage.Add([Security.Cryptography.Oid]::new('1.3.6.1.5.5.7.3.1'))
$request.CertificateExtensions.Add([Security.Cryptography.X509Certificates.X509EnhancedKeyUsageExtension]::new($usage,$false))
$now=[DateTimeOffset]::UtcNow
$cert=$request.CreateSelfSigned($now.AddMinutes(-5),$now.AddHours(3))
[IO.File]::WriteAllBytes((Join-Path $env:TEMP "torch-$Address.cer"),$cert.RawData)
Write-Host "Local TLS certificate SHA256" $cert.GetCertHashString([Security.Cryptography.HashAlgorithmName]::SHA256)
[Convert]::ToBase64String($cert.Export([Security.Cryptography.X509Certificates.X509ContentType]::Pfx,'')) | node "$PSScriptRoot/lan.cjs" $Address tls
