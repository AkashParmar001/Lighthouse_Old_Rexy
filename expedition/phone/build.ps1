param([Parameter(Mandatory)][string]$Output)
$ErrorActionPreference='Stop'
function Invoke-BuildTool($exe) {
 & $exe @args
 if($LASTEXITCODE -ne 0){throw "$exe failed"}
}
$tools=Join-Path $env:ANDROID_HOME 'build-tools/36.0.0'
$android=Join-Path $env:ANDROID_HOME 'platforms/android-37.0/android.jar'
$bin=Join-Path $env:JAVA_HOME 'bin'
$work=Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path "$work/classes" | Out-Null
Push-Location $work
try {
 Invoke-BuildTool "$bin/javac.exe" -encoding UTF-8 -source 8 -target 8 -bootclasspath $android -d classes "$PSScriptRoot/Dive.java"
 Invoke-BuildTool "$bin/jar.exe" cf code.jar -C classes .
 Invoke-BuildTool "$tools/d8.bat" --lib $android --min-api 26 code.jar
 Invoke-BuildTool "$tools/aapt.exe" package -f -M "$PSScriptRoot/AndroidManifest.xml" -I $android -F base.apk
 Invoke-BuildTool "$tools/aapt.exe" add base.apk classes.dex
 Invoke-BuildTool "$tools/zipalign.exe" -f 4 base.apk aligned.apk
 $key=Join-Path (Split-Path $Output) 'luma-test.p12'
 if(!(Test-Path $key)){
  Invoke-BuildTool "$bin/keytool.exe" -genkeypair -keystore $key -alias luma -keyalg RSA -keysize 2048 -validity 365 -storepass android -dname 'CN=Luma Local Testing'
 }
 Invoke-BuildTool "$tools/apksigner.bat" sign --ks $key --ks-pass pass:android --out $Output aligned.apk
 Invoke-BuildTool "$tools/apksigner.bat" verify --verbose $Output
} finally {Pop-Location}
