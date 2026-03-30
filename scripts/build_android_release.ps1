param(
    [ValidateSet("apk", "appbundle", "both")]
    [string]$Artifact = "both"
)

$ErrorActionPreference = "Stop"
$targets = "android-arm,android-arm64"
$builds = switch ($Artifact) {
    "apk" { @("apk") }
    "appbundle" { @("appbundle") }
    default { @("apk", "appbundle") }
}

foreach ($build in $builds) {
    Write-Host "Building Android $build release for $targets"
    & flutter build $build --release --target-platform $targets
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }
}
