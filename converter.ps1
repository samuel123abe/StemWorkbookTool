param(
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$TargetFiles
)

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SettingsPath = Join-Path $ScriptDir "settings.txt"
$OutRoot = Join-Path $ScriptDir "output"

# ============================================================================
# Default Settings (STEM Workbook for Kindle & Kobo - Horizontal Only)
# ============================================================================
$cfg = @{
    DO_EPUB                    = "1"
    DO_KEPUB                   = "1"
    DO_AZW3                    = "0"
    DO_KFX                     = "1"
    DO_MOBI                    = "0"
    DO_HTML                    = "0"
    DO_PDF_6                   = "1"
    DO_PDF_7                   = "1"
    DO_PDF_8                   = "1"
    DO_PDF_10                  = "1"
    DO_PDF_PHONE               = "0"
    DO_PDF_A5                  = "0"
    DO_PDF_B5                  = "0"
    DO_PDF_A4                  = "0"
    DO_PDF_CUSTOM              = "0"
    CUSTOM_PDF_LABEL           = "custom"
    CUSTOM_PDF_WIDTH           = "148"
    CUSTOM_PDF_HEIGHT          = "210"
    CUSTOM_PDF_MARGIN          = "12"
    CUSTOM_PDF_FONT            = "10"
    ANSWER_MODE                = "nextpage"
    ALSO_EXPORT_QUESTIONS_ONLY = "0"
    SHOW_HINT                  = "1"
    PAGE_BREAK_PER_PROBLEM     = "1"
    CHAPTER_PAGE_BREAK         = "1"
    USE_PANDOC_MATH            = "1"
    PDF_MATH_ENGINE            = "KATEX_AUTO"
    PDF_MATH_AUTOFIT           = "1"
    MATH_SCALE                 = "1.0"
    FONT_SIZE_OFFSET           = "0"
    MARGIN_OFFSET              = "0"
    FORCE_FONT_SIZE            = ""
    FORCE_MARGIN               = ""
    LINE_HEIGHT                = "1.65"
    FONT_PRESET                = "gothic"
    CUSTOM_FONT_FAMILY         = ""
    BOX_STYLE                  = "eink"
    GRAY_SHADING               = "0"
    PDF_THEME                  = "white"
    CODE_LINE_NUMBERS          = "0"
    PDF_PAGE_NUMBER            = "bottom-center"
    PDF_RUNNING_HEADER         = "1"
    COVER_IMAGE                = "AUTO"
    ADD_TITLE_PAGE             = "1"
    ADD_PDF_TOC                = "1"
    AUTHOR                     = ""
    SUBTITLE                   = ""
    ADD_COLOPHON               = "0"
    PUBLISHER                  = ""
    COLOPHON_DATE              = ""
    COLOPHON_NOTE              = ""
    MERGE_INTO_ONE_BOOK        = "0"
    MERGED_BOOK_TITLE          = ""
    INCLUDE_SUBFOLDERS         = "0"
}

function Read-TextAuto([string]$Path) {
    $bytes = [System.IO.File]::ReadAllBytes($Path)
    if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
        return [System.Text.Encoding]::UTF8.GetString($bytes, 3, $bytes.Length - 3)
    }
    try {
        $strictUtf8 = New-Object System.Text.UTF8Encoding($false, $true)
        return $strictUtf8.GetString($bytes)
    } catch {
        return [System.Text.Encoding]::GetEncoding(932).GetString($bytes)
    }
}

if (Test-Path -LiteralPath $SettingsPath) {
    $lines = (Read-TextAuto $SettingsPath) -split "`r?`n"
    foreach ($line in $lines) {
        $t = $line.Trim()
        if ($t -eq "" -or $t.StartsWith("#") -or $t.StartsWith(";")) { continue }
        $idx = $t.IndexOf("=")
        if ($idx -gt 0) {
            $k = $t.Substring(0, $idx).Trim().ToUpperInvariant()
            $v = $t.Substring($idx + 1).Trim()
            if ($cfg.ContainsKey($k)) { $cfg[$k] = $v }
        }
    }
}

function To-Int([string]$Val, [int]$Default) {
    $n = 0
    if ([int]::TryParse($Val, [ref]$n)) { return $n }
    return $Default
}

function To-Double([string]$Val, [double]$Default) {
    $d = 0.0
    if ([double]::TryParse($Val, [System.Globalization.NumberStyles]::Float, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$d)) { return $d }
    return $Default
}

function Fmt-Num([double]$Val) {
    return ([Math]::Round($Val, 2)).ToString("0.##", [System.Globalization.CultureInfo]::InvariantCulture)
}

function To-Bool([string]$Val) {
    return ($Val -eq "1" -or $Val -ieq "true" -or $Val -ieq "yes" -or $Val -ieq "on")
}

$doEpub         = To-Bool $cfg["DO_EPUB"]
$doKepub        = To-Bool $cfg["DO_KEPUB"]
$doAzw3         = To-Bool $cfg["DO_AZW3"]
$doKfx          = To-Bool $cfg["DO_KFX"]
$doMobi         = To-Bool $cfg["DO_MOBI"]
$doHtml         = To-Bool $cfg["DO_HTML"]

$doPdf6         = To-Bool $cfg["DO_PDF_6"]
$doPdf7         = To-Bool $cfg["DO_PDF_7"]
$doPdf8         = To-Bool $cfg["DO_PDF_8"]
$doPdf10        = To-Bool $cfg["DO_PDF_10"]
$doPdfPhone     = To-Bool $cfg["DO_PDF_PHONE"]
$doPdfA5        = To-Bool $cfg["DO_PDF_A5"]
$doPdfB5        = To-Bool $cfg["DO_PDF_B5"]
$doPdfA4        = To-Bool $cfg["DO_PDF_A4"]
$doPdfCustom    = To-Bool $cfg["DO_PDF_CUSTOM"]

$customLabel    = if ($cfg["CUSTOM_PDF_LABEL"] -ne "") { ($cfg["CUSTOM_PDF_LABEL"] -replace '[^0-9A-Za-z_\-]', '_') } else { "custom" }
$customW        = To-Int $cfg["CUSTOM_PDF_WIDTH"] 148
$customH        = To-Int $cfg["CUSTOM_PDF_HEIGHT"] 210
$customM        = To-Int $cfg["CUSTOM_PDF_MARGIN"] 12
$customF        = To-Int $cfg["CUSTOM_PDF_FONT"] 10

$answerMode     = $cfg["ANSWER_MODE"].ToLowerInvariant()
if ($answerMode -notin @("nextpage", "end_of_book", "end_of_chapter", "inline", "hide")) { $answerMode = "nextpage" }
$alsoQOnly      = To-Bool $cfg["ALSO_EXPORT_QUESTIONS_ONLY"]
$showHint       = To-Bool $cfg["SHOW_HINT"]
$pbPerProblem   = To-Bool $cfg["PAGE_BREAK_PER_PROBLEM"]
$chapBreak      = To-Bool $cfg["CHAPTER_PAGE_BREAK"]

$usePandocMath  = To-Bool $cfg["USE_PANDOC_MATH"]
$pdfMathEngine  = $cfg["PDF_MATH_ENGINE"].ToUpperInvariant()
$pdfMathAutofit = To-Bool $cfg["PDF_MATH_AUTOFIT"]
$mathScale      = if ($cfg["MATH_SCALE"] -ne "") { $cfg["MATH_SCALE"] } else { "1.0" }

$fontOffset     = To-Int $cfg["FONT_SIZE_OFFSET"] 0
$marginOff      = To-Int $cfg["MARGIN_OFFSET"] 0
$forceFont      = $cfg["FORCE_FONT_SIZE"]
$forceMargin    = $cfg["FORCE_MARGIN"]
$lineHeight     = if ($cfg["LINE_HEIGHT"] -ne "") { $cfg["LINE_HEIGHT"] } else { "1.65" }

$fontPreset     = $cfg["FONT_PRESET"].ToLowerInvariant()
$customFontFam  = $cfg["CUSTOM_FONT_FAMILY"]
$boxStyle       = $cfg["BOX_STYLE"].ToLowerInvariant()
$grayShading    = To-Bool $cfg["GRAY_SHADING"]
$pdfTheme       = $cfg["PDF_THEME"].ToLowerInvariant()
$codeLineNums   = To-Bool $cfg["CODE_LINE_NUMBERS"]
$pdfPageNum     = $cfg["PDF_PAGE_NUMBER"].ToLowerInvariant()
$pdfRunHeader   = To-Bool $cfg["PDF_RUNNING_HEADER"]

$coverSetting   = $cfg["COVER_IMAGE"]
$addTitlePg     = To-Bool $cfg["ADD_TITLE_PAGE"]
$addPdfToc      = To-Bool $cfg["ADD_PDF_TOC"]
$authorName     = $cfg["AUTHOR"]
$subTitleText   = $cfg["SUBTITLE"]
$addColophon    = To-Bool $cfg["ADD_COLOPHON"]
$publisherName  = $cfg["PUBLISHER"]
$colophonDate   = $cfg["COLOPHON_DATE"]
$colophonNote   = $cfg["COLOPHON_NOTE"]

$mergeMode      = To-Bool $cfg["MERGE_INTO_ONE_BOOK"]
$mergedTitle    = $cfg["MERGED_BOOK_TITLE"]
$includeSubdir  = To-Bool $cfg["INCLUDE_SUBFOLDERS"]

# Localized Japanese labels via Unicode escapes (pure ASCII source)
$LBL_TOC          = [string][char]0x76EE + [string][char]0x6B21                                                          # TOC
$LBL_PROBLEM      = [string][char]0x554F + [string][char]0x984C                                                          # Problem
$LBL_HINT         = [string][char]0x30D2 + [string][char]0x30F3 + [string][char]0x30C8                                   # Hint
$LBL_ANSWER       = [string][char]0x89E3 + [string][char]0x7B54                                                          # Answer
$LBL_SOLUTION     = [string][char]0x89E3 + [string][char]0x8AAC                                                          # Solution
$LBL_ANS_SOL      = [string][char]0x89E3 + [string][char]0x7B54 + [string][char]0x30FB + [string][char]0x89E3 + [string][char]0x8AAC # Answer & Solution
$LBL_THEOREM      = [string][char]0x5B9A + [string][char]0x7406 + [string][char]0x30FB + [string][char]0x516C + [string][char]0x5F0F # Theorem / Formula
$LBL_POINT        = [string][char]0x30DD + [string][char]0x30A4 + [string][char]0x30F3 + [string][char]0x30C8            # Key Point
$LBL_COLUMN       = [string][char]0x88DC + [string][char]0x8DB3 + [string][char]0x30FB + [string][char]0x30B3 + [string][char]0x30E9 + [string][char]0x30E0 # Column / Note
$LBL_GO_ANS       = [string][char]0x2192 + " " + $LBL_ANS_SOL + [string][char]0x3078                                      # -> Go to Answer
$LBL_BACK_PROB    = [string][char]0x2190 + " " + $LBL_PROBLEM + [string][char]0x3078 + [string][char]0x623B + [string][char]0x308B # <- Back to Problem
$LBL_CHAP_ANS     = [string][char]0x7AE0 + [string][char]0x672B + " " + $LBL_ANS_SOL                                     # End-of-Chapter Answers
$LBL_BOOK_ANS     = [string][char]0x5DFB + [string][char]0x672B + " " + $LBL_ANS_SOL                                     # End-of-Book Answers
$LBL_Q_PREFIX     = [string][char]0x554F                                                                                  # Q

