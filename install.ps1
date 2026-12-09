param(
  [string[]]$Targets = @("gemini", "codex", "claude"),
  [string]$CustomRoot = "",
  [switch]$RemoveDeprecated,
  [switch]$SkipUpstream
)

$ErrorActionPreference = "Stop"
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$localSkillsDir = Join-Path $scriptDir "skills"

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
  throw "git is required to install upstream skills. Please install Git first."
}

$rootMap = @{
  "gemini" = Join-Path $env:USERPROFILE ".gemini\config\skills"
  "codex"  = Join-Path $env:USERPROFILE ".codex\skills"
  "claude" = Join-Path $env:USERPROFILE ".claude\skills"
}

$targetList = @()
if ($CustomRoot) {
  $targetList += @{ Key = "custom"; Path = $CustomRoot; ImpVariant = ".gemini/skills/impeccable"; ImpOld = ".gemini/skills/impeccable" }
} else {
  foreach ($t in $Targets) {
    foreach ($part in ($t -split ",")) {
      $key = $part.ToLowerInvariant().Trim()
      if (-not $key) { continue }
      if (-not $rootMap.ContainsKey($key)) {
        throw "Unknown target '$part'. Use: gemini, codex, claude"
      }
      $variant = switch ($key) {
        "gemini" { ".gemini/skills/impeccable" }
        "codex"  { ".agents/skills/impeccable" }
        "claude" { ".claude/skills/impeccable" }
      }
      $targetList += @{ Key = $key; Path = $rootMap[$key]; ImpVariant = $variant; ImpOld = $variant }
    }
  }
}

function Copy-CleanSkill([string]$Src, [string]$Dst) {
  if (-not (Test-Path -LiteralPath $Src)) { throw "Expected skill directory not found: $Src" }
  if (Test-Path -LiteralPath $Dst) { Remove-Item -LiteralPath $Dst -Recurse -Force }
  Copy-Item -LiteralPath $Src -Destination $Dst -Recurse -Force
}

function Invoke-SparseClone([string]$Url, [string]$Dest, [string[]]$SparsePaths) {
  Write-Host "Fetching $Url ..."
  & git clone --quiet --depth 1 --filter=blob:none --sparse $Url $Dest
  if ($LASTEXITCODE -ne 0) { throw "git clone failed for $Url" }
  & git -C $Dest sparse-checkout set @SparsePaths
  if ($LASTEXITCODE -ne 0) { throw "git sparse-checkout failed for $Url" }
}

$tmpDir = Join-Path ([System.IO.Path]::GetTempPath()) ("dong-flow-install-" + [Guid]::NewGuid().ToString("N").Substring(0, 8))

