$ErrorActionPreference = 'Stop'
$versions = @{ main = '0d7616202eec86fc3bcc81af898bcc5c132f75dc'; pr = '88afdd2013899ab9d7efb9de00225c0f59ee3721'; new = 'HEAD' }
$root = "$env:RUNNER_TEMP\msvc"
foreach ($name in 'main', 'pr', 'new') {
    git worktree add -q --detach "$root\cc-$name" $versions[$name]
    $app = "$root\app-$name"
    New-Item -ItemType Directory -Force "$app\src" | Out-Null
    Copy-Item ci-msvc\src\main.rs "$app\src\main.rs"
    @"
[package]
name = "app"
version = "0.1.0"
edition = "2021"

[dependencies]
cc = { path = "../cc-$name", features = ["parallel"] }

[workspace]
"@ | Set-Content "$app\Cargo.toml"
    cargo build -q --manifest-path "$app\Cargo.toml"
    if ($LASTEXITCODE) { throw "build $name" }
}

$env:NUM_JOBS = '16'
$runs = 60
foreach ($cflags in '', '-Zi', '-FAs', '-FR') {
    foreach ($name in 'main', 'pr', 'new') {
        $env:CFLAGS = $cflags
        $bad = 0
        $lost = 0
        for ($i = 0; $i -lt $runs; $i++) {
            $out = "$root\out\$name$cflags\$i"
            New-Item -ItemType Directory -Force $out | Out-Null
            Push-Location $out
            $line = & "$root\app-$name\target\debug\app.exe" $out | Select-Object -Last 1
            Pop-Location
            if ($LASTEXITCODE) { throw "run $name $cflags" }
            if ($line) {
                $bad++
                $lost += ($line -split ' ').Count
            }
        }
        "CFLAGS='$cflags' $name : $bad/$runs runs lost flags, $lost flags lost in total"
    }
}
