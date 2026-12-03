param(
    [switch]$WithGlobalRules
)

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RootDir = Split-Path -Parent $ScriptDir
$SkillName = "low-cost-doc-writer"
$SkillSrc = Join-Path $RootDir "skills\$SkillName"

Write-Host "Installing '$SkillName' globally (copy mode)..."

$SkillTargets = @(
    (Join-Path $HOME ".agents\skills\$SkillName"),
    (Join-Path $HOME ".gemini\config\skills\$SkillName"),
    (Join-Path $HOME ".gemini\skills\$SkillName"),
    (Join-Path $HOME ".claude\skills\$SkillName"),
    (Join-Path $HOME ".codex\skills\$SkillName")
)

foreach ($Target in $SkillTargets) {
    $Parent = Split-Path -Parent $Target
    New-Item -ItemType Directory -Force -Path $Parent | Out-Null
    if (Test-Path $Target) { Remove-Item -Recurse -Force $Target }
    Copy-Item -Recurse -Force $SkillSrc $Target
    Write-Host "  [copied]  $Target"
}

Write-Host "Installing companion low-cost subagent profiles..."
$AgentMappings = @(
    @{ Src = (Join-Path $RootDir "agents\claude\doc-writer.md"); Dest = (Join-Path $HOME ".claude\agents\doc-writer.md") },
    @{ Src = (Join-Path $RootDir "agents\gemini\doc_writer.md"); Dest = (Join-Path $HOME ".gemini\agents\doc_writer.md") },
    @{ Src = (Join-Path $RootDir "agents\codex\doc-writer.toml"); Dest = (Join-Path $HOME ".codex\agents\doc-writer.toml") }
)

foreach ($Map in $AgentMappings) {
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Map.Dest) | Out-Null
    Copy-Item -Force $Map.Src $Map.Dest
    Write-Host "  [copied]  $($Map.Dest)"
}

if ($WithGlobalRules) {
    Write-Host "Installing global always-on routing rules..."
    $BeginMarker = "<!-- BEGIN COMPANY-LOW-COST-DOC-RULE -->"
    $EndMarker = "<!-- END COMPANY-LOW-COST-DOC-RULE -->"
    $RuleText = Get-Content -Raw (Join-Path $RootDir "rules\doc-routing-rule.md")

    $RuleTargets = @(
        (Join-Path $HOME ".gemini\config\GEMINI.md"),
        (Join-Path $HOME ".gemini\GEMINI.md"),
        (Join-Path $HOME ".claude\CLAUDE.md"),
        (Join-Path $HOME ".codex\AGENTS.md")
    )

    foreach ($RuleFile in $RuleTargets) {
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $RuleFile) | Out-Null
        if (-not (Test-Path $RuleFile)) { New-Item -ItemType File -Force -Path $RuleFile | Out-Null }
        $Existing = Get-Content -Raw $RuleFile -ErrorAction SilentlyContinue
        if ($Existing -and $Existing.Contains($BeginMarker)) {
            Write-Host "  [exists]  Rule already present in $RuleFile (skipped)"
        } else {
            Add-Content -Path $RuleFile -Value "`n$BeginMarker`n$RuleText$EndMarker"
            Write-Host "  [updated] Appended doc-routing rule to $RuleFile"
        }
    }
}

Write-Host "`nDone! '$SkillName' is now available globally in Antigravity, Gemini CLI, Claude Code, and Codex."