try {
  if (-not $SkipUpstream) {
    New-Item -ItemType Directory -Force -Path $tmpDir | Out-Null

    Invoke-SparseClone "https://github.com/pbakaus/impeccable.git" (Join-Path $tmpDir "impeccable") @(
      ".gemini/skills", ".agents/skills", ".claude/skills"
    )
    Invoke-SparseClone "https://github.com/Nutlope/hallmark.git" (Join-Path $tmpDir "hallmark") @(
      "skills/hallmark"
    )
    Invoke-SparseClone "https://github.com/jakubkrehel/skills.git" (Join-Path $tmpDir "jakubkrehel") @(
      "skills/better-accessibility", "skills/better-colors", "skills/better-interface",
      "skills/better-layout", "skills/better-typography", "skills/better-ui",
      "skills/better-writing", "skills/interface-review"
    )
    Invoke-SparseClone "https://github.com/emilkowalski/skills.git" (Join-Path $tmpDir "emilkowalski") @(
      "skills/emil-design-eng"
    )
    Invoke-SparseClone "https://github.com/mattpocock/skills.git" (Join-Path $tmpDir "mattpocock") @(
      "skills/productivity/grill-me", "skills/productivity/grilling",
      "skills/engineering/grill-with-docs", "skills/engineering/domain-modeling",
      "skills/engineering/to-spec", "skills/engineering/to-tickets",
      "skills/engineering/implement", "skills/engineering/tdd",
      "skills/engineering/code-review", "skills/engineering/retro"
    )
  }

  foreach ($t in $targetList) {
    $destRoot = $t.Path
    New-Item -ItemType Directory -Force -Path $destRoot | Out-Null
    $installed = 0

    # 1. Local skills (dong-flow, design-workflow)
    foreach ($localDir in (Get-ChildItem -LiteralPath $localSkillsDir -Directory)) {
      Copy-CleanSkill $localDir.FullName (Join-Path $destRoot $localDir.Name)
      $installed++
    }

    # 2. Upstream skills (auto-fetched from official GitHub repos)
    if (-not $SkipUpstream) {
      # Impeccable (variant per agent + rewrite script path + preserve LICENSE/NOTICE)
      $impSrc = Join-Path (Join-Path $tmpDir "impeccable") $t.ImpVariant
      $impDst = Join-Path $destRoot "impeccable"
      Copy-CleanSkill $impSrc $impDst
      foreach ($meta in @("LICENSE", "NOTICE.md")) {
        $mf = Join-Path (Join-Path $tmpDir "impeccable") $meta
        if (Test-Path -LiteralPath $mf) { Copy-Item -LiteralPath $mf -Destination (Join-Path $impDst $meta) -Force }
      }
      $impSkillMd = Join-Path $impDst "SKILL.md"
      if (Test-Path -LiteralPath $impSkillMd) {
        $norm = $impDst.Replace("\", "/")
        $txt = [System.IO.File]::ReadAllText($impSkillMd, [System.Text.Encoding]::UTF8)
        $txt = $txt.Replace($t.ImpOld, $norm)
        [System.IO.File]::WriteAllText($impSkillMd, $txt, (New-Object System.Text.UTF8Encoding $false))
      }
      $installed++

      # Hallmark
      Copy-CleanSkill (Join-Path $tmpDir "hallmark\skills\hallmark") (Join-Path $destRoot "hallmark")
      $installed++

      # Jakub Krehel craft pack
      foreach ($sk in @("better-accessibility","better-colors","better-interface","better-layout","better-typography","better-ui","better-writing","interface-review")) {
        Copy-CleanSkill (Join-Path $tmpDir "jakubkrehel\skills\$sk") (Join-Path $destRoot $sk)
        $installed++
      }

      # Emil Kowalski motion pack
      Copy-CleanSkill (Join-Path $tmpDir "emilkowalski\skills\emil-design-eng") (Join-Path $destRoot "emil-design-eng")
      $installed++

      # Matt Pocock stage skills
      $pocockMap = @(
        @{ Name="grill-me";        Rel="skills\productivity\grill-me" },
        @{ Name="grilling";        Rel="skills\productivity\grilling" },
        @{ Name="grill-with-docs"; Rel="skills\engineering\grill-with-docs" },
        @{ Name="domain-modeling"; Rel="skills\engineering\domain-modeling" },
        @{ Name="to-spec";         Rel="skills\engineering\to-spec" },
        @{ Name="to-tickets";      Rel="skills\engineering\to-tickets" },
        @{ Name="implement";       Rel="skills\engineering\implement" },
        @{ Name="tdd";             Rel="skills\engineering\tdd" },
        @{ Name="code-review";     Rel="skills\engineering\code-review" },
        @{ Name="retro";           Rel="skills\engineering\retro" }
      )
      foreach ($pm in $pocockMap) {
        Copy-CleanSkill (Join-Path $tmpDir ("mattpocock\" + $pm.Rel)) (Join-Path $destRoot $pm.Name)
        $installed++
      }
    }

    if ($RemoveDeprecated) {
      $stamp = Get-Date -Format "yyyyMMdd_HHmmss"
      $bkBase = Join-Path $env:USERPROFILE "Documents\work\backups\deprecated_skills_$stamp\$($t.Key)"
      foreach ($old in @("pocock-flow", "ui-ux-pro-max")) {
        $oldPath = Join-Path $destRoot $old
        if (Test-Path -LiteralPath $oldPath) {
          New-Item -ItemType Directory -Force -Path $bkBase | Out-Null
          Copy-Item -LiteralPath $oldPath -Destination (Join-Path $bkBase $old) -Recurse -Force
          Remove-Item -LiteralPath $oldPath -Recurse -Force
          Write-Host "[$($t.Key)] Backed up & removed deprecated skill: $old"
        }
      }
    }

    Write-Host "[$($t.Key)] Installed $installed skills -> $destRoot"
  }

  Write-Host "`nAll done! Start a new chat and say '동플로우로 해줘' (dong-flow)."
} finally {
  if (Test-Path -LiteralPath $tmpDir) {
    Remove-Item -LiteralPath $tmpDir -Recurse -Force -ErrorAction SilentlyContinue
  }
}
