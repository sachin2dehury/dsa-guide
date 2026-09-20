# Verify every Kotlin snippet in the guide compiles.
#
# Extracts each ```kotlin fenced block from every chapter into its own package
# and compiles the lot with kotlinc, so a failure in one block cannot mask another.
#
#   pwsh tools/Verify-KotlinSnippets.ps1
#   pwsh tools/Verify-KotlinSnippets.ps1 -Kotlinc 'C:\kotlinc\bin\kotlinc.bat'
#
# Exit code 0 means no block regressed past the known-failure budget.
#
# A small number of blocks intentionally reuse a declaration from an earlier
# fence in the same chapter - a shared `TreeNode`/`ListNode`, or a helper such
# as `dijkstra` or `UnionFind`. Those blocks carry a comment on their first line
# naming what they depend on, and are expected to fail standalone compilation.
# -MaxFailures is that budget; lower it whenever a dependency is removed.

param(
  [string]$GuideRoot = (Join-Path $PSScriptRoot '..'),
  [string]$Kotlinc = "$env:TEMP\kotlinc\kotlinc\bin\kotlinc.bat",
  [int]$MaxFailures = 75,
  [string]$WorkDir = (Join-Path ([IO.Path]::GetTempPath()) 'dsa-guide-kotlin-check')
)

if (-not (Test-Path $Kotlinc)) {
  Write-Error "kotlinc not found at '$Kotlinc'. Download the compiler from https://github.com/JetBrains/kotlin/releases and pass -Kotlinc."
  exit 2
}

if (Test-Path $WorkDir) { Remove-Item $WorkDir -Recurse -Force }
New-Item -ItemType Directory -Force -Path $WorkDir | Out-Null

$fence = [regex]'(?s)```kotlin[ \t]*\r?\n(.*?)```'
$blocks = New-Object System.Collections.Generic.List[object]
$counter = 0

foreach ($file in (Get-ChildItem $GuideRoot -Filter *.md | Sort-Object Name)) {
  $text = [IO.File]::ReadAllText($file.FullName)
  foreach ($match in $fence.Matches($text)) {
    $counter++
    $package = 's{0:D5}' -f $counter
    $line = ($text.Substring(0, $match.Index) -split "`n").Count
    $content = "package $package`r`n`r`n" + $match.Groups[1].Value + "`r`n"
    [IO.File]::WriteAllText((Join-Path $WorkDir "$package.kt"), $content)
    $blocks.Add([PSCustomObject]@{ Id = $package; File = $file.Name; Line = $line })
  }
}

Write-Host "Extracted $($blocks.Count) Kotlin blocks."

$logPath = Join-Path $WorkDir 'compile.log'
& $Kotlinc -nowarn -d (Join-Path $WorkDir 'out') $WorkDir 2>&1 | Set-Content $logPath

$byId = @{}
foreach ($block in $blocks) { $byId[$block.Id] = $block }

$failed = @{}
foreach ($line in (Get-Content $logPath -ErrorAction SilentlyContinue)) {
  if ($line -match '\\(s\d{5})\.kt:\d+:\d+: error: (.+)$') {
    $id = $matches[1]
    if (-not $failed.ContainsKey($id)) { $failed[$id] = $matches[2] }
  }
}

$clean = $blocks.Count - $failed.Count
Write-Host "Clean: $clean    Failing: $($failed.Count)    Budget: $MaxFailures"

if ($failed.Count -gt 0) {
  Write-Host ''
  Write-Host 'Failing blocks:'
  foreach ($id in ($failed.Keys | Sort-Object)) {
    $block = $byId[$id]
    Write-Host ("  {0,-42} line {1,-6} {2}" -f $block.File, $block.Line, $failed[$id])
  }
}

if ($failed.Count -gt $MaxFailures) {
  Write-Error "Regression: $($failed.Count) failing blocks exceeds the budget of $MaxFailures."
  exit 1
}

Write-Host ''
Write-Host 'OK - no regression against the known-failure budget.'
exit 0