# Resolve Font Family
$pdfFontFamily = '"BIZ UDPGothic", "Yu Gothic UI", "Meiryo", sans-serif'
switch ($fontPreset) {
    "mincho" { $pdfFontFamily = '"BIZ UDPMincho", "Yu Mincho", "MS PMincho", serif' }
    "meiryo" { $pdfFontFamily = '"Meiryo", "BIZ UDPGothic", sans-serif' }
    default  { $pdfFontFamily = '"BIZ UDPGothic", "Yu Gothic UI", "Meiryo", sans-serif' }
}
if ($customFontFam -ne "") {
    $safeFam = $customFontFam.Replace('"', '')
    $pdfFontFamily = "`"$safeFam`", $pdfFontFamily"
}

# Resolve Theme Colors
$themeBg = "#ffffff"
$themeFg = "#000000"
$themeMuted = "#444444"
$themeBorder = "#222222"
$themeBoxBg = "#f5f5f5"
$themeCodeBg = "#f2f2f2"
$themeAccent = "#111111"

switch ($pdfTheme) {
    "sepia" {
        $themeBg = "#f6f1e3"; $themeFg = "#262018"; $themeMuted = "#635544"
        $themeBorder = "#5c4d3c"; $themeBoxBg = "#ede5d2"; $themeCodeBg = "#ebe2cd"; $themeAccent = "#3b2f22"
    }
    "dark" {
        $themeBg = "#141414"; $themeFg = "#e8e8e8"; $themeMuted = "#a8a8a8"
        $themeBorder = "#888888"; $themeBoxBg = "#1f1f1f"; $themeCodeBg = "#222222"; $themeAccent = "#cccccc"
    }
    default {
        $themeBg = "#ffffff"; $themeFg = "#000000"; $themeMuted = "#444444"
        $themeBorder = "#1a1a1a"; $themeBoxBg = "#f4f4f4"; $themeCodeBg = "#f2f2f2"; $themeAccent = "#000000"
    }
}
if (-not $grayShading) {
    $themeBoxBg  = "transparent"
    $themeCodeBg = "transparent"
}

# ============================================================================
# Tool Detection (Pandoc, Microsoft Edge, Calibre)
# ============================================================================
$pandocExe = $null
$cmdPan = Get-Command "pandoc.exe" -ErrorAction SilentlyContinue
if ($cmdPan) {
    $pandocExe = $cmdPan.Source
} else {
    $panCandidates = @(
        (Join-Path $env:LOCALAPPDATA "Pandoc\pandoc.exe"),
        "C:\Program Files\Pandoc\pandoc.exe",
        "C:\Program Files (x86)\Pandoc\pandoc.exe"
    )
    foreach ($c in $panCandidates) {
        if ($c -and (Test-Path -LiteralPath $c)) { $pandocExe = $c; break }
    }
}

$edgeExe = $null
foreach ($c in @("C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe", "C:\Program Files\Microsoft\Edge\Application\msedge.exe")) {
    if (Test-Path -LiteralPath $c) { $edgeExe = $c; break }
}
if (-not $edgeExe) {
    $cmd = Get-Command "msedge.exe" -ErrorAction SilentlyContinue
    if ($cmd) { $edgeExe = $cmd.Source }
}

$calibreExe = $null
$cmdCal = Get-Command "ebook-convert.exe" -ErrorAction SilentlyContinue
if ($cmdCal) {
    $calibreExe = $cmdCal.Source
} else {
    foreach ($c in @("C:\Program Files\Calibre2\ebook-convert.exe", "C:\Program Files (x86)\Calibre2\ebook-convert.exe")) {
        if (Test-Path -LiteralPath $c) { $calibreExe = $c; break }
    }
}

$anyPdf = ($doPdf6 -or $doPdf7 -or $doPdf8 -or $doPdf10 -or $doPdfPhone -or $doPdfA5 -or $doPdfB5 -or $doPdfA4 -or $doPdfCustom)
$activePandocMath = ($usePandocMath -and ($null -ne $pandocExe))

Write-Host "========================================================"
Write-Host " STEM Workbook Converter (Kindle / Kobo Horizontal)"
Write-Host "========================================================"
Write-Host "[OK] Built-in Horizontal EPUB3 / Kobo KEPUB / HTML engine ready."

if ($activePandocMath) {
    Write-Host "[OK] Pandoc found -> High-precision MathML (pandoc --mathml) enabled."
} elseif ($usePandocMath) {
    Write-Host "[Info] Pandoc not found -> Using built-in LaTeX -> MathML converter."
} else {
    Write-Host "[Info] Built-in LaTeX -> MathML converter selected."
}

if ($anyPdf) {
    if ($edgeExe) {
        if ($pdfMathEngine -notin @("KATEX_AUTO", "MATHML")) { $pdfMathEngine = "KATEX_AUTO" }
        Write-Host "[OK] Microsoft Edge found -> PDF enabled ($pdfMathEngine)."
    } else {
        Write-Host "[Warning] Microsoft Edge not found -> All PDFs will be skipped."
        $doPdf6 = $false; $doPdf7 = $false; $doPdf8 = $false; $doPdf10 = $false
        $doPdfPhone = $false; $doPdfA5 = $false; $doPdfB5 = $false; $doPdfA4 = $false; $doPdfCustom = $false
    }
}

if ($doAzw3 -or $doKfx -or $doMobi) {
    if ($calibreExe) {
        Write-Host "[OK] Calibre (ebook-convert) found -> AZW3 / KFX / MOBI enabled."
    } else {
        Write-Host "[Warning] Calibre not found -> AZW3 / KFX / MOBI will be skipped."
        $doAzw3 = $false; $doKfx = $false; $doMobi = $false
    }
}

Write-Host "Mode   : AnswerMode=$answerMode | ShowHint=$showHint | PageBreakPerProblem=$pbPerProblem"
Write-Host "Style  : Font=$fontPreset | Box=$boxStyle | Shading=$grayShading | Theme=$pdfTheme | MathEngine=$pdfMathEngine | PdfMathAutofit=$pdfMathAutofit"
Write-Host "--------------------------------------------------------"

# ============================================================================
# Collect Input Files (.md / .txt)
# ============================================================================
$excludeNames = @("settings.txt", "readme.txt", "readme.md", "license.txt", "license.md")
$inputs = New-Object System.Collections.Generic.List[System.IO.FileInfo]

if ($TargetFiles -and $TargetFiles.Count -gt 0) {
    foreach ($p in $TargetFiles) {
        if (Test-Path -LiteralPath $p -PathType Leaf) {
            $fi = Get-Item -LiteralPath $p
            if ($fi.Extension -match '^\.(md|txt)$') { $inputs.Add($fi) }
        } elseif (Test-Path -LiteralPath $p -PathType Container) {
            $subFound = Get-ChildItem -LiteralPath $p -File -Recurse:$includeSubdir |
                Where-Object { ($_.Extension -match '^\.(md|txt)$') -and ($excludeNames -notcontains $_.Name.ToLowerInvariant()) } |
                Sort-Object FullName
            foreach ($fi in $subFound) { $inputs.Add($fi) }
        }
    }
} else {
    $found = Get-ChildItem -LiteralPath $ScriptDir -File -Recurse:$includeSubdir |
        Where-Object {
            ($_.Extension -match '^\.(md|txt)$') -and
            ($excludeNames -notcontains $_.Name.ToLowerInvariant()) -and
            (-not $_.FullName.StartsWith($OutRoot, [System.StringComparison]::OrdinalIgnoreCase))
        } |
        Sort-Object FullName
    foreach ($fi in $found) { $inputs.Add($fi) }
}

if ($inputs.Count -eq 0) {
    Write-Host "[Warning] No .md or .txt workbook files found."
    Write-Host "Put your .md / .txt files in this folder or drag-and-drop them onto the .bat file."
    exit 0
}

# ============================================================================
# Helper Utilities
# ============================================================================
function Xml-Escape([string]$s) {
    if ($null -eq $s) { return "" }
    return [System.Security.SecurityElement]::Escape($s)
}

function Get-ImageMime([string]$path) {
    $ext = [System.IO.Path]::GetExtension($path).ToLowerInvariant()
    switch ($ext) {
        ".png"  { return "image/png" }
        ".gif"  { return "image/gif" }
        ".svg"  { return "image/svg+xml" }
        ".webp" { return "image/webp" }
        default { return "image/jpeg" }
    }
}

function Find-CoverImage([string]$searchDir, [string]$baseName) {
    if ($coverSetting -ieq "NONE" -or $coverSetting -eq "") { return $null }
    if ($coverSetting -ine "AUTO") {
        if (Test-Path -LiteralPath $coverSetting -PathType Leaf) { return (Get-Item -LiteralPath $coverSetting).FullName }
        $rel1 = Join-Path $searchDir $coverSetting
        if (Test-Path -LiteralPath $rel1 -PathType Leaf) { return (Get-Item -LiteralPath $rel1).FullName }
        $rel2 = Join-Path $ScriptDir $coverSetting
        if (Test-Path -LiteralPath $rel2 -PathType Leaf) { return (Get-Item -LiteralPath $rel2).FullName }
        return $null
    }
    $exts = @(".jpg", ".jpeg", ".png", ".webp")
    foreach ($ext in $exts) {
        $p1 = Join-Path $searchDir ($baseName + $ext)
        if (Test-Path -LiteralPath $p1 -PathType Leaf) { return $p1 }
    }
    foreach ($ext in $exts) {
        $p2 = Join-Path $searchDir ("cover" + $ext)
        if (Test-Path -LiteralPath $p2 -PathType Leaf) { return $p2 }
    }
    if ($searchDir -ne $ScriptDir) {
        foreach ($ext in $exts) {
            $p3 = Join-Path $ScriptDir ("cover" + $ext)
            if (Test-Path -LiteralPath $p3 -PathType Leaf) { return $p3 }
        }
    }
    return $null
}

# ============================================================================
# Built-in LaTeX -> MathML Converter (Zero Dependency, Ref-Free State Object)
# Used automatically when Pandoc is not installed or as per-formula fallback.
# ============================================================================
$script:TexSymbols = New-Object 'System.Collections.Generic.Dictionary[string,string]'
$script:TexSymbols["alpha"] = [string][char]0x03B1; $script:TexSymbols["beta"] = [string][char]0x03B2; $script:TexSymbols["gamma"] = [string][char]0x03B3
$script:TexSymbols["delta"] = [string][char]0x03B4; $script:TexSymbols["epsilon"] = [string][char]0x03F5; $script:TexSymbols["varepsilon"] = [string][char]0x03B5
$script:TexSymbols["zeta"] = [string][char]0x03B6; $script:TexSymbols["eta"] = [string][char]0x03B7; $script:TexSymbols["theta"] = [string][char]0x03B8
$script:TexSymbols["vartheta"] = [string][char]0x03D1; $script:TexSymbols["iota"] = [string][char]0x03B9; $script:TexSymbols["kappa"] = [string][char]0x03BA
$script:TexSymbols["lambda"] = [string][char]0x03BB; $script:TexSymbols["mu"] = [string][char]0x03BC; $script:TexSymbols["nu"] = [string][char]0x03BD
$script:TexSymbols["xi"] = [string][char]0x03BE; $script:TexSymbols["pi"] = [string][char]0x03C0; $script:TexSymbols["rho"] = [string][char]0x03C1
$script:TexSymbols["sigma"] = [string][char]0x03C3; $script:TexSymbols["tau"] = [string][char]0x03C4; $script:TexSymbols["upsilon"] = [string][char]0x03C5
$script:TexSymbols["phi"] = [string][char]0x03D5; $script:TexSymbols["varphi"] = [string][char]0x03C6; $script:TexSymbols["chi"] = [string][char]0x03C7
$script:TexSymbols["psi"] = [string][char]0x03C8; $script:TexSymbols["omega"] = [string][char]0x03C9
$script:TexSymbols["Gamma"] = [string][char]0x0393; $script:TexSymbols["Delta"] = [string][char]0x0394; $script:TexSymbols["Theta"] = [string][char]0x0398
$script:TexSymbols["Lambda"] = [string][char]0x039B; $script:TexSymbols["Xi"] = [string][char]0x039E; $script:TexSymbols["Pi"] = [string][char]0x03A0
$script:TexSymbols["Sigma"] = [string][char]0x03A3; $script:TexSymbols["Upsilon"] = [string][char]0x03A5; $script:TexSymbols["Phi"] = [string][char]0x03A6
$script:TexSymbols["Psi"] = [string][char]0x03A8; $script:TexSymbols["Omega"] = [string][char]0x03A9
$script:TexSymbols["infty"] = [string][char]0x221E; $script:TexSymbols["partial"] = [string][char]0x2202; $script:TexSymbols["nabla"] = [string][char]0x2207
$script:TexSymbols["hbar"] = [string][char]0x210F; $script:TexSymbols["ell"] = [string][char]0x2113; $script:TexSymbols["Re"] = [string][char]0x211C; $script:TexSymbols["Im"] = [string][char]0x2111
$script:TexSymbols["emptyset"] = [string][char]0x2205; $script:TexSymbols["varnothing"] = [string][char]0x2205
$script:TexSymbols["deg"] = [string][char]0x00B0; $script:TexSymbols["degree"] = [string][char]0x00B0; $script:TexSymbols["circ"] = [string][char]0x2218
$script:TexSymbols["prime"] = [string][char]0x2032

$script:TexOperators = New-Object 'System.Collections.Generic.Dictionary[string,string]'
$script:TexOperators["pm"] = [string][char]0x00B1; $script:TexOperators["mp"] = [string][char]0x2213; $script:TexOperators["times"] = [string][char]0x00D7; $script:TexOperators["div"] = [string][char]0x00F7
$script:TexOperators["cdot"] = [string][char]0x22C5; $script:TexOperators["ast"] = [string][char]0x2217; $script:TexOperators["star"] = [string][char]0x22C6
$script:TexOperators["le"] = [string][char]0x2264; $script:TexOperators["leq"] = [string][char]0x2264; $script:TexOperators["leqq"] = [string][char]0x2266
$script:TexOperators["ge"] = [string][char]0x2265; $script:TexOperators["geq"] = [string][char]0x2265; $script:TexOperators["geqq"] = [string][char]0x2267
$script:TexOperators["ne"] = [string][char]0x2260; $script:TexOperators["neq"] = [string][char]0x2260; $script:TexOperators["approx"] = [string][char]0x2248
$script:TexOperators["equiv"] = [string][char]0x2261; $script:TexOperators["sim"] = [string][char]0x223C; $script:TexOperators["simeq"] = [string][char]0x2243
$script:TexOperators["cong"] = [string][char]0x2245; $script:TexOperators["propto"] = [string][char]0x221D
$script:TexOperators["ll"] = [string][char]0x226A; $script:TexOperators["gg"] = [string][char]0x226B
$script:TexOperators["forall"] = [string][char]0x2200; $script:TexOperators["exists"] = [string][char]0x2203; $script:TexOperators["neg"] = [string][char]0x00AC; $script:TexOperators["lnot"] = [string][char]0x00AC
$script:TexOperators["land"] = [string][char]0x2227; $script:TexOperators["wedge"] = [string][char]0x2227; $script:TexOperators["lor"] = [string][char]0x2228; $script:TexOperators["vee"] = [string][char]0x2228
$script:TexOperators["in"] = [string][char]0x2208; $script:TexOperators["notin"] = [string][char]0x2209; $script:TexOperators["ni"] = [string][char]0x220B
$script:TexOperators["subset"] = [string][char]0x2282; $script:TexOperators["subseteq"] = [string][char]0x2286; $script:TexOperators["supset"] = [string][char]0x2283; $script:TexOperators["supseteq"] = [string][char]0x2287
$script:TexOperators["cup"] = [string][char]0x222A; $script:TexOperators["cap"] = [string][char]0x2229; $script:TexOperators["setminus"] = [string][char]0x2216
$script:TexOperators["to"] = [string][char]0x2192; $script:TexOperators["rightarrow"] = [string][char]0x2192; $script:TexOperators["leftarrow"] = [string][char]0x2190
$script:TexOperators["leftrightarrow"] = [string][char]0x2194; $script:TexOperators["longrightarrow"] = [string][char]0x27F6
$script:TexOperators["Rightarrow"] = [string][char]0x21D2; $script:TexOperators["Leftarrow"] = [string][char]0x21D0; $script:TexOperators["Leftrightarrow"] = [string][char]0x21D4
$script:TexOperators["implies"] = [string][char]0x27F9; $script:TexOperators["iff"] = [string][char]0x27FA; $script:TexOperators["mapsto"] = [string][char]0x21A6
$script:TexOperators["rightleftharpoons"] = [string][char]0x21CC; $script:TexOperators["uparrow"] = [string][char]0x2191; $script:TexOperators["downarrow"] = [string][char]0x2193
$script:TexOperators["therefore"] = [string][char]0x2234; $script:TexOperators["because"] = [string][char]0x2235
$script:TexOperators["angle"] = [string][char]0x2220; $script:TexOperators["perp"] = [string][char]0x22A5; $script:TexOperators["parallel"] = [string][char]0x2225; $script:TexOperators["triangle"] = [string][char]0x25B3
$script:TexOperators["oplus"] = [string][char]0x2295; $script:TexOperators["otimes"] = [string][char]0x2297
$script:TexOperators["ldots"] = [string][char]0x2026; $script:TexOperators["cdots"] = [string][char]0x22EF; $script:TexOperators["dots"] = [string][char]0x2026; $script:TexOperators["vdots"] = [string][char]0x22EE; $script:TexOperators["ddots"] = [string][char]0x22F1
$script:TexOperators["langle"] = [string][char]0x27E8; $script:TexOperators["rangle"] = [string][char]0x27E9
$script:TexOperators["lfloor"] = [string][char]0x230A; $script:TexOperators["rfloor"] = [string][char]0x230B; $script:TexOperators["lceil"] = [string][char]0x2308; $script:TexOperators["rceil"] = [string][char]0x2309
$script:TexOperators["mid"] = "|"

$script:TexBigOps = New-Object 'System.Collections.Generic.Dictionary[string,string]'
$script:TexBigOps["int"] = [string][char]0x222B; $script:TexBigOps["iint"] = [string][char]0x222C; $script:TexBigOps["iiint"] = [string][char]0x222D; $script:TexBigOps["oint"] = [string][char]0x222E
$script:TexBigOps["sum"] = [string][char]0x2211; $script:TexBigOps["prod"] = [string][char]0x220F; $script:TexBigOps["coprod"] = [string][char]0x2210
$script:TexBigOps["bigcup"] = [string][char]0x22C3; $script:TexBigOps["bigcap"] = [string][char]0x22C2

$script:TexFuncs = @(
    "sin", "cos", "tan", "sec", "csc", "cot", "arcsin", "arccos", "arctan",
    "sinh", "cosh", "tanh", "log", "ln", "exp", "lim", "limsup", "liminf",
    "max", "min", "sup", "inf", "det", "dim", "ker", "gcd", "arg", "mod", "Pr"
)

$script:TexBlackboard = New-Object 'System.Collections.Generic.Dictionary[string,string]'
$script:TexBlackboard["R"] = [string][char]0x211D; $script:TexBlackboard["N"] = [string][char]0x2115; $script:TexBlackboard["Z"] = [string][char]0x2124
$script:TexBlackboard["Q"] = [string][char]0x211A; $script:TexBlackboard["C"] = [string][char]0x2102; $script:TexBlackboard["P"] = [string][char]0x2119; $script:TexBlackboard["E"] = [string][char]0xD835 + [string][char]0xDD3C

function New-TexState([string]$tex) {
    $toks = New-Object System.Collections.Generic.List[string]
    $i = 0
    $len = $tex.Length
    while ($i -lt $len) {
        $ch = $tex[$i]
        if ([char]::IsWhiteSpace($ch)) {
            $i++
            continue
        }
        if ($ch -eq '\') {
            $i++
            if ($i -ge $len) { break }
            $next = $tex[$i]
            if ([char]::IsLetter($next)) {
                $start = $i
                while ($i -lt $len -and [char]::IsLetter($tex[$i])) { $i++ }
                $toks.Add('\' + $tex.Substring($start, $i - $start))
            } else {
                $toks.Add('\' + $next)
                $i++
            }
            continue
        }
        if ([char]::IsDigit($ch)) {
            $start = $i
            while ($i -lt $len -and ([char]::IsDigit($tex[$i]) -or $tex[$i] -eq '.')) { $i++ }
            $toks.Add($tex.Substring($start, $i - $start))
            continue
        }
        $toks.Add([string]$ch)
        $i++
    }
    return [PSCustomObject]@{
        Toks = $toks
        Pos  = 0
        Len  = $toks.Count
    }
}

function Read-TexGroup($st) {
    if ($st.Pos -ge $st.Len) { return "" }
    $t = $st.Toks[$st.Pos]
    if ($t -eq "{") {
        $st.Pos++
        return (Parse-TexSeq $st "}")
    }
    return (Parse-TexAtom $st)
}

function Read-TexRawGroup($st) {
    if ($st.Pos -ge $st.Len) { return "" }
    if ($st.Toks[$st.Pos] -ne "{") {
        $val = $st.Toks[$st.Pos]
        $st.Pos++
        return $val
    }
    $st.Pos++
    $depth = 1
    $sb = New-Object System.Text.StringBuilder
    while ($st.Pos -lt $st.Len -and $depth -gt 0) {
        $cur = $st.Toks[$st.Pos]
        $st.Pos++
        if ($cur -eq "{") { $depth++; [void]$sb.Append("{") }
        elseif ($cur -eq "}") { $depth--; if ($depth -gt 0) { [void]$sb.Append("}") } }
        else { [void]$sb.Append($cur) }
    }
    return $sb.ToString()
}

function Parse-TexEnvironment([string]$envName, $st) {
    $rows = New-Object System.Collections.Generic.List[object]
    $curRow = New-Object System.Collections.Generic.List[string]
    $curCell = New-Object System.Text.StringBuilder

    while ($st.Pos -lt $st.Len) {
        $t = $st.Toks[$st.Pos]
        if ($t -eq '\end') {
            $st.Pos++
            $null = Read-TexRawGroup $st
            break
        }
        if ($t -eq "&") {
            $st.Pos++
            $curRow.Add($curCell.ToString())
            $curCell = New-Object System.Text.StringBuilder
            continue
        }
        if ($t -eq '\\') {
            $st.Pos++
            $curRow.Add($curCell.ToString())
            $rows.Add($curRow)
            $curRow = New-Object System.Collections.Generic.List[string]
            $curCell = New-Object System.Text.StringBuilder
            continue
        }
        $atom = Parse-TexPrimary $st
        [void]$curCell.Append($atom)
    }

    if ($curCell.Length -gt 0 -or $curRow.Count -gt 0) {
        $curRow.Add($curCell.ToString())
        $rows.Add($curRow)
    }

    $tblSb = New-Object System.Text.StringBuilder
    [void]$tblSb.Append("<mtable>")
    foreach ($r in $rows) {
        [void]$tblSb.Append("<mtr>")
        foreach ($cell in $r) {
            [void]$tblSb.Append("<mtd>$cell</mtd>")
        }
        [void]$tblSb.Append("</mtr>")
    }
    [void]$tblSb.Append("</mtable>")
    $mtable = $tblSb.ToString()

    switch -CaseSensitive ($envName) {
        "pmatrix" { return "<mrow><mo>(</mo>$mtable<mo>)</mo></mrow>" }
        "bmatrix" { return "<mrow><mo>[</mo>$mtable<mo>]</mo></mrow>" }
        "Bmatrix" { return "<mrow><mo>{</mo>$mtable<mo>}</mo></mrow>" }
        "vmatrix" { return "<mrow><mo>|</mo>$mtable<mo>|</mo></mrow>" }
        "Vmatrix" { return "<mrow><mo>&#x2016;</mo>$mtable<mo>&#x2016;</mo></mrow>" }
        "cases"   { return "<mrow><mo>{</mo>$mtable</mrow>" }
        default   { return $mtable }
    }
}

function Parse-TexAtom($st) {
    if ($st.Pos -ge $st.Len) { return "" }
    $t = $st.Toks[$st.Pos]
    $st.Pos++

    if ($t -eq "{") {
        $inner = Parse-TexSeq $st "}"
        return "<mrow>$inner</mrow>"
    }

    if ($t.StartsWith('\')) {
        $cmd = $t.Substring(1)

        if ($cmd -in @(",", ";", ":", " ", "quad", "qquad")) {
            $w = switch ($cmd) { "quad" { "1em" } "qquad" { "2em" } ";" { "0.28em" } default { "0.17em" } }
            return "<mspace width=`"$w`" />"
        }
        if ($cmd -in @("!", "displaystyle", "textstyle", "scriptstyle", "limits", "nolimits", "big", "Big", "bigg", "Bigg")) {
            return ""
        }
        if ($cmd -in @("{", "}", "%", "$", "#", "_", "&")) {
            return "<mo>$(Xml-Escape $cmd)</mo>"
        }
        if ($cmd -eq "|") { return "<mo>&#x2016;</mo>" }
        if ($cmd -eq "\") { return "<mspace linebreak=`"newline`" />" }

        if ($cmd -in @("frac", "dfrac", "tfrac")) {
            $num = Read-TexGroup $st
            $den = Read-TexGroup $st
            return "<mfrac><mrow>$num</mrow><mrow>$den</mrow></mfrac>"
        }
        if ($cmd -eq "binom") {
            $n1 = Read-TexGroup $st
            $n2 = Read-TexGroup $st
            return "<mrow><mo>(</mo><mfrac linethickness=`"0`"><mrow>$n1</mrow><mrow>$n2</mrow></mfrac><mo>)</mo></mrow>"
        }
        if ($cmd -eq "sqrt") {
            if ($st.Pos -lt $st.Len -and $st.Toks[$st.Pos] -eq "[") {
                $st.Pos++
                $idxMml = Parse-TexSeq $st "]"
                $rad = Read-TexGroup $st
                return "<mroot><mrow>$rad</mrow><mrow>$idxMml</mrow></mroot>"
            }
            $rad = Read-TexGroup $st
            return "<msqrt><mrow>$rad</mrow></msqrt>"
        }
        if ($cmd -in @("text", "textrm", "mbox")) {
            $txt = Read-TexRawGroup $st
            return "<mtext>$(Xml-Escape $txt)</mtext>"
        }
        if ($cmd -in @("mathrm", "operatorname", "rm")) {
            $txt = Read-TexRawGroup $st
            return "<mi mathvariant=`"normal`">$(Xml-Escape $txt)</mi>"
        }
        if ($cmd -in @("mathbf", "bm", "boldsymbol")) {
            $inner = Read-TexGroup $st
            return "<mstyle mathvariant=`"bold`">$inner</mstyle>"
        }
        if ($cmd -eq "mathbb") {
            $txt = Read-TexRawGroup $st
            if ($script:TexBlackboard.ContainsKey($txt)) {
                return "<mi mathvariant=`"normal`">$($script:TexBlackboard[$txt])</mi>"
            }
            return "<mi mathvariant=`"double-struck`">$(Xml-Escape $txt)</mi>"
        }
        if ($cmd -eq "mathcal") {
            $txt = Read-TexRawGroup $st
            return "<mi mathvariant=`"script`">$(Xml-Escape $txt)</mi>"
        }
        if ($cmd -in @("vec", "overrightarrow")) {
            $inner = Read-TexGroup $st
            return "<mover accent=`"true`"><mrow>$inner</mrow><mo>&#x2192;</mo></mover>"
        }
        if ($cmd -in @("bar", "overline")) {
            $inner = Read-TexGroup $st
            return "<mover accent=`"true`"><mrow>$inner</mrow><mo>&#x00AF;</mo></mover>"
        }
        if ($cmd -eq "underline") {
            $inner = Read-TexGroup $st
            return "<munder accentunder=`"true`"><mrow>$inner</mrow><mo>_</mo></munder>"
        }
        if ($cmd -in @("hat", "widehat")) {
            $inner = Read-TexGroup $st
            return "<mover accent=`"true`"><mrow>$inner</mrow><mo>^</mo></mover>"
        }
        if ($cmd -in @("tilde", "widetilde")) {
            $inner = Read-TexGroup $st
            return "<mover accent=`"true`"><mrow>$inner</mrow><mo>~</mo></mover>"
        }
        if ($cmd -eq "dot") {
            $inner = Read-TexGroup $st
            return "<mover accent=`"true`"><mrow>$inner</mrow><mo>&#x02D9;</mo></mover>"
        }
        if ($cmd -eq "ddot") {
            $inner = Read-TexGroup $st
            return "<mover accent=`"true`"><mrow>$inner</mrow><mo>&#x00A8;</mo></mover>"
        }
        if ($cmd -eq "left") {
            $delim = ""
            if ($st.Pos -lt $st.Len) {
                $dTok = $st.Toks[$st.Pos]; $st.Pos++
                if ($dTok -ne ".") {
                    $dDisp = if ($dTok -eq '\{') { "{" } elseif ($dTok -eq '\}') { "}" } elseif ($dTok -eq '\|') { [string][char]0x2016 } elseif ($dTok -eq '\langle') { [string][char]0x27E8 } else { $dTok }
                    $delim = "<mo>$(Xml-Escape $dDisp)</mo>"
                }
            }
            $inner = Parse-TexSeq $st '\right'
            $rDelim = ""
            if ($st.Pos -lt $st.Len) {
                $rTok = $st.Toks[$st.Pos]; $st.Pos++
                if ($rTok -ne ".") {
                    $rDisp = if ($rTok -eq '\{') { "{" } elseif ($rTok -eq '\}') { "}" } elseif ($rTok -eq '\|') { [string][char]0x2016 } elseif ($rTok -eq '\rangle') { [string][char]0x27E9 } else { $rTok }
                    $rDelim = "<mo>$(Xml-Escape $rDisp)</mo>"
                }
            }
            return "<mrow>$delim<mrow>$inner</mrow>$rDelim</mrow>"
        }
        if ($cmd -eq "begin") {
            $envName = Read-TexRawGroup $st
            return (Parse-TexEnvironment $envName $st)
        }
        if ($script:TexBigOps.ContainsKey($cmd)) {
            return "<mo largeop=`"true`" movablelimits=`"true`">$($script:TexBigOps[$cmd])</mo>"
        }
        if ($script:TexSymbols.ContainsKey($cmd)) {
            return "<mi>$($script:TexSymbols[$cmd])</mi>"
        }
        if ($script:TexOperators.ContainsKey($cmd)) {
            return "<mo>$($script:TexOperators[$cmd])</mo>"
        }
        if ($script:TexFuncs -ccontains $cmd) {
            return "<mi mathvariant=`"normal`">$cmd</mi>"
        }
        return "<mi mathvariant=`"normal`">$(Xml-Escape $cmd)</mi>"
    }

    if ($t -match '^[0-9]+(\.[0-9]+)?$') {
        return "<mn>$t</mn>"
    }
    if ($t -match '^[A-Za-z]$') {
        return "<mi>$t</mi>"
    }
    if ($t -eq "-") {
        return "<mo>&#x2212;</mo>"
    }
    if ($t -eq "'") {
        return "<mo>&#x2032;</mo>"
    }
    if ($t -match '^[\+\=\(\)\[\]\,\.\<\>\!\|\:\;\*\/]$') {
        return "<mo>$(Xml-Escape $t)</mo>"
    }
    return "<mtext>$(Xml-Escape $t)</mtext>"
}

