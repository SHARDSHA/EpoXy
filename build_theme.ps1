$ErrorActionPreference = "Stop"

# Builds theme.css from theme.src.css by embedding the fonts as base64.
# Run from the theme folder: powershell -ExecutionPolicy Bypass -File .\build_theme.ps1

$themeDir = $PSScriptRoot
$source   = Join-Path $themeDir "theme.src.css"
$output   = Join-Path $themeDir "theme.css"
$fontsDir = Join-Path $themeDir "fonts"

# (font-family name, file name, font-weight, MIME subtype, CSS format)
$families = @(
    @("TW LM Roman 10",         "lmroman10-regular.otf",      400, "otf", "opentype"),
    @("TW LM Roman Caps 10",    "lmromancaps10-regular.otf",  400, "otf", "opentype"),
    @("TW LM Roman Dunhill 10", "lmromandunh10-regular.otf",  400, "otf", "opentype"),
    @("TW LM Roman Slanted 12", "lmromanslant12-regular.otf", 400, "otf", "opentype"),
    @("TW LM Mono 10",          "lmmono10-regular.otf",       400, "otf", "opentype"),
    @("TW Mono",                "IBMPlexMono-Regular.ttf",    400, "ttf", "truetype")
)

if (-not (Test-Path $source)) { throw "theme.src.css not found in $themeDir" }

$blocks = foreach ($f in $families) {
    $path = Join-Path $fontsDir $f[1]
    if (-not (Test-Path $path)) { throw "Missing font file: $path" }
    $data = [Convert]::ToBase64String([IO.File]::ReadAllBytes($path))
    "@font-face {`n  font-family: `"$($f[0])`";`n  src: url(`"data:font/$($f[3]);base64,$data`") format(`"$($f[4])`");`n  font-weight: $($f[2]);`n  font-style: normal;`n}`n"
}

$generated = "/* FONTS START */`n" + ($blocks -join "`n") + "/* FONTS END */"

$css = [IO.File]::ReadAllText($source, [Text.Encoding]::UTF8)
$pattern = '(?s)/\* FONTS START \*/.*?/\* FONTS END \*/'
if (-not [regex]::IsMatch($css, $pattern)) { throw "FONTS START / FONTS END markers not found in theme.src.css" }

$css = [regex]::Replace($css, $pattern, { param($m) $generated })
[IO.File]::WriteAllText($output, $css, (New-Object Text.UTF8Encoding $false))

Write-Host "theme.css generated with $($families.Count) embedded fonts."