function Parse-TexPrimary($st) {
    $base = Parse-TexAtom $st
    if ($base -eq "") { return "" }

    $sub = $null
    $sup = $null
    while ($st.Pos -lt $st.Len) {
        $next = $st.Toks[$st.Pos]
        if ($next -eq "_" -and $null -eq $sub) {
            $st.Pos++
            $sub = Read-TexGroup $st
        } elseif ($next -eq "^" -and $null -eq $sup) {
            $st.Pos++
            $sup = Read-TexGroup $st
        } else {
            break
        }
    }

    $isUnderOver = ($base -match 'movablelimits="true"' -or $base -match '>lim</mi>')
    if ($null -ne $sub -and $null -ne $sup) {
        if ($isUnderOver) { return "<munderover>$base<mrow>$sub</mrow><mrow>$sup</mrow></munderover>" }
        return "<msubsup>$base<mrow>$sub</mrow><mrow>$sup</mrow></msubsup>"
    } elseif ($null -ne $sub) {
        if ($isUnderOver) { return "<munder>$base<mrow>$sub</mrow></munder>" }
        return "<msub>$base<mrow>$sub</mrow></msub>"
    } elseif ($null -ne $sup) {
        if ($isUnderOver) { return "<mover>$base<mrow>$sup</mrow></mover>" }
        return "<msup>$base<mrow>$sup</mrow></msup>"
    }
    return $base
}

function Parse-TexSeq($st, [string]$stopTok) {
    $sb = New-Object System.Text.StringBuilder
    while ($st.Pos -lt $st.Len) {
        $cur = $st.Toks[$st.Pos]
        if ($stopTok -ne "" -and $cur -eq $stopTok) {
            $st.Pos++
            break
        }
        if ($cur -eq "}" -and $stopTok -eq "") {
            $st.Pos++
            continue
        }
        [void]$sb.Append((Parse-TexPrimary $st))
    }
    return $sb.ToString()
}

function Convert-TexToMathMLBuiltin([string]$tex, [bool]$isDisplay) {
    $trimmed = $tex.Trim()
    $dispAttr = if ($isDisplay) { ' display="block"' } else { ' display="inline"' }
    try {
        $st = New-TexState $trimmed
        $inner = Parse-TexSeq $st ""
        return "<math xmlns=`"http://www.w3.org/1998/Math/MathML`"$dispAttr><mrow>$inner</mrow></math>"
    } catch {
        Write-Host "  [Warning] Built-in math parse failed for: $trimmed ($($_.Exception.Message))"
        return "<code class=`"math-fallback`">$(Xml-Escape $trimmed)</code>"
    }
}

# ============================================================================
# High-Precision Batch LaTeX -> MathML via Pandoc (--mathml)
# Collects all math expressions in a workbook and converts them in a SINGLE
# fast Pandoc invocation, matching "pandoc --mathml" output exactly.
# ============================================================================
$script:PandocMathCache = New-Object 'System.Collections.Generic.Dictionary[string,string]'

function Add-MathExpr($exprMap, [bool]$isDisplay, [string]$tex) {
    $t = $tex.Trim()
    if ($t -eq "") { return }
    $key = $(if ($isDisplay) { "D|" } else { "I|" }) + $t
    if (-not $exprMap.ContainsKey($key)) {
        $exprMap[$key] = [PSCustomObject]@{ Display = $isDisplay; Tex = $t }
    }
}

function Collect-MathFromLines([string[]]$mdLines, $exprMap) {
    if ($null -eq $mdLines) { return }
    $i = 0
    $cnt = $mdLines.Count
    while ($i -lt $cnt) {
        $trimmed = $mdLines[$i].Trim()
        if ($trimmed -match '^```') {
            $i++
            while ($i -lt $cnt -and -not ($mdLines[$i].Trim() -match '^```$')) { $i++ }
            if ($i -lt $cnt) { $i++ }
            continue
        }
        # Multi-line $$ block (either bare $$ or $$ followed by text without closing $$ on same line)
        if ($trimmed -eq '$$' -or ($trimmed.StartsWith('$$') -and $trimmed.IndexOf('$$', 2) -lt 0)) {
            $buf = New-Object System.Collections.Generic.List[string]
            $firstRest = $trimmed.Substring(2).Trim()
            if ($firstRest -ne "") { $buf.Add($firstRest) }
            $i++
            while ($i -lt $cnt) {
                $lt = $mdLines[$i].Trim()
                if ($lt -eq '$$') { $i++; break }
                if ($lt.EndsWith('$$')) {
                    $before = $lt.Substring(0, $lt.Length - 2).Trim()
                    if ($before -ne "") { $buf.Add($before) }
                    $i++; break
                }
                $buf.Add($mdLines[$i])
                $i++
            }
            Add-MathExpr $exprMap $true (($buf -join " "))
            continue
        }
        # Multi-line \[ ... \] block
        if ($trimmed -eq '\[' -or ($trimmed.StartsWith('\[') -and $trimmed.IndexOf('\]', 2) -lt 0)) {
            $buf = New-Object System.Collections.Generic.List[string]
            $firstRest = $trimmed.Substring(2).Trim()
            if ($firstRest -ne "") { $buf.Add($firstRest) }
            $i++
            while ($i -lt $cnt) {
                $lt = $mdLines[$i].Trim()
                if ($lt -eq '\]') { $i++; break }
                if ($lt.EndsWith('\]')) {
                    $before = $lt.Substring(0, $lt.Length - 2).Trim()
                    if ($before -ne "") { $buf.Add($before) }
                    $i++; break
                }
                $buf.Add($mdLines[$i])
                $i++
            }
            Add-MathExpr $exprMap $true (($buf -join " "))
            continue
        }
        if ($trimmed -match '^\$\$(.+)\$\$$') {
            Add-MathExpr $exprMap $true $Matches[1]
            $i++
            continue
        }
        if ($trimmed -match '^\\\[(.+)\\\]$') {
            Add-MathExpr $exprMap $true $Matches[1]
            $i++
            continue
        }
        # Strip inline code before scanning inline math
        $noCode = [regex]::Replace($mdLines[$i], '`[^`]+`', '')
        foreach ($m in [regex]::Matches($noCode, '\$\$([^\r\n]+?)\$\$')) {
            Add-MathExpr $exprMap $true $m.Groups[1].Value
        }
        foreach ($m in [regex]::Matches($noCode, '\\\[([^\r\n]+?)\\\]')) {
            Add-MathExpr $exprMap $true $m.Groups[1].Value
        }
        $noDisp = [regex]::Replace($noCode, '\$\$[^\r\n]+?\$\$', '')
        $noDisp = [regex]::Replace($noDisp, '\\\[[^\r\n]+?\\\]', '')
        foreach ($m in [regex]::Matches($noDisp, '\\\(([^\r\n]+?)\\\)')) {
            Add-MathExpr $exprMap $false $m.Groups[1].Value
        }
        $noParen = [regex]::Replace($noDisp, '\\\([^\r\n]+?\\\)', '')
        foreach ($m in [regex]::Matches($noParen, '(?<!\\)\$(?!\s)([^\$\r\n]+?)(?<!\s)\$')) {
            Add-MathExpr $exprMap $false $m.Groups[1].Value
        }
        $i++
    }
}

function Precompute-PandocMathForWorkbook($workbook) {
    $script:PandocMathCache.Clear()
    $exprMap = New-Object 'System.Collections.Generic.Dictionary[string,object]'
    if ($workbook.Title -ne "") { Collect-MathFromLines @($workbook.Title) $exprMap }
    if ($subTitleText -ne "")   { Collect-MathFromLines @($subTitleText) $exprMap }
    foreach ($ch in $workbook.Chapters) {
        if ($ch.Title -ne "") { Collect-MathFromLines @($ch.Title) $exprMap }
        foreach ($item in $ch.Items) {
            if ($item.Kind -eq "prose") {
                Collect-MathFromLines $item.Lines $exprMap
            } elseif ($item.Kind -eq "callout") {
                if ($item.Title -ne "") { Collect-MathFromLines @($item.Title) $exprMap }
                Collect-MathFromLines $item.Lines $exprMap
            } elseif ($item.Kind -eq "problem") {
                if ($item.Title -ne "")         { Collect-MathFromLines @($item.Title) $exprMap }
                if ($item.HintTitle -ne "")     { Collect-MathFromLines @($item.HintTitle) $exprMap }
                if ($item.AnswerTitle -ne "")   { Collect-MathFromLines @($item.AnswerTitle) $exprMap }
                if ($item.SolutionTitle -ne "") { Collect-MathFromLines @($item.SolutionTitle) $exprMap }
                Collect-MathFromLines $item.ProblemLines $exprMap
                Collect-MathFromLines $item.HintLines $exprMap
                Collect-MathFromLines $item.AnswerLines $exprMap
                Collect-MathFromLines $item.SolutionLines $exprMap
            }
        }
    }

    if ($exprMap.Count -eq 0) { return }

    if ($doKfx) {
        $cjkCount = 0
        foreach ($kv in $exprMap.GetEnumerator()) {
            if ($kv.Value.Tex -match '[\u3000-\u9FFF\uF900-\uFAFF]') { $cjkCount++ }
        }
        if ($cjkCount -gt 0) {
            Write-Host "  [Info] $cjkCount formula(s) contain Japanese text inside LaTeX math (may overlap on Kindle KFX; prefer pure math/ASCII inside `$...`$)."
        }
    }

    if (-not $activePandocMath) { return }

    $guid = [guid]::NewGuid().ToString("N")
    $tmpMd   = Join-Path $env:TEMP "stem_math_${guid}.md"
    $tmpHtml = Join-Path $env:TEMP "stem_math_${guid}.html"
    $tmpOut  = Join-Path $env:TEMP "stem_pan_out_${guid}.log"
    $tmpErr  = Join-Path $env:TEMP "stem_pan_err_${guid}.log"

    $keys = New-Object System.Collections.Generic.List[string]
    $mdSb = New-Object System.Text.StringBuilder
    $idx = 0
    foreach ($kv in $exprMap.GetEnumerator()) {
        $keys.Add($kv.Key)
        $entry = $kv.Value
        [void]$mdSb.AppendLine("<div id=`"MSLOT_$idx`">")
        [void]$mdSb.AppendLine("")
        if ($entry.Display) {
            [void]$mdSb.AppendLine('$$' + $entry.Tex + '$$')
        } else {
            [void]$mdSb.AppendLine('$' + $entry.Tex + '$')
        }
        [void]$mdSb.AppendLine("")
        [void]$mdSb.AppendLine("</div>")
        [void]$mdSb.AppendLine("")
        $idx++
    }

    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($tmpMd, $mdSb.ToString(), $utf8NoBom)

    try {
        $argList = @(
            "`"$tmpMd`"",
            "-f", "markdown+tex_math_dollars",
            "-t", "html5",
            "--mathml",
            "-o", "`"$tmpHtml`""
        )
        $proc = Start-Process -FilePath $pandocExe -ArgumentList $argList -Wait -PassThru -WindowStyle Hidden -RedirectStandardOutput $tmpOut -RedirectStandardError $tmpErr
        if ($proc.ExitCode -eq 0 -and (Test-Path -LiteralPath $tmpHtml)) {
            $htmlOut = [System.IO.File]::ReadAllText($tmpHtml, $utf8NoBom)
            $pat = '<div id="MSLOT_(\d+)">([\s\S]*?)</div>'
            foreach ($m in [regex]::Matches($htmlOut, $pat)) {
                $slotIdx = [int]$m.Groups[1].Value
                $inner = $m.Groups[2].Value
                $mathMatch = [regex]::Match($inner, '<math\b[\s\S]*?</math>')
                if ($mathMatch.Success -and $slotIdx -lt $keys.Count) {
                    $k = $keys[$slotIdx]
                    $script:PandocMathCache[$k] = $mathMatch.Value
                }
            }
        }
    } catch {
        Write-Host "  [Warning] Pandoc batch math failed, falling back to built-in MathML: $($_.Exception.Message)"
    } finally {
        Remove-Item -LiteralPath $tmpMd, $tmpHtml, $tmpOut, $tmpErr -Force -ErrorAction SilentlyContinue
    }
}

function Convert-TexToMathML([string]$tex, [bool]$isDisplay) {
    $trimmed = $tex.Trim()
    $key = $(if ($isDisplay) { "D|" } else { "I|" }) + $trimmed
    if ($script:PandocMathCache.ContainsKey($key)) {
        return $script:PandocMathCache[$key]
    }
    return (Convert-TexToMathMLBuiltin $trimmed $isDisplay)
}

# ============================================================================
# Markdown + STEM Workbook Parser
# Supports: :::problem, :::hint, :::answer, :::solution, :::theorem, :::point,
# :::column, LaTeX math ($...$ / $$...$$), code blocks, tables, images, lists
# ============================================================================
function Convert-StemInline([string]$line, [string]$sourceDir, $imageRegistry, [bool]$forEpub) {
    $tokens = New-Object System.Collections.Generic.List[string]
    $s = $line

    # 1. Inline code (`code`)
    $s = [regex]::Replace($s, '`([^`]+)`', {
        param($m)
        $idx = $tokens.Count
        $tokens.Add('<code>' + (Xml-Escape $m.Groups[1].Value) + '</code>')
        return "___STOK_${idx}___"
    })

    # 2. Display math inline form ($$...$$)
    $s = [regex]::Replace($s, '\$\$([^\r\n]+?)\$\$', {
        param($m)
        $tex = $m.Groups[1].Value.Trim()
        $mml = Convert-TexToMathML $tex $true
        $idx = $tokens.Count
        if ($forEpub) {
            $tokens.Add('<div class="math-block">' + $mml + '</div>')
        } else {
            $escTex = Xml-Escape $tex
            $tokens.Add("<div class=`"math-block katex-target`" data-display=`"1`" data-tex=`"$escTex`">$mml</div>")
        }
        return "___STOK_${idx}___"
    })

    # 2b. Display math inline form (\[...\])
    $s = [regex]::Replace($s, '\\\[([^\r\n]+?)\\\]', {
        param($m)
        $tex = $m.Groups[1].Value.Trim()
        $mml = Convert-TexToMathML $tex $true
        $idx = $tokens.Count
        if ($forEpub) {
            $tokens.Add('<div class="math-block">' + $mml + '</div>')
        } else {
            $escTex = Xml-Escape $tex
            $tokens.Add("<div class=`"math-block katex-target`" data-display=`"1`" data-tex=`"$escTex`">$mml</div>")
        }
        return "___STOK_${idx}___"
    })

    # 3a. Inline math (\(...\))
    $s = [regex]::Replace($s, '\\\(([^\r\n]+?)\\\)', {
        param($m)
        $tex = $m.Groups[1].Value.Trim()
        $mml = Convert-TexToMathML $tex $false
        $idx = $tokens.Count
        if ($forEpub) {
            $tokens.Add('<span class="math-inline">' + $mml + '</span>')
        } else {
            $escTex = Xml-Escape $tex
            $tokens.Add("<span class=`"math-inline katex-target`" data-display=`"0`" data-tex=`"$escTex`">$mml</span>")
        }
        return "___STOK_${idx}___"
    })

    # 3b. Inline math ($...$)
    $s = [regex]::Replace($s, '(?<!\\)\$(?!\s)([^\$\r\n]+?)(?<!\s)\$', {
        param($m)
        $tex = $m.Groups[1].Value.Trim()
        $mml = Convert-TexToMathML $tex $false
        $idx = $tokens.Count
        if ($forEpub) {
            $tokens.Add('<span class="math-inline">' + $mml + '</span>')
        } else {
            $escTex = Xml-Escape $tex
            $tokens.Add("<span class=`"math-inline katex-target`" data-display=`"0`" data-tex=`"$escTex`">$mml</span>")
        }
        return "___STOK_${idx}___"
    })

    # 4. Inline Images: ![alt](path)
    $s = [regex]::Replace($s, '!\[([^\]]*)\]\(([^)]+)\)', {
        param($m)
        $alt = Xml-Escape $m.Groups[1].Value
        $rawPath = $m.Groups[2].Value.Trim().Trim('"').Trim("'")
        $resolved = $null
        if (Test-Path -LiteralPath $rawPath -PathType Leaf) {
            $resolved = (Get-Item -LiteralPath $rawPath).FullName
        } elseif ($sourceDir -ne "") {
            $tryRel = Join-Path $sourceDir $rawPath
            if (Test-Path -LiteralPath $tryRel -PathType Leaf) { $resolved = (Get-Item -LiteralPath $tryRel).FullName }
        }
        $idx = $tokens.Count
        if ($resolved) {
            if ($forEpub) {
                $key = $resolved.ToLowerInvariant()
                if (-not $imageRegistry.ContainsKey($key)) {
                    $ext = [System.IO.Path]::GetExtension($resolved).ToLowerInvariant()
                    $imgNum = $imageRegistry.Count + 1
                    $imageRegistry[$key] = [PSCustomObject]@{
                        SourcePath = $resolved
                        EpubName   = "images/img_${imgNum}${ext}"
                        MimeType   = (Get-ImageMime $resolved)
                        ItemId     = "img_${imgNum}"
                    }
                }
                $info = $imageRegistry[$key]
                $tokens.Add("<figure class=`"fig`"><img src=`"$($info.EpubName)`" alt=`"$alt`" />" + $(if ($alt -ne "") { "<figcaption>$alt</figcaption>" } else { "" }) + "</figure>")
            } else {
                $mime = Get-ImageMime $resolved
                $b64 = [Convert]::ToBase64String([System.IO.File]::ReadAllBytes($resolved))
                $tokens.Add("<figure class=`"fig`"><img src=`"data:$mime;base64,$b64`" alt=`"$alt`" />" + $(if ($alt -ne "") { "<figcaption>$alt</figcaption>" } else { "" }) + "</figure>")
            }
        } else {
            $tokens.Add("<span class=`"img-missing`">[Image not found: $(Xml-Escape $rawPath)]</span>")
        }
        return "___STOK_${idx}___"
    })

    # 5. Links: [text](url)
    $s = [regex]::Replace($s, '\[([^\]]+)\]\((https?://[^)]+)\)', {
        param($m)
        $idx = $tokens.Count
        $tokens.Add('<a href="' + (Xml-Escape $m.Groups[2].Value) + '">' + (Xml-Escape $m.Groups[1].Value) + '</a>')
        return "___STOK_${idx}___"
    })

    # 6. Escape remaining XML chars
    $s = Xml-Escape $s

    # 7. Bold (**text**) & Italic (*text*) & Strikethrough (~~text~~)
    $s = [regex]::Replace($s, '\*\*([^\r\n\*]+?)\*\*', '<strong>$1</strong>')
    $s = [regex]::Replace($s, '(?<!\*)\*([^\r\n\*]+?)\*(?!\*)', '<em>$1</em>')
    $s = [regex]::Replace($s, '~~([^\r\n~]+?)~~', '<del>$1</del>')

    # 8. Restore tokens
    for ($i = $tokens.Count - 1; $i -ge 0; $i--) {
        $s = $s.Replace("___STOK_${i}___", $tokens[$i])
    }
    return $s
}

function Emit-DisplayMathHtml([string]$tex, [bool]$forEpub) {
    $t = $tex.Trim()
    if ($t -eq "") { return "" }
    $mml = Convert-TexToMathML $t $true
    if ($forEpub) {
        return "<div class=`"math-block`">$mml</div>"
    }
    $escTex = Xml-Escape $t
    return "<div class=`"math-block katex-target`" data-display=`"1`" data-tex=`"$escTex`">$mml</div>"
}

function Render-MarkdownLines([string[]]$mdLines, [string]$sourceDir, $imageRegistry, [bool]$forEpub) {
    $sb = New-Object System.Text.StringBuilder
    $i = 0
    $cnt = $mdLines.Count

    while ($i -lt $cnt) {
        $startI = $i
        $line = $mdLines[$i]
        $trimmed = $line.Trim()

        # Blank line
        if ($trimmed -eq "") {
            $i++
            continue
        }

        # Fenced Code Block (```lang ... ```)
        if ($trimmed -match '^```(.*)$') {
            $lang = $Matches[1].Trim()
            $i++
            $codeLines = New-Object System.Collections.Generic.List[string]
            while ($i -lt $cnt -and -not ($mdLines[$i].Trim() -match '^```$')) {
                $codeLines.Add($mdLines[$i])
                $i++
            }
            if ($i -lt $cnt) { $i++ }
            $langBadge = if ($lang -ne "") { "<div class=`"code-lang`">$(Xml-Escape $lang)</div>" } else { "" }
            if ($codeLineNums) {
                $codeSb = New-Object System.Text.StringBuilder
                for ($li = 0; $li -lt $codeLines.Count; $li++) {
                    $numStr = ($li + 1).ToString().PadLeft(2, ' ')
                    [void]$codeSb.AppendLine("<span class=`"ln`">$numStr | </span>$(Xml-Escape $codeLines[$li])")
                }
                [void]$sb.AppendLine("<div class=`"code-wrap`">$langBadge<pre><code>$($codeSb.ToString().TrimEnd([char[]]@([char]13, [char]10)))</code></pre></div>")
            } else {
                $codeJoined = ($codeLines -join "`n")
                [void]$sb.AppendLine("<div class=`"code-wrap`">$langBadge<pre><code>$(Xml-Escape $codeJoined)</code></pre></div>")
            }
            continue
        }

        # Multi-line Display Math Block ($$ ... $$), including opening text on first line
        if ($trimmed -eq '$$' -or ($trimmed.StartsWith('$$') -and $trimmed.IndexOf('$$', 2) -lt 0)) {
            $mathLines = New-Object System.Collections.Generic.List[string]
            $firstRest = $trimmed.Substring(2).Trim()
            if ($firstRest -ne "") { $mathLines.Add($firstRest) }
            $i++
            while ($i -lt $cnt) {
                $lt = $mdLines[$i].Trim()
                if ($lt -eq '$$') { $i++; break }
                if ($lt.EndsWith('$$')) {
                    $before = $lt.Substring(0, $lt.Length - 2).Trim()
                    if ($before -ne "") { $mathLines.Add($before) }
                    $i++; break
                }
                $mathLines.Add($mdLines[$i])
                $i++
            }
            $mHtml = Emit-DisplayMathHtml (($mathLines -join " ")) $forEpub
            if ($mHtml -ne "") { [void]$sb.AppendLine($mHtml) }
            continue
        }

        # Multi-line Display Math Block (\[ ... \])
        if ($trimmed -eq '\[' -or ($trimmed.StartsWith('\[') -and $trimmed.IndexOf('\]', 2) -lt 0)) {
            $mathLines = New-Object System.Collections.Generic.List[string]
            $firstRest = $trimmed.Substring(2).Trim()
            if ($firstRest -ne "") { $mathLines.Add($firstRest) }
            $i++
            while ($i -lt $cnt) {
                $lt = $mdLines[$i].Trim()
                if ($lt -eq '\]') { $i++; break }
                if ($lt.EndsWith('\]')) {
                    $before = $lt.Substring(0, $lt.Length - 2).Trim()
                    if ($before -ne "") { $mathLines.Add($before) }
                    $i++; break
                }
                $mathLines.Add($mdLines[$i])
                $i++
            }
            $mHtml = Emit-DisplayMathHtml (($mathLines -join " ")) $forEpub
            if ($mHtml -ne "") { [void]$sb.AppendLine($mHtml) }
            continue
        }

        # Single-line Display Math ($$ ... $$ or \[ ... \])
        if ($trimmed -match '^\$\$(.+)\$\$$') {
            $mHtml = Emit-DisplayMathHtml $Matches[1] $forEpub
            if ($mHtml -ne "") { [void]$sb.AppendLine($mHtml) }
            $i++
            continue
        }
        if ($trimmed -match '^\\\[(.+)\\\]$') {
            $mHtml = Emit-DisplayMathHtml $Matches[1] $forEpub
            if ($mHtml -ne "") { [void]$sb.AppendLine($mHtml) }
            $i++
            continue
        }

        # Manual page break
        if ($trimmed -match '^(\[newpage\]|\[pagebreak\]|={3,})$') {
            [void]$sb.AppendLine('<div class="page-break">&#160;</div>')
            $i++
            continue
        }

        # Horizontal rule
        if ($trimmed -match '^(-{3,}|\*{3,})$') {
            [void]$sb.AppendLine('<hr />')
            $i++
            continue
        }

        # Headings (# through ###### inside prose/boxes/blockquotes)
        if ($trimmed -match '^(#{1,6})\s+(.+)$') {
            $lvl = $Matches[1].Length
            $tag = if ($lvl -le 3) { "h3" } else { "h4" }
            $h = Convert-StemInline ($Matches[2].Trim()) $sourceDir $imageRegistry $forEpub
            [void]$sb.AppendLine("<$tag>$h</$tag>")
            $i++
            continue
        }

        # Markdown Table
        if ($trimmed.StartsWith("|") -and ($i + 1) -lt $cnt -and $mdLines[$i + 1].Trim() -match '^\|[\s\-\:\|]+\|?$') {
            $hdrCells = ($trimmed.Trim('|')) -split '\|'
            $i += 2
            [void]$sb.AppendLine('<div class="table-wrap"><table><thead><tr>')
            foreach ($hc in $hdrCells) {
                $cHtml = Convert-StemInline ($hc.Trim()) $sourceDir $imageRegistry $forEpub
                [void]$sb.AppendLine("<th>$cHtml</th>")
            }
            [void]$sb.AppendLine('</tr></thead><tbody>')
            while ($i -lt $cnt -and $mdLines[$i].Trim().StartsWith("|")) {
                $rowCells = ($mdLines[$i].Trim().Trim('|')) -split '\|'
                [void]$sb.AppendLine('<tr>')
                foreach ($rc in $rowCells) {
                    $rHtml = Convert-StemInline ($rc.Trim()) $sourceDir $imageRegistry $forEpub
                    [void]$sb.AppendLine("<td>$rHtml</td>")
                }
                [void]$sb.AppendLine('</tr>')
                $i++
            }
            [void]$sb.AppendLine('</tbody></table></div>')
            continue
        }

        # Blockquote (> ...)
        if ($trimmed -match '^>\s?(.*)$') {
            $qLines = New-Object System.Collections.Generic.List[string]
            while ($i -lt $cnt -and $mdLines[$i].Trim() -match '^>\s?(.*)$') {
                $qLines.Add($Matches[1])
                $i++
            }
            $innerQ = Render-MarkdownLines ($qLines.ToArray()) $sourceDir $imageRegistry $forEpub
            [void]$sb.AppendLine("<blockquote>$innerQ</blockquote>")
            continue
        }

        # Unordered List (- or *)
        if ($trimmed -match '^[\-\*]\s+(.+)$') {
            [void]$sb.AppendLine('<ul>')
            while ($i -lt $cnt -and $mdLines[$i].Trim() -match '^[\-\*]\s+(.+)$') {
                $liHtml = Convert-StemInline ($Matches[1].Trim()) $sourceDir $imageRegistry $forEpub
                [void]$sb.AppendLine("<li>$liHtml</li>")
                $i++
            }
            [void]$sb.AppendLine('</ul>')
            continue
        }

        # Ordered List (1. 2. ...; preserve start number across interspersed blocks)
        if ($trimmed -match '^(\d+)\.\s+(.+)$') {
            $olStart = [int]$Matches[1]
            if ($olStart -ne 1) {
                [void]$sb.AppendLine("<ol start=`"$olStart`">")
            } else {
                [void]$sb.AppendLine('<ol>')
            }
            while ($i -lt $cnt -and $mdLines[$i].Trim() -match '^\d+\.\s+(.+)$') {
                $liHtml = Convert-StemInline ($Matches[1].Trim()) $sourceDir $imageRegistry $forEpub
                [void]$sb.AppendLine("<li>$liHtml</li>")
                $i++
            }
            [void]$sb.AppendLine('</ol>')
            continue
        }

        # Normal paragraph (collect consecutive plain lines; ALWAYS consume at least the current line)
        $pLines = New-Object System.Collections.Generic.List[string]
        while ($i -lt $cnt) {
            $curT = $mdLines[$i].Trim()
            if ($pLines.Count -gt 0) {
                if ($curT -eq "" -or $curT -match '^(```|\$\$|\\\[|#{1,6}\s|[\-\*]\s|\d+\.\s|>\s?|(-{3,}|\*{3,}|={3,})$|(\[newpage\]|\[pagebreak\])$)') {
                    break
                }
                if ($curT.StartsWith("|") -and ($i + 1) -lt $cnt -and $mdLines[$i + 1].Trim() -match '^\|[\s\-\:\|]+\|?$') {
                    break
                }
            }
            $pLines.Add((Convert-StemInline $curT $sourceDir $imageRegistry $forEpub))
            $i++
        }
        if ($pLines.Count -gt 0) {
            $pHtml = ($pLines -join "<br />")
            [void]$sb.AppendLine("<p>$pHtml</p>")
        }

        # Ironclad loop progress guard
        if ($i -eq $startI) {
            [void]$sb.AppendLine("<p>$(Convert-StemInline $trimmed $sourceDir $imageRegistry $forEpub)</p>")
            $i++
        }
    }

    return $sb.ToString()
}

# ============================================================================
# Workbook Structural Parser
# Splits into Chapters and Structured Items (Prose, Box, Problem-Set)
# ============================================================================
function Parse-Workbook([string]$rawText, [string]$fallbackTitle, [string]$sourceDir) {
    $lines = $rawText -split "`r?`n"
    $bookTitle = $fallbackTitle
    $chapters = New-Object System.Collections.Generic.List[object]

    $curChapTitle = ""
    $curItems = New-Object System.Collections.Generic.List[object]
    $plainBuf = New-Object System.Collections.Generic.List[string]
    $firstNonEmptyHandled = $false
    $problemCounter = 0
    $lastProblem = $null

    function Flush-Plain($buf, $items, $srcDir) {
        if ($buf.Count -gt 0) {
            $items.Add([PSCustomObject]@{
                Kind      = "prose"
                Lines     = $buf.ToArray()
                SourceDir = $srcDir
            })
            $buf.Clear()
        }
    }

    $i = 0
    while ($i -lt $lines.Count) {
        $line = $lines[$i]
        $trimmed = $line.Trim()

        # First # heading becomes book title
        if (-not $firstNonEmptyHandled -and $trimmed -ne "") {
            $firstNonEmptyHandled = $true
            if ($trimmed -match '^#\s+(.+)$') {
                $bookTitle = $Matches[1].Trim()
                $i++
                continue
            }
        }

        # Chapter heading (# or ##)
        if ($trimmed -match '^#{1,2}\s+(.+)$') {
            $hText = $Matches[1].Trim()
            Flush-Plain $plainBuf $curItems $sourceDir
            if ($curItems.Count -gt 0 -or $curChapTitle -ne "") {
                $chapters.Add([PSCustomObject]@{
                    Title = $curChapTitle
                    Items = $curItems
                })
                $curItems = New-Object System.Collections.Generic.List[object]
            }
            $curChapTitle = $hText
            $lastProblem = $null
            $i++
            continue
        }

        # Fenced code block inside plain prose (avoid confusing ::: inside code)
        if ($trimmed -match '^```') {
            $plainBuf.Add($line)
            $i++
            while ($i -lt $lines.Count) {
                $plainBuf.Add($lines[$i])
                if ($lines[$i].Trim() -match '^```$') { $i++; break }
                $i++
            }
            continue
        }

        # Custom Workbook Block: :::type [optional title] ... :::
        if ($trimmed -match '^:::\s*([A-Za-z_]+)(?:\s+(.*))?$') {
            $bType = $Matches[1].ToLowerInvariant()
            $bTitle = if ($Matches[2]) { $Matches[2].Trim() } else { "" }
            $i++
            $bLines = New-Object System.Collections.Generic.List[string]
            $inCode = $false
            while ($i -lt $lines.Count) {
                $bt = $lines[$i].Trim()
                if ($bt -match '^```') { $inCode = -not $inCode }
                if (-not $inCode -and $bt -eq ':::') { $i++; break }
                $bLines.Add($lines[$i])
                $i++
            }

            if ($bType -in @("problem", "question", "q")) {
                Flush-Plain $plainBuf $curItems $sourceDir
                $problemCounter++
                $pLabel = if ($bTitle -ne "") { $bTitle } else { "$LBL_Q_PREFIX $problemCounter" }
                $pObj = [PSCustomObject]@{
                    Kind          = "problem"
                    Number        = $problemCounter
                    Id            = "prob-$problemCounter"
                    AnsId         = "ans-$problemCounter"
                    Title         = $pLabel
                    ProblemLines  = $bLines.ToArray()
                    HintLines     = $null
                    HintTitle     = $LBL_HINT
                    AnswerLines   = $null
                    AnswerTitle   = $LBL_ANSWER
                    SolutionLines = $null
                    SolutionTitle = $LBL_SOLUTION
                    SourceDir     = $sourceDir
                }
                $curItems.Add($pObj)
                $lastProblem = $pObj
                continue
            }

            if ($bType -eq "hint" -and $null -ne $lastProblem) {
                $lastProblem.HintLines = $bLines.ToArray()
                if ($bTitle -ne "") { $lastProblem.HintTitle = $bTitle }
                continue
            }

            if ($bType -in @("answer", "ans") -and $null -ne $lastProblem) {
                $lastProblem.AnswerLines = $bLines.ToArray()
                if ($bTitle -ne "") { $lastProblem.AnswerTitle = $bTitle }
                continue
            }

            if ($bType -in @("solution", "sol", "explanation") -and $null -ne $lastProblem) {
                $lastProblem.SolutionLines = $bLines.ToArray()
                if ($bTitle -ne "") { $lastProblem.SolutionTitle = $bTitle }
                continue
            }

            # Standalone callout boxes: theorem / formula / point / note / column
            Flush-Plain $plainBuf $curItems $sourceDir
            $lastProblem = $null
            $curItems.Add([PSCustomObject]@{
                Kind      = "callout"
                BoxType   = $bType
                Title     = $bTitle
                Lines     = $bLines.ToArray()
                SourceDir = $sourceDir
            })
            continue
        }

        $plainBuf.Add($line)
        $i++
    }

    Flush-Plain $plainBuf $curItems $sourceDir
    if ($curItems.Count -gt 0 -or $curChapTitle -ne "" -or $chapters.Count -eq 0) {
        $chapters.Add([PSCustomObject]@{
            Title = $curChapTitle
            Items = $curItems
        })
    }

    return [PSCustomObject]@{
        Title    = $bookTitle
        Chapters = $chapters
    }
}

# ============================================================================
# Render Workbook Chapters with Selected Answer Mode
# ============================================================================
function Render-AnswerBlockHtml($prob, [string]$probTargetHref, $imageRegistry, [bool]$forEpub) {
    $sb = New-Object System.Text.StringBuilder
    $hasAns = ($null -ne $prob.AnswerLines -and $prob.AnswerLines.Count -gt 0)
    $hasSol = ($null -ne $prob.SolutionLines -and $prob.SolutionLines.Count -gt 0)
    if (-not $hasAns -and -not $hasSol) { return "" }

    $backLink = if ($probTargetHref -ne "") { "<a class=`"jump-link`" href=`"$probTargetHref`">$LBL_BACK_PROB</a>" } else { "" }
    $probTitleHtml = Convert-StemInline $prob.Title $prob.SourceDir $imageRegistry $forEpub
    [void]$sb.AppendLine("<div id=`"$($prob.AnsId)`" class=`"box box-answer`">")
    [void]$sb.AppendLine("  <div class=`"box-header`"><span class=`"box-title`">$probTitleHtml &#8212; $LBL_ANS_SOL</span>$backLink</div>")
    [void]$sb.AppendLine('  <div class="box-body">')

    if ($hasAns) {
        $ansTitleHtml = Convert-StemInline $prob.AnswerTitle $prob.SourceDir $imageRegistry $forEpub
        $ansHtml = Render-MarkdownLines $prob.AnswerLines $prob.SourceDir $imageRegistry $forEpub
        [void]$sb.AppendLine("    <div class=`"ans-section`"><div class=`"sub-label`">$ansTitleHtml</div>$ansHtml</div>")
    }
    if ($hasSol) {
        $solTitleHtml = Convert-StemInline $prob.SolutionTitle $prob.SourceDir $imageRegistry $forEpub
        $solHtml = Render-MarkdownLines $prob.SolutionLines $prob.SourceDir $imageRegistry $forEpub
        [void]$sb.AppendLine("    <div class=`"sol-section`"><div class=`"sub-label`">$solTitleHtml</div>$solHtml</div>")
    }

    [void]$sb.AppendLine('  </div>')
    [void]$sb.AppendLine('</div>')
    return $sb.ToString()
}

function Render-ChapterBody($chap, [int]$chapIdx, [string]$activeAnswerMode, $imageRegistry, [bool]$forEpub, $bookAnswerList) {
    $sb = New-Object System.Text.StringBuilder
    $chapAnswers = New-Object System.Collections.Generic.List[object]
    $chFileName = "ch" + ($chapIdx + 1).ToString("000") + ".xhtml"
    $isFirstProbInChap = $true

    foreach ($item in $chap.Items) {
        if ($item.Kind -eq "prose") {
            $html = Render-MarkdownLines $item.Lines $item.SourceDir $imageRegistry $forEpub
            [void]$sb.AppendLine($html)
            continue
        }

        if ($item.Kind -eq "callout") {
            $defTitle = switch ($item.BoxType) {
                "theorem" { $LBL_THEOREM }
                "formula" { $LBL_THEOREM }
                "point"   { $LBL_POINT }
                "note"    { $LBL_POINT }
                "column"  { $LBL_COLUMN }
                default   { $LBL_POINT }
            }
            $cTitle = if ($item.Title -ne "") { $item.Title } else { $defTitle }
            $cTitleHtml = Convert-StemInline $cTitle $item.SourceDir $imageRegistry $forEpub
            $cClass = if ($item.BoxType -in @("theorem", "formula")) { "box-theorem" } elseif ($item.BoxType -eq "column") { "box-column" } else { "box-point" }
            $inner = Render-MarkdownLines $item.Lines $item.SourceDir $imageRegistry $forEpub
            [void]$sb.AppendLine("<div class=`"box $cClass`"><div class=`"box-header`"><span class=`"box-title`">$cTitleHtml</span></div><div class=`"box-body`">$inner</div></div>")
            continue
        }

        if ($item.Kind -eq "problem") {
            if ($pbPerProblem -and (-not $isFirstProbInChap)) {
                [void]$sb.AppendLine('<div class="page-break">&#160;</div>')
            }
            $isFirstProbInChap = $false

            $hasAnsOrSol = (($null -ne $item.AnswerLines -and $item.AnswerLines.Count -gt 0) -or ($null -ne $item.SolutionLines -and $item.SolutionLines.Count -gt 0))
            $ansHref = ""
            if ($hasAnsOrSol) {
                if ($activeAnswerMode -eq "end_of_chapter") {
                    $ansHref = "#$($item.AnsId)"
                } elseif ($activeAnswerMode -eq "end_of_book") {
                    $ansHref = if ($forEpub) { "answers.xhtml#$($item.AnsId)" } else { "#$($item.AnsId)" }
                }
            }

            $pBody = Render-MarkdownLines $item.ProblemLines $item.SourceDir $imageRegistry $forEpub
            $goLinkHtml = if ($ansHref -ne "") { "<a class=`"jump-link`" href=`"$ansHref`">$LBL_GO_ANS</a>" } else { "" }

            $pTitleHtml = Convert-StemInline $item.Title $item.SourceDir $imageRegistry $forEpub
            [void]$sb.AppendLine("<div id=`"$($item.Id)`" class=`"box box-problem`">")
            [void]$sb.AppendLine("  <div class=`"box-header`"><span class=`"box-title`">$pTitleHtml</span>$goLinkHtml</div>")
            [void]$sb.AppendLine("  <div class=`"box-body`">$pBody</div>")

            if ($showHint -and $null -ne $item.HintLines -and $item.HintLines.Count -gt 0) {
                $hTitleHtml = Convert-StemInline $item.HintTitle $item.SourceDir $imageRegistry $forEpub
                $hBody = Render-MarkdownLines $item.HintLines $item.SourceDir $imageRegistry $forEpub
                [void]$sb.AppendLine("  <div class=`"hint-box`"><div class=`"sub-label`">$hTitleHtml</div>$hBody</div>")
            }
            [void]$sb.AppendLine('</div>')

            if ($hasAnsOrSol -and $activeAnswerMode -ne "hide") {
                if ($activeAnswerMode -eq "inline") {
                    [void]$sb.AppendLine((Render-AnswerBlockHtml $item "" $imageRegistry $forEpub))
                } elseif ($activeAnswerMode -eq "nextpage") {
                    [void]$sb.AppendLine('<div class="page-break">&#160;</div>')
                    [void]$sb.AppendLine((Render-AnswerBlockHtml $item "" $imageRegistry $forEpub))
                } elseif ($activeAnswerMode -eq "end_of_chapter") {
                    $chapAnswers.Add($item)
                } elseif ($activeAnswerMode -eq "end_of_book") {
                    $bookAnswerList.Add([PSCustomObject]@{
                        Problem    = $item
                        SourceHref = if ($forEpub) { "$chFileName#$($item.Id)" } else { "#$($item.Id)" }
                    })
                }
            }
        }
    }

    if ($activeAnswerMode -eq "end_of_chapter" -and $chapAnswers.Count -gt 0) {
        [void]$sb.AppendLine('<div class="page-break">&#160;</div>')
        [void]$sb.AppendLine("<h2 class=`"ans-chapter-title`">$LBL_CHAP_ANS</h2>")
        foreach ($ca in $chapAnswers) {
            [void]$sb.AppendLine((Render-AnswerBlockHtml $ca "#$($ca.Id)" $imageRegistry $forEpub))
        }
    }

    return $sb.ToString()
}

# ============================================================================
# Shared CSS Builder (Horizontal STEM Workbook + E-Ink Optimization)
# ============================================================================
function Get-WorkbookCss([bool]$forEpub, [int]$wMm, [int]$hMm, [double]$mgLR, [double]$mgTB, [int]$fsPt, [string]$titleForHeader, [bool]$forStandaloneHtml) {
    $cssTitleSafe = $titleForHeader.Replace('\', '\\').Replace('"', '\"')
    $chapBreakCss = if ($chapBreak) { "break-before: page; page-break-before: always;" } else { "" }

    $boxCss = ""
    if ($boxStyle -eq "modern") {
        $boxCss = @"
.box { box-sizing: border-box; width: 100%; border: 1px solid $themeBorder; border-left: 3.5px solid $themeAccent; border-radius: 3px; margin: 0.75em 0; }
.box-header { background: $themeBoxBg; padding: 0.25em 0.32em; border-bottom: 1px solid $themeBorder; font-weight: bold; display: flex; justify-content: space-between; align-items: center; }
.box-theorem { border-left: 3.5px double $themeAccent; }
.box-answer { border-left: 3.5px dashed $themeAccent; }
"@
    } elseif ($boxStyle -eq "simple") {
        $boxCss = @"
.box { box-sizing: border-box; width: 100%; border-top: 1.5px solid $themeBorder; border-bottom: 1px solid $themeBorder; margin: 0.85em 0; padding-top: 0.15em; }
.box-header { padding: 0.25em 0.15em; font-weight: bold; display: flex; justify-content: space-between; align-items: center; border-bottom: 1px dotted $themeMuted; }
.box-theorem { border-top: 2px double $themeBorder; }
"@
    } else {
        $boxCss = @"
.box { box-sizing: border-box; width: 100%; border: 1.2px solid $themeBorder; margin: 0.75em 0; }
.box-header { background: $themeBoxBg; padding: 0.25em 0.32em; border-bottom: 1.1px solid $themeBorder; font-weight: bold; display: flex; justify-content: space-between; align-items: center; }
.box-theorem { border: 2px double $themeBorder; }
.box-answer { border-style: dashed; }
"@
    }

    $pageCss = ""
    $pdfWidthLockCss = ""
    if (-not $forEpub) {
        $mgTop = $mgTB
        $mgBot = $mgTB
        $marginBoxes = ""
        if (-not $forStandaloneHtml) {
            if ($pdfPageNum -in @("bottom-center", "bottom-left", "bottom-right", "top-right")) {
                $marginBoxes += "  @$pdfPageNum { content: counter(page); font-size: 7.5pt; color: $themeMuted; font-family: $pdfFontFamily; }`n"
                if ($pdfPageNum.StartsWith("bottom-")) { $mgBot = [Math]::Max($mgTB + 2.5, 8.0) }
                elseif ($pdfPageNum.StartsWith("top-")) { $mgTop = [Math]::Max($mgTB + 2.5, 8.0) }
            }
            if ($pdfRunHeader) {
                $hdrPos = if ($pdfPageNum -eq "top-right") { "top-left" } else { "top-center" }
                $marginBoxes += "  @$hdrPos { content: `"$cssTitleSafe`"; font-size: 7pt; color: $themeMuted; font-family: $pdfFontFamily; }`n"
                $mgTop = [Math]::Max($mgTB + 2.5, 8.0)
            }
            $printW = [Math]::Max(($wMm - (2.0 * $mgLR)), 30.0)
            $printWStr = Fmt-Num $printW
            # Lock screen layout width to exact printable width so JS fitAllMath() sees the real PDF width before printing
            $pdfWidthLockCss = @"
html, body { width: ${printWStr}mm; max-width: ${printWStr}mm; box-sizing: border-box; }
@media print { html, body { width: 100%; max-width: 100%; } }
"@
        }
        $mgTopStr = Fmt-Num $mgTop
        $mgBotStr = Fmt-Num $mgBot
        $mgLRStr  = Fmt-Num $mgLR
        $pageCss = @"
@page {
  size: ${wMm}mm ${hMm}mm;
  margin: ${mgTopStr}mm ${mgLRStr}mm ${mgBotStr}mm ${mgLRStr}mm;
  background-color: $themeBg;
$marginBoxes}
@page coverpage {
  margin: 0;
  @bottom-center { content: none; } @bottom-left { content: none; } @bottom-right { content: none; }
  @top-center { content: none; } @top-left { content: none; } @top-right { content: none; }
}
@page frontpage {
  @bottom-center { content: none; } @bottom-left { content: none; } @bottom-right { content: none; }
  @top-center { content: none; } @top-left { content: none; } @top-right { content: none; }
}
"@
    }

    $htmlBgCss = if ($forEpub) { "" } else { "background-color: $themeBg;" }
    $bodySizeCss = if ($forEpub) { "" } else { "font-size: ${fsPt}pt;`n  font-family: $pdfFontFamily;`n  color: $themeFg;`n  background-color: $themeBg;" }
    $standaloneCss = if ($forStandaloneHtml) { "body { max-width: 780px; margin: 0 auto; padding: 24px 28px; }" } else { $pdfWidthLockCss }
    $mathOverflowCss = if ($forEpub -or $forStandaloneHtml) { "overflow-x: auto;" } elseif ($pdfMathAutofit) { "overflow: visible;" } else { "overflow: hidden;" }
    $thBorderBotCss = if ($grayShading) { "" } else { " border-bottom: 2px solid $themeBorder;" }
    $inlineCodePadCss = if ($grayShading) { "padding: 0.05em 0.25em;" } else { "padding: 0 0.15em;" }

    return @"
@charset "UTF-8";
$pageCss
html {
  margin: 0;
  padding: 0;
  writing-mode: horizontal-tb;
  direction: ltr;
  $htmlBgCss
  -webkit-print-color-adjust: exact;
  print-color-adjust: exact;
}
body {
  margin: 0;
  padding: 0;
  line-height: $lineHeight;
  overflow-wrap: break-word;
  word-break: normal;
  $bodySizeCss
}
$standaloneCss
.cover-page {
  page: coverpage;
  break-after: page;
  page-break-after: always;
  text-align: center;
  width: 100%;
  height: 100%;
  display: flex;
  align-items: center;
  justify-content: center;
}
.cover-page img { max-width: 100%; max-height: 100%; object-fit: contain; }
.title-page {
  page: frontpage;
  break-after: page;
  page-break-after: always;
  padding: 18% 6% 0 6%;
  text-align: center;
}
.title-page h1 {
  font-size: 1.7em;
  margin: 0 0 0.6em 0;
  padding-bottom: 0.4em;
  border-bottom: 2px solid $themeBorder;
}
.title-page .subtitle { font-size: 1.05em; color: $themeMuted; margin: 0.6em 0; }
.title-page .author { font-size: 1.05em; margin-top: 2.2em; font-weight: bold; }
.toc-page { page: frontpage; break-after: page; page-break-after: always; }
.toc-page h2 { font-size: 1.3em; border-bottom: 1.5px solid $themeBorder; padding-bottom: 0.25em; margin-top: 0; }
.toc-page ol { padding-left: 1.4em; line-height: 1.8; }
.toc-page a { color: $themeFg; text-decoration: none; }
.chapter { $chapBreakCss }
.chapter.first-chap { break-before: auto; page-break-before: auto; }
h1.chap-title, h2.chap-title, h2.ans-chapter-title {
  font-size: 1.3em;
  margin: 0 0 0.7em 0;
  padding: 0.25em 0.5em;
  border-left: 4px solid $themeAccent;
  border-bottom: 1.5px solid $themeBorder;
  background: $themeBoxBg;
}
h3 { font-size: 1.1em; margin: 1em 0 0.4em 0; border-bottom: 1px dotted $themeMuted; padding-bottom: 0.15em; }
h4 { font-size: 1.0em; margin: 0.8em 0 0.3em 0; }
p { margin: 0.45em 0; }
ul, ol { margin: 0.4em 0; padding-left: 1.2em; }
li { margin: 0.2em 0; }
blockquote {
  margin: 0.55em 0;
  padding: 0.3em 0.55em;
  border-left: 3px solid $themeMuted;
  background: $themeBoxBg;
}
$boxCss
.box-body { padding: 0.36em 0.28em; box-sizing: border-box; }
.box-title { font-size: 1.02em; }
.jump-link { font-size: 0.82em; font-weight: normal; color: $themeFg; text-decoration: underline; margin-left: 0.6em; }
.hint-box {
  margin: 0 0.16em 0.38em 0.16em;
  padding: 0.28em 0.3em;
  border: 1px dotted $themeBorder;
  background: $themeBoxBg;
  font-size: 0.94em;
  box-sizing: border-box;
}
.sub-label {
  display: inline-block;
  font-weight: bold;
  font-size: 0.88em;
  border: 1px solid $themeBorder;
  padding: 0.05em 0.45em;
  margin-bottom: 0.3em;
  background: transparent;
}
.ans-section { margin-bottom: 0.6em; }
.sol-section { border-top: 1px dotted $themeMuted; padding-top: 0.5em; }
.math-block {
  text-align: center;
  margin: 0.7em 0;
  font-size: ${mathScale}em;
  $mathOverflowCss
}
.math-inline { font-size: ${mathScale}em; }
math { font-family: "Cambria Math", "STIX Two Math", "Latin Modern Math", serif; }
.katex-display { margin: 0.5em 0 !important; }
.code-wrap { margin: 0.65em 0; border: 1px solid $themeBorder; background: $themeCodeBg; }
.code-lang {
  font-size: 0.75em;
  font-family: Consolas, "Courier New", monospace;
  padding: 0.15em 0.5em;
  border-bottom: 1px solid $themeBorder;
  background: $themeBoxBg;
  font-weight: bold;
}
pre {
  margin: 0;
  padding: 0.55em 0.7em;
  font-family: Consolas, "BIZ UDGothic", "Courier New", monospace;
  font-size: 0.85em;
  line-height: 1.45;
  white-space: pre-wrap;
  word-break: break-all;
}
code {
  font-family: Consolas, "Courier New", monospace;
  font-size: 0.9em;
  background: $themeCodeBg;
  $inlineCodePadCss
}
pre code { background: transparent; padding: 0; font-size: 1em; }
.ln { color: $themeMuted; user-select: none; }
.table-wrap { margin: 0.7em 0; overflow-x: auto; }
table { border-collapse: collapse; width: 100%; font-size: 0.9em; }
th, td { border: 1px solid $themeBorder; padding: 0.3em 0.45em; text-align: left; vertical-align: top; }
th { background: $themeBoxBg; font-weight: bold;$thBorderBotCss }
figure.fig { margin: 0.7em 0; text-align: center; break-inside: avoid; }
figure.fig img { max-width: 100%; max-height: 70vh; height: auto; }
figcaption { font-size: 0.85em; color: $themeMuted; margin-top: 0.25em; }
hr { border: none; border-top: 1px solid $themeMuted; margin: 1em 0; }
.page-break { break-before: page; page-break-before: always; height: 0; margin: 0; padding: 0; }
.colophon-page { page: frontpage; break-before: page; page-break-before: always; padding-top: 25%; }
.colophon { border-top: 1.5px solid $themeBorder; border-bottom: 1.5px solid $themeBorder; padding: 1em 0.5em; font-size: 0.9em; }
.col-title { font-size: 1.15em; font-weight: bold; margin: 0 0 0.5em 0; }
.col-item { margin: 0.25em 0; }
.col-note { margin-top: 0.6em; font-size: 0.85em; color: $themeMuted; }
"@
}

function Build-ColophonHtml([string]$titleEsc) {
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine('<div class="colophon">')
    [void]$sb.AppendLine("  <p class=`"col-title`">$titleEsc</p>")
    if ($subTitleText -ne "")  { [void]$sb.AppendLine("  <p class=`"col-item`">$(Xml-Escape $subTitleText)</p>") }
    if ($authorName -ne "")    { [void]$sb.AppendLine("  <p class=`"col-item`">$(Xml-Escape $authorName)</p>") }
    if ($publisherName -ne "") { [void]$sb.AppendLine("  <p class=`"col-item`">$(Xml-Escape $publisherName)</p>") }
    if ($colophonDate -ne "")  { [void]$sb.AppendLine("  <p class=`"col-item`">$(Xml-Escape $colophonDate)</p>") }
    if ($colophonNote -ne "")  { [void]$sb.AppendLine("  <p class=`"col-note`">$(Xml-Escape $colophonNote)</p>") }
    [void]$sb.AppendLine('</div>')
    return $sb.ToString()
}

# ============================================================================
# Kobo KEPUB Span Wrapper
# ============================================================================
function Wrap-KoboSpans([string]$bodyHtml, [int]$chapNum) {
    $script:kSeg = 0
    return [regex]::Replace($bodyHtml, '<p>([\s\S]*?)</p>', {
        param($m)
        $script:kSeg++
        return "<p><span class=`"koboSpan`" id=`"kobo.$chapNum.$($script:kSeg)`">$($m.Groups[1].Value)</span></p>"
    })
}

# ============================================================================
# EPUB3 / Kobo KEPUB Generator (Horizontal LTR, Standard MathML, Images, Links)
# ============================================================================
function Add-ZipTextEntry($zip, [string]$name, [string]$content, [System.IO.Compression.CompressionLevel]$level) {
    $entry = $zip.CreateEntry($name, $level)
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    $bytes = $utf8NoBom.GetBytes($content)
    $stream = $entry.Open()
    try { $stream.Write($bytes, 0, $bytes.Length) } finally { $stream.Dispose() }
}

function Add-ZipFileEntry($zip, [string]$name, [string]$filePath) {
    $entry = $zip.CreateEntry($name, [System.IO.Compression.CompressionLevel]::Optimal)
    $bytes = [System.IO.File]::ReadAllBytes($filePath)
    $stream = $entry.Open()
    try { $stream.Write($bytes, 0, $bytes.Length) } finally { $stream.Dispose() }
}

function Build-HorizontalEpub($workbook, [string]$outPath, [string]$coverPath, [string]$activeAnswerMode, [bool]$isKepub) {
    $outDir = Split-Path -Parent $outPath
    if (-not (Test-Path -LiteralPath $outDir)) { New-Item -ItemType Directory -Path $outDir -Force | Out-Null }
    if (Test-Path -LiteralPath $outPath) { Remove-Item -LiteralPath $outPath -Force }

    $bookId = "urn:uuid:" + [guid]::NewGuid().ToString()
    $modTime = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
    $escTitle = Xml-Escape $workbook.Title
    $escAuthor = Xml-Escape $authorName
    $escSub = Xml-Escape $subTitleText

    $imageRegistry = @{}
    $bookAnswerList = New-Object System.Collections.Generic.List[object]

    $epubCss = Get-WorkbookCss $true 0 0 0 0 0 $workbook.Title $false

    $manifestSb = New-Object System.Text.StringBuilder
    $spineSb    = New-Object System.Text.StringBuilder
    $navLiSb    = New-Object System.Text.StringBuilder
    $ncxSb      = New-Object System.Text.StringBuilder
    $playOrder  = 1
    $coverMeta  = ""

    [void]$manifestSb.AppendLine('    <item id="nav" href="nav.xhtml" media-type="application/xhtml+xml" properties="nav" />')
    [void]$manifestSb.AppendLine('    <item id="ncx" href="toc.ncx" media-type="application/x-dtbncx+xml" />')
    [void]$manifestSb.AppendLine('    <item id="css" href="style.css" media-type="text/css" />')

    $tmpZipPath = Join-Path $env:TEMP ("stem_epub_" + [guid]::NewGuid().ToString("N") + ".epub")
    $zip = [System.IO.Compression.ZipFile]::Open($tmpZipPath, [System.IO.Compression.ZipArchiveMode]::Create)
    $epubOk = $false
    try {
        Add-ZipTextEntry $zip "mimetype" "application/epub+zip" ([System.IO.Compression.CompressionLevel]::NoCompression)

        $containerXml = @"
<?xml version="1.0" encoding="UTF-8"?>
<container version="1.0" xmlns="urn:oasis:names:tc:opendocument:xmlns:container">
  <rootfiles>
    <rootfile full-path="OEBPS/content.opf" media-type="application/oebps-package+xml" />
  </rootfiles>
</container>
"@
        Add-ZipTextEntry $zip "META-INF/container.xml" $containerXml ([System.IO.Compression.CompressionLevel]::Optimal)
        Add-ZipTextEntry $zip "OEBPS/style.css" $epubCss ([System.IO.Compression.CompressionLevel]::Optimal)

        if ($coverPath -and (Test-Path -LiteralPath $coverPath)) {
            $cExt = [System.IO.Path]::GetExtension($coverPath).ToLowerInvariant()
            $cName = "cover$cExt"
            $cMime = Get-ImageMime $coverPath
            Add-ZipFileEntry $zip "OEBPS/$cName" $coverPath
            [void]$manifestSb.AppendLine("    <item id=`"cover-image`" href=`"$cName`" media-type=`"$cMime`" properties=`"cover-image`" />")
            [void]$manifestSb.AppendLine('    <item id="coverpage" href="cover.xhtml" media-type="application/xhtml+xml" />')
            [void]$spineSb.AppendLine('    <itemref idref="coverpage" />')
            $coverMeta = "    <meta name=`"cover`" content=`"cover-image`" />`n"

            $coverXhtml = @"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml" xml:lang="ja" lang="ja">
<head>
  <meta charset="UTF-8" />
  <title>$escTitle</title>
  <link rel="stylesheet" type="text/css" href="style.css" />
</head>
<body class="cover-page">
  <img src="$cName" alt="$escTitle" />
</body>
</html>
"@
            Add-ZipTextEntry $zip "OEBPS/cover.xhtml" $coverXhtml ([System.IO.Compression.CompressionLevel]::Optimal)
        }

        if ($addTitlePg) {
            $bookTitleHtml = Convert-StemInline $workbook.Title "" $imageRegistry $true
            $subHtml = if ($subTitleText -ne "") { "<p class=`"subtitle`">" + (Convert-StemInline $subTitleText "" $imageRegistry $true) + "</p>" } else { "" }
            $authorHtml = if ($escAuthor -ne "") { "<p class=`"author`">$escAuthor</p>" } else { "" }
            $titleMathAttr = if (($bookTitleHtml + $subHtml) -match '<math\b') { ' properties="mathml"' } else { '' }
            $titleXhtml = @"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml" xml:lang="ja" lang="ja">
<head>
  <meta charset="UTF-8" />
  <title>$escTitle</title>
  <link rel="stylesheet" type="text/css" href="style.css" />
</head>
<body>
  <div class="title-page">
    <h1>$bookTitleHtml</h1>
    $subHtml
    $authorHtml
  </div>
</body>
</html>
"@
            Add-ZipTextEntry $zip "OEBPS/title.xhtml" $titleXhtml ([System.IO.Compression.CompressionLevel]::Optimal)
            [void]$manifestSb.AppendLine("    <item id=`"titlepage`" href=`"title.xhtml`" media-type=`"application/xhtml+xml`"$titleMathAttr />")
            [void]$spineSb.AppendLine('    <itemref idref="titlepage" />')
            [void]$navLiSb.AppendLine("      <li><a href=`"title.xhtml`">$escTitle</a></li>")
            [void]$ncxSb.AppendLine("    <navPoint id=`"np$playOrder`" playOrder=`"$playOrder`"><navLabel><text>$escTitle</text></navLabel><content src=`"title.xhtml`" /></navPoint>")
            $playOrder++
        }

        for ($i = 0; $i -lt $workbook.Chapters.Count; $i++) {
            $ch = $workbook.Chapters[$i]
            $idxStr = ($i + 1).ToString("000")
            $fileName = "ch$idxStr.xhtml"
            $itemId = "ch$idxStr"
            $chLabelRaw = if ($ch.Title -ne "") { $ch.Title } else { $workbook.Title }
            $chLabelEsc = Xml-Escape $chLabelRaw
            $h2Html = if ($ch.Title -ne "") { "<h2 class=`"chap-title`">" + (Convert-StemInline $ch.Title "" $imageRegistry $true) + "</h2>`n" } else { "" }

            $chBody = Render-ChapterBody $ch $i $activeAnswerMode $imageRegistry $true $bookAnswerList
            if ($isKepub) { $chBody = Wrap-KoboSpans $chBody ($i + 1) }

            $hasMathAttr = if (($h2Html + $chBody) -match '<math\b') { ' properties="mathml"' } else { '' }
            $chXhtml = @"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml" xmlns:epub="http://www.idpf.org/2007/ops" xml:lang="ja" lang="ja">
<head>
  <meta charset="UTF-8" />
  <title>$chLabelEsc</title>
  <link rel="stylesheet" type="text/css" href="style.css" />
</head>
<body>
$h2Html$chBody
</body>
</html>
"@
            Add-ZipTextEntry $zip "OEBPS/$fileName" $chXhtml ([System.IO.Compression.CompressionLevel]::Optimal)
            [void]$manifestSb.AppendLine("    <item id=`"$itemId`" href=`"$fileName`" media-type=`"application/xhtml+xml`"$hasMathAttr />")
            [void]$spineSb.AppendLine("    <itemref idref=`"$itemId`" />")
            [void]$navLiSb.AppendLine("      <li><a href=`"$fileName`">$chLabelEsc</a></li>")
            [void]$ncxSb.AppendLine("    <navPoint id=`"np$playOrder`" playOrder=`"$playOrder`"><navLabel><text>$chLabelEsc</text></navLabel><content src=`"$fileName`" /></navPoint>")
            $playOrder++
        }

        # End-of-book answers page
        if ($activeAnswerMode -eq "end_of_book" -and $bookAnswerList.Count -gt 0) {
            $ansSb = New-Object System.Text.StringBuilder
            [void]$ansSb.AppendLine("<h2 class=`"ans-chapter-title`">$LBL_BOOK_ANS</h2>")
            foreach ($entry in $bookAnswerList) {
                [void]$ansSb.AppendLine((Render-AnswerBlockHtml $entry.Problem $entry.SourceHref $imageRegistry $true))
            }
            $ansBody = $ansSb.ToString()
            if ($isKepub) { $ansBody = Wrap-KoboSpans $ansBody 999 }
            $ansMathAttr = if ($ansBody -match '<math\b') { ' properties="mathml"' } else { '' }

            $ansXhtml = @"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml" xmlns:epub="http://www.idpf.org/2007/ops" xml:lang="ja" lang="ja">
<head>
  <meta charset="UTF-8" />
  <title>$LBL_BOOK_ANS</title>
  <link rel="stylesheet" type="text/css" href="style.css" />
</head>
<body>
$ansBody
</body>
</html>
"@
            Add-ZipTextEntry $zip "OEBPS/answers.xhtml" $ansXhtml ([System.IO.Compression.CompressionLevel]::Optimal)
            [void]$manifestSb.AppendLine("    <item id=`"answers`" href=`"answers.xhtml`" media-type=`"application/xhtml+xml`"$ansMathAttr />")
            [void]$spineSb.AppendLine('    <itemref idref="answers" />')
            [void]$navLiSb.AppendLine("      <li><a href=`"answers.xhtml`">$LBL_BOOK_ANS</a></li>")
            [void]$ncxSb.AppendLine("    <navPoint id=`"np$playOrder`" playOrder=`"$playOrder`"><navLabel><text>$LBL_BOOK_ANS</text></navLabel><content src=`"answers.xhtml`" /></navPoint>")
            $playOrder++
        }

        if ($addColophon) {
            $colInner = Build-ColophonHtml $escTitle
            $colXhtml = @"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml" xml:lang="ja" lang="ja">
<head>
  <meta charset="UTF-8" />
  <title>Colophon</title>
  <link rel="stylesheet" type="text/css" href="style.css" />
</head>
<body>
$colInner
</body>
</html>
"@
            Add-ZipTextEntry $zip "OEBPS/colophon.xhtml" $colXhtml ([System.IO.Compression.CompressionLevel]::Optimal)
            [void]$manifestSb.AppendLine('    <item id="colophon" href="colophon.xhtml" media-type="application/xhtml+xml" />')
            [void]$spineSb.AppendLine('    <itemref idref="colophon" />')
        }

        # Embed referenced content images
        foreach ($imgInfo in $imageRegistry.Values) {
            Add-ZipFileEntry $zip ("OEBPS/" + $imgInfo.EpubName) $imgInfo.SourcePath
            [void]$manifestSb.AppendLine("    <item id=`"$($imgInfo.ItemId)`" href=`"$($imgInfo.EpubName)`" media-type=`"$($imgInfo.MimeType)`" />")
        }

        $navXhtml = @"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml" xmlns:epub="http://www.idpf.org/2007/ops" xml:lang="ja" lang="ja">
<head>
  <meta charset="UTF-8" />
  <title>$LBL_TOC</title>
  <link rel="stylesheet" type="text/css" href="style.css" />
</head>
<body>
  <nav epub:type="toc" id="toc">
    <h1>$LBL_TOC</h1>
    <ol>
$($navLiSb.ToString())    </ol>
  </nav>
</body>
</html>
"@
        Add-ZipTextEntry $zip "OEBPS/nav.xhtml" $navXhtml ([System.IO.Compression.CompressionLevel]::Optimal)

        $tocNcx = @"
<?xml version="1.0" encoding="UTF-8"?>
<ncx xmlns="http://www.daisy.org/z3986/2005/ncx/" version="2005-1">
  <head>
    <meta name="dtb:uid" content="$bookId" />
    <meta name="dtb:depth" content="1" />
    <meta name="dtb:totalPageCount" content="0" />
    <meta name="dtb:maxPageNumber" content="0" />
  </head>
  <docTitle><text>$escTitle</text></docTitle>
  <navMap>
$($ncxSb.ToString())  </navMap>
</ncx>
"@
        Add-ZipTextEntry $zip "OEBPS/toc.ncx" $tocNcx ([System.IO.Compression.CompressionLevel]::Optimal)

        $creatorMeta = if ($escAuthor -ne "") { "    <dc:creator>$escAuthor</dc:creator>`n" } else { "" }
        $contentOpf = @"
<?xml version="1.0" encoding="UTF-8"?>
<package xmlns="http://www.idpf.org/2007/opf" version="3.0" unique-identifier="pub-id" xml:lang="ja">
  <metadata xmlns:dc="http://purl.org/dc/elements/1.1/">
    <dc:identifier id="pub-id">$bookId</dc:identifier>
    <dc:title>$escTitle</dc:title>
$creatorMeta    <dc:language>ja</dc:language>
    <meta property="dcterms:modified">$modTime</meta>
$coverMeta  </metadata>
  <manifest>
$($manifestSb.ToString())  </manifest>
  <spine toc="ncx" page-progression-direction="ltr">
$($spineSb.ToString())  </spine>
</package>
"@
        Add-ZipTextEntry $zip "OEBPS/content.opf" $contentOpf ([System.IO.Compression.CompressionLevel]::Optimal)
        $epubOk = $true
    } finally {
        $zip.Dispose()
        if ($epubOk -and (Test-Path -LiteralPath $tmpZipPath)) {
            Move-Item -LiteralPath $tmpZipPath -Destination $outPath -Force
        } else {
            Remove-Item -LiteralPath $tmpZipPath -Force -ErrorAction SilentlyContinue
        }
    }
}

# ============================================================================
# Calibre Converter (AZW3 / KFX / MOBI) with Auto-Skip
# ============================================================================
function Convert-WithCalibre([string]$epubPath, [string]$baseName, [string]$ext, [string]$label) {
    $guid = [guid]::NewGuid().ToString("N")
    $tmpOut = Join-Path $env:TEMP "stem_tmp_${guid}.$ext"
    $tmpLog = Join-Path $env:TEMP "stem_cal_out_${guid}.log"
    $tmpErr = Join-Path $env:TEMP "stem_cal_err_${guid}.log"
    try {
        $calArgs = @("`"$epubPath`"", "`"$tmpOut`"", "--margin-left", "0", "--margin-right", "0", "--margin-top", "4", "--margin-bottom", "4")
        $proc = Start-Process -FilePath $calibreExe -ArgumentList $calArgs -Wait -PassThru -WindowStyle Hidden -RedirectStandardOutput $tmpLog -RedirectStandardError $tmpErr
        if ($proc.ExitCode -ne 0 -or -not (Test-Path -LiteralPath $tmpOut) -or ((Get-Item -LiteralPath $tmpOut).Length -eq 0)) {
            Remove-Item -LiteralPath $tmpOut -Force -ErrorAction SilentlyContinue
            $proc = Start-Process -FilePath $calibreExe -ArgumentList @("`"$epubPath`"", "`"$tmpOut`"") -Wait -PassThru -WindowStyle Hidden -RedirectStandardOutput $tmpLog -RedirectStandardError $tmpErr
        }
        if ($proc.ExitCode -eq 0 -and (Test-Path -LiteralPath $tmpOut) -and ((Get-Item -LiteralPath $tmpOut).Length -gt 0)) {
            $dstDir = Join-Path $OutRoot $ext
            if (-not (Test-Path -LiteralPath $dstDir)) { New-Item -ItemType Directory -Path $dstDir -Force | Out-Null }
            Move-Item -LiteralPath $tmpOut -Destination (Join-Path $dstDir "$baseName.$ext") -Force
            Write-Host "  [OK] $label : output\$ext\$baseName.$ext"
        } else {
            Write-Host "  [Warning] $label skipped (conversion failed or plugin missing)."
        }
    } catch {
        Write-Host "  [Warning] $label skipped ($($_.Exception.Message))."
    } finally {
        Remove-Item -LiteralPath $tmpOut, $tmpLog, $tmpErr -Force -ErrorAction SilentlyContinue
    }
}

# ============================================================================
# Horizontal HTML Builder (for PDF & Standalone HTML, KaTeX + MathML Ready)
# ============================================================================
function Build-WorkbookHtmlDocument($workbook, [string]$coverPath, [string]$activeAnswerMode, [int]$wMm, [int]$hMm, [double]$mgLR, [double]$mgTB, [int]$fsPt, [bool]$forStandaloneHtml) {
    $escTitle = Xml-Escape $workbook.Title
    $escAuthor = Xml-Escape $authorName
    $escSub = Xml-Escape $subTitleText

    $imageRegistry = @{}
    $bookAnswerList = New-Object System.Collections.Generic.List[object]
    $css = Get-WorkbookCss $false $wMm $hMm $mgLR $mgTB $fsPt $workbook.Title $forStandaloneHtml

    $bodySb = New-Object System.Text.StringBuilder
    $hasFrontPage = $false

    if ($coverPath -and (Test-Path -LiteralPath $coverPath)) {
        $hasFrontPage = $true
        $cMime = Get-ImageMime $coverPath
        $b64 = [Convert]::ToBase64String([System.IO.File]::ReadAllBytes($coverPath))
        [void]$bodySb.AppendLine("<section class=`"cover-page`"><img src=`"data:$cMime;base64,$b64`" alt=`"$escTitle`" /></section>")
    }

    if ($addTitlePg) {
        $hasFrontPage = $true
        $bookTitleHtml = Convert-StemInline $workbook.Title "" $imageRegistry $false
        $subHtml = if ($subTitleText -ne "") { "<p class=`"subtitle`">" + (Convert-StemInline $subTitleText "" $imageRegistry $false) + "</p>" } else { "" }
        $authorHtml = if ($escAuthor -ne "") { "<p class=`"author`">$escAuthor</p>" } else { "" }
        [void]$bodySb.AppendLine("<section class=`"title-page`"><h1>$bookTitleHtml</h1>$subHtml$authorHtml</section>")
    }

    if ($addPdfToc -and $workbook.Chapters.Count -gt 1) {
        $hasFrontPage = $true
        [void]$bodySb.AppendLine("<section class=`"toc-page`"><h2>$LBL_TOC</h2><ol>")
        for ($i = 0; $i -lt $workbook.Chapters.Count; $i++) {
            $ch = $workbook.Chapters[$i]
            $lbl = if ($ch.Title -ne "") { Convert-StemInline $ch.Title "" $imageRegistry $false } else { "Chapter " + ($i + 1) }
            $cid = "chap-" + ($i + 1)
            [void]$bodySb.AppendLine("  <li><a href=`"#$cid`">$lbl</a></li>")
        }
        if ($activeAnswerMode -eq "end_of_book") {
            [void]$bodySb.AppendLine("  <li><a href=`"#book-answers`">$LBL_BOOK_ANS</a></li>")
        }
        [void]$bodySb.AppendLine("</ol></section>")
    }

    for ($i = 0; $i -lt $workbook.Chapters.Count; $i++) {
        $ch = $workbook.Chapters[$i]
        $cid = "chap-" + ($i + 1)
        $secClass = if ($i -eq 0 -and (-not $hasFrontPage)) { "chapter first-chap" } else { "chapter" }
        [void]$bodySb.AppendLine("<section id=`"$cid`" class=`"$secClass`">")
        if ($ch.Title -ne "") {
            $chTitleHtml = Convert-StemInline $ch.Title "" $imageRegistry $false
            [void]$bodySb.AppendLine("<h2 class=`"chap-title`">$chTitleHtml</h2>")
        }
        $chHtml = Render-ChapterBody $ch $i $activeAnswerMode $imageRegistry $false $bookAnswerList
        [void]$bodySb.AppendLine($chHtml)
        [void]$bodySb.AppendLine("</section>")
    }

    if ($activeAnswerMode -eq "end_of_book" -and $bookAnswerList.Count -gt 0) {
        [void]$bodySb.AppendLine("<section id=`"book-answers`" class=`"chapter`">")
        [void]$bodySb.AppendLine("<h2 class=`"ans-chapter-title`">$LBL_BOOK_ANS</h2>")
        foreach ($entry in $bookAnswerList) {
            [void]$bodySb.AppendLine((Render-AnswerBlockHtml $entry.Problem $entry.SourceHref $imageRegistry $false))
        }
        [void]$bodySb.AppendLine("</section>")
    }

    if ($addColophon) {
        $colInner = Build-ColophonHtml $escTitle
        [void]$bodySb.AppendLine("<section class=`"colophon-page`">$colInner</section>")
    }

    $katexHead = ""
    $katexScript = ""
    $needAutofit = ((-not $forStandaloneHtml) -and $pdfMathAutofit)
    $needKatex = ($pdfMathEngine -eq "KATEX_AUTO")

    if ($needKatex) {
        $katexHead = @"
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/katex@0.16.11/dist/katex.min.css" />
<script src="https://cdn.jsdelivr.net/npm/katex@0.16.11/dist/katex.min.js"></script>
"@
    }

    if ($needKatex -or $needAutofit) {
        $jsKatexFlag = if ($needKatex) { "true" } else { "false" }
        $jsFitFlag = if ($needAutofit) { "true" } else { "false" }
        $katexScript = @"
<script>
(function() {
  var USE_KATEX = $jsKatexFlag;
  var USE_AUTOFIT = $jsFitFlag;

  function renderAllKatex() {
    if (!USE_KATEX || typeof window.katex === 'undefined') return;
    var nodes = document.querySelectorAll('.katex-target');
    for (var i = 0; i < nodes.length; i++) {
      var el = nodes[i];
      if (el.getAttribute('data-katex-done') === '1') continue;
      var tex = el.getAttribute('data-tex');
      var disp = el.getAttribute('data-display') === '1';
      if (!tex) continue;
      try {
        window.katex.render(tex, el, { displayMode: disp, throwOnError: false, strict: false });
        el.setAttribute('data-katex-done', '1');
      } catch (e) {}
    }
  }

  function getContainerInnerWidth(el) {
    var box = el.closest('.hint-box, .box-body, td, th') || document.body;
    var boxRect = box.getBoundingClientRect();
    var boxCs = window.getComputedStyle(box);
    var padRight = parseFloat(boxCs.paddingRight) || 0;
    var elRect = el.getBoundingClientRect();
    var rightLimit = (boxRect.right - padRight) - elRect.left;
    var w = el.clientWidth || boxRect.width;
    if (rightLimit > 20 && rightLimit < w) w = rightLimit;
    return Math.max(w - 2, 20);
  }

  function measureMathWidth(el) {
    var kHtml = el.querySelector('.katex-html');
    var katex = el.querySelector('.katex');
    var mml = el.querySelector('math');
    var w = 0;
    var targets = [kHtml, katex, mml, el.firstElementChild];
    for (var j = 0; j < targets.length; j++) {
      var t = targets[j];
      if (!t) continue;
      var r = t.getBoundingClientRect ? t.getBoundingClientRect().width : 0;
      var sw = t.scrollWidth || 0;
      if (r > w) w = r;
      if (sw > w) w = sw;
    }
    if ((el.scrollWidth || 0) > w) w = el.scrollWidth;
    return w;
  }

  function fitAllMath() {
    if (!USE_AUTOFIT) return;
    var blocks = document.querySelectorAll('.math-block');
    for (var i = 0; i < blocks.length; i++) {
      var el = blocks[i];
      if (!el.getAttribute('data-orig-fs')) {
        el.setAttribute('data-orig-fs', window.getComputedStyle(el).fontSize);
      }
      var origFs = parseFloat(el.getAttribute('data-orig-fs')) || 12;
      el.style.fontSize = origFs + 'px';
      el.style.zoom = '';
      var availW = getContainerInnerWidth(el);
      var innerW = measureMathWidth(el);
      if (innerW > availW + 0.5) {
        var ratio = (availW / innerW) * 0.95;
        if (ratio < 0.42) ratio = 0.42;
        el.style.fontSize = (origFs * ratio).toFixed(2) + 'px';
        var innerW2 = measureMathWidth(el);
        if (innerW2 > availW + 0.5) {
          var z = (availW / innerW2) * 0.95;
          if (z < 0.42) z = 0.42;
          el.style.zoom = z.toFixed(3);
        }
      }
    }
    // Also shrink exceptionally wide inline math that alone exceeds its box width
    var inlines = document.querySelectorAll('.math-inline');
    for (var k = 0; k < inlines.length; k++) {
      var inl = inlines[k];
      if (!inl.getAttribute('data-orig-fs')) {
        inl.setAttribute('data-orig-fs', window.getComputedStyle(inl).fontSize);
      }
      var oFs = parseFloat(inl.getAttribute('data-orig-fs')) || 12;
      inl.style.fontSize = oFs + 'px';
      var box = inl.closest('.hint-box, .box-body, td, th') || document.body;
      var boxCs = window.getComputedStyle(box);
      var maxW = box.clientWidth - (parseFloat(boxCs.paddingLeft) || 0) - (parseFloat(boxCs.paddingRight) || 0) - 4;
      var mW = measureMathWidth(inl);
      if (maxW > 30 && mW > maxW) {
        var rInl = (maxW / mW) * 0.95;
        if (rInl < 0.5) rInl = 0.5;
        inl.style.fontSize = (oFs * rInl).toFixed(2) + 'px';
      }
    }
  }

  function runAll() {
    renderAllKatex();
    fitAllMath();
  }

  runAll();
  document.addEventListener('DOMContentLoaded', runAll);
  window.addEventListener('load', function() {
    runAll();
    if (document.fonts && document.fonts.ready) {
      document.fonts.ready.then(fitAllMath);
    }
  });
})();
</script>
"@
    }

    return @"
<!DOCTYPE html>
<html lang="ja">
<head>
<meta charset="UTF-8" />
<meta name="viewport" content="width=device-width, initial-scale=1.0" />
<title>$escTitle</title>
$katexHead
<style>
$css
</style>
</head>
<body>
$($bodySb.ToString())
$katexScript
</body>
</html>
"@
}

# ============================================================================
# Horizontal PDF Generator (via Microsoft Edge)
# ============================================================================
function Build-WorkbookPdf($workbook, [string]$coverPath, [string]$baseName, [string]$activeAnswerMode, [string]$label, [int]$wMm, [int]$hMm, [double]$baseMarginLR, [double]$baseMarginTB, [int]$baseFont) {
    $fs = $baseFont + $fontOffset
    if ($fs -lt 6) { $fs = 6 }
    if ($forceFont -ne "") { $fs = To-Int $forceFont $fs }

    $mgLR = $baseMarginLR + $marginOff
    if ($mgLR -lt 1.5) { $mgLR = 1.5 }
    $mgTB = $baseMarginTB + $marginOff
    if ($mgTB -lt 3.0) { $mgTB = 3.0 }
    if ($forceMargin -ne "") {
        $forced = To-Double $forceMargin $mgLR
        $mgLR = [Math]::Max($forced, 1.5)
        $mgTB = [Math]::Max($forced, 3.0)
    }

    $guid = [guid]::NewGuid().ToString("N")
    $tmpHtml = Join-Path $env:TEMP "stem_${guid}.html"
    $tmpPdf  = Join-Path $env:TEMP "stem_${guid}.pdf"
    $tmpProf = Join-Path $env:TEMP "stem_edge_${guid}"
    $tmpOut  = Join-Path $env:TEMP "stem_edge_out_${guid}.log"
    $tmpErr  = Join-Path $env:TEMP "stem_edge_err_${guid}.log"

    $fullHtml = Build-WorkbookHtmlDocument $workbook $coverPath $activeAnswerMode $wMm $hMm $mgLR $mgTB $fs $false
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($tmpHtml, $fullHtml, $utf8NoBom)

    try {
        $uri = (New-Object System.Uri($tmpHtml)).AbsoluteUri
        $argList = @(
            "--headless=new",
            "--disable-gpu",
            "--no-first-run",
            "--no-default-browser-check",
            "--no-pdf-header-footer",
            "--run-all-compositor-stages-before-draw",
            "--virtual-time-budget=10000",
            "--user-data-dir=`"$tmpProf`"",
            "--print-to-pdf=`"$tmpPdf`"",
            "`"$uri`""
        )
        $proc = Start-Process -FilePath $edgeExe -ArgumentList $argList -Wait -PassThru -WindowStyle Hidden -RedirectStandardOutput $tmpOut -RedirectStandardError $tmpErr
        if (Test-Path -LiteralPath $tmpPdf) {
            $outDir = Join-Path $OutRoot "pdf_$label"
            if (-not (Test-Path -LiteralPath $outDir)) { New-Item -ItemType Directory -Path $outDir -Force | Out-Null }
            $outPdf = Join-Path $outDir "${baseName}_${label}.pdf"
            Move-Item -LiteralPath $tmpPdf -Destination $outPdf -Force
            $mgLRDisp = Fmt-Num $mgLR
            Write-Host "  [OK] PDF   ($label ${fs}pt lr:${mgLRDisp}mm): output\pdf_$label\${baseName}_${label}.pdf"
        } else {
            Write-Host "  [Warning] PDF ($label) skipped (Edge print failed)."
        }
    } catch {
        Write-Host "  [Warning] PDF ($label) skipped ($($_.Exception.Message))."
    } finally {
        Remove-Item -LiteralPath $tmpHtml, $tmpPdf, $tmpOut, $tmpErr -Force -ErrorAction SilentlyContinue
        Remove-Item -LiteralPath $tmpProf -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# ============================================================================
# Export One Workbook (Normal + Optional Questions-Only Edition)
# ============================================================================
function Export-WorkbookVariant($workbook, [string]$baseName, [string]$coverPath, [string]$activeAnswerMode) {
    $needEpub = ($doEpub -or $doAzw3 -or $doKfx -or $doMobi)
    $epubPath = $null
    $tmpEpub  = $null

    if ($needEpub) {
        if ($doEpub) {
            $epubPath = Join-Path (Join-Path $OutRoot "epub") "$baseName.epub"
        } else {
            $tmpEpub = Join-Path $env:TEMP ("stem_tmp_" + [guid]::NewGuid().ToString("N") + ".epub")
            $epubPath = $tmpEpub
        }
        try {
            Build-HorizontalEpub $workbook $epubPath $coverPath $activeAnswerMode $false
            if ($doEpub) { Write-Host "  [OK] EPUB  : output\epub\$baseName.epub" }
        } catch {
            Write-Host "  [Warning] EPUB failed: $($_.Exception.Message)"
            $epubPath = $null
        }
    }

    if ($doKepub) {
        $kepubPath = Join-Path (Join-Path $OutRoot "kepub") "$baseName.kepub.epub"
        try {
            Build-HorizontalEpub $workbook $kepubPath $coverPath $activeAnswerMode $true
            Write-Host "  [OK] KEPUB : output\kepub\$baseName.kepub.epub"
        } catch {
            Write-Host "  [Warning] KEPUB failed: $($_.Exception.Message)"
        }
    }

    if ($epubPath -and (Test-Path -LiteralPath $epubPath)) {
        if ($doAzw3) { Convert-WithCalibre $epubPath $baseName "azw3" "AZW3 " }
        if ($doKfx)  { Convert-WithCalibre $epubPath $baseName "kfx"  "KFX  " }
        if ($doMobi) { Convert-WithCalibre $epubPath $baseName "mobi" "MOBI " }
    } elseif ($doAzw3 -or $doKfx -or $doMobi) {
        Write-Host "  [Warning] AZW3 / KFX / MOBI skipped because EPUB step failed."
    }

    if ($tmpEpub) { Remove-Item -LiteralPath $tmpEpub -Force -ErrorAction SilentlyContinue }

    if ($doHtml) {
        $htmlDir = Join-Path $OutRoot "html"
        if (-not (Test-Path -LiteralPath $htmlDir)) { New-Item -ItemType Directory -Path $htmlDir -Force | Out-Null }
        $htmlOut = Join-Path $htmlDir "$baseName.html"
        $htmlDoc = Build-WorkbookHtmlDocument $workbook $coverPath $activeAnswerMode 148 210 12 12 11 $true
        $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
        [System.IO.File]::WriteAllText($htmlOut, $htmlDoc, $utf8NoBom)
        Write-Host "  [OK] HTML  : output\html\$baseName.html"
    }

    if ($doPdf6)      { Build-WorkbookPdf $workbook $coverPath $baseName $activeAnswerMode "6inch"      90       120      2.5      5.0      9 }
    if ($doPdf7)      { Build-WorkbookPdf $workbook $coverPath $baseName $activeAnswerMode "7inch"      106      141      3.0      6.0      10 }
    if ($doPdf8)      { Build-WorkbookPdf $workbook $coverPath $baseName $activeAnswerMode "8inch"      122      162      3.5      7.0      10 }
    if ($doPdf10)     { Build-WorkbookPdf $workbook $coverPath $baseName $activeAnswerMode "10inch"     155      207      5.0      9.0      11 }
    if ($doPdfPhone)  { Build-WorkbookPdf $workbook $coverPath $baseName $activeAnswerMode "phone"      68       148      2.0      4.0      9 }
    if ($doPdfA5)     { Build-WorkbookPdf $workbook $coverPath $baseName $activeAnswerMode "A5"         148      210      7.0      10.0     10 }
    if ($doPdfB5)     { Build-WorkbookPdf $workbook $coverPath $baseName $activeAnswerMode "B5"         182      257      9.0      12.0     11 }
    if ($doPdfA4)     { Build-WorkbookPdf $workbook $coverPath $baseName $activeAnswerMode "A4"         210      297      11.0     14.0     11 }
    if ($doPdfCustom) { Build-WorkbookPdf $workbook $coverPath $baseName $activeAnswerMode $customLabel $customW $customH $customM $customM $customF }
}

function Export-Workbook($workbook, [string]$baseName, [string]$coverPath) {
    if ($coverPath) {
        Write-Host "  [Info] Cover image: $(Split-Path -Leaf $coverPath)"
    }
    Precompute-PandocMathForWorkbook $workbook
    if ($activePandocMath -and $script:PandocMathCache.Count -gt 0) {
        Write-Host "  [OK] Math  : $($script:PandocMathCache.Count) LaTeX formulas converted via Pandoc (--mathml)."
    }
    Export-WorkbookVariant $workbook $baseName $coverPath $answerMode
    if ($alsoQOnly -and $answerMode -ne "hide") {
        Write-Host "  --- Exporting Questions-Only Edition ---"
        Export-WorkbookVariant $workbook "${baseName}_questions" $coverPath "hide"
    }
}

# ============================================================================
# Main Execution (Single-File Mode vs Merge-Into-One-Book Mode)
# ============================================================================
if ($mergeMode) {
    $bookName = if ($mergedTitle -ne "") { $mergedTitle } else { Split-Path -Leaf $ScriptDir }
    $safeBase = ($bookName -replace '[\\/:*?"<>|]', '_')
    Write-Host "Merging $($inputs.Count) files into one workbook: $bookName"

    $allChapters = New-Object System.Collections.Generic.List[object]
    foreach ($fi in $inputs) {
        $fBase = [System.IO.Path]::GetFileNameWithoutExtension($fi.Name)
        $rawText = Read-TextAuto $fi.FullName
        $parsed = Parse-Workbook $rawText $fBase $fi.DirectoryName
        foreach ($ch in $parsed.Chapters) {
            if ($ch.Title -eq "") { $ch.Title = $parsed.Title }
            $allChapters.Add($ch)
        }
        Write-Host "  + Added: $($fi.Name)"
    }

    $mergedBook = [PSCustomObject]@{
        Title    = $bookName
        Chapters = $allChapters
    }
    $coverPath = Find-CoverImage $ScriptDir $safeBase
    Export-Workbook $mergedBook $safeBase $coverPath
    Write-Host ""
} else {
    foreach ($fi in $inputs) {
        $baseName = [System.IO.Path]::GetFileNameWithoutExtension($fi.Name)
        Write-Host "Converting: $($fi.Name)"

        $rawText = Read-TextAuto $fi.FullName
        $wb = Parse-Workbook $rawText $baseName $fi.DirectoryName
        $coverPath = Find-CoverImage $fi.DirectoryName $baseName
        Export-Workbook $wb $baseName $coverPath
        Write-Host ""
    }
}

Write-Host "========================================================"
Write-Host " All finished! -> $OutRoot"
Write-Host "========================================================"
