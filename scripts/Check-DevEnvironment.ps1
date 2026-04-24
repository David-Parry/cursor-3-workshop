<#
.SYNOPSIS
  Read-only checklist: Cursor 3+, cursor CLI, Git, embedded first-app-langgraph Python/Docker prereqs (no repo clone).

.DESCRIPTION
  Dependency versions are embedded in this script.
  Validates with a temp pyproject + "poetry check" and "poetry lock" (needs network). No pip CLI.

.PARAMETER WarnOnly
  Always exit 0 (still prints MISSING list).

.PARAMETER ProjectPath
  Ignored (legacy). Catalog is embedded; no clone required.

.EXAMPLE
  .\Check-DevEnvironment.ps1
  .\Check-DevEnvironment.ps1 -WarnOnly
#>

[CmdletBinding()]
param(
    [switch]$WarnOnly,
    [string]$ProjectPath = ""
)

# Embedded catalog (sync with upstream pyproject.toml / docker-compose when updating)
$script:RequiresPythonDesc = ">=3.12,<4.0.0"
$script:PoetryMinMajor = 2
$script:PoetryCoreSpec = "poetry-core>=2.0.0,<3.0.0"
$script:PipProd = @(
    "langgraph>=1.1.6,<2.0.0",
    "langchain>=1.2.15,<2.0.0",
    "langchain-ollama>=1.1.0,<2.0.0",
    "langgraph-checkpoint-postgres>=3.0.5,<4.0.0",
    "langgraph-checkpoint-sqlite>=3.0.3,<4.0.0",
    "opentelemetry-api>=1.41.0,<2.0.0",
    "opentelemetry-sdk>=1.41.0,<2.0.0",
    "opentelemetry-exporter-otlp-proto-http>=1.41.0,<2.0.0",
    "opentelemetry-instrumentation-fastapi>=0.62b0,<0.63",
    "psycopg[binary]>=3.3.3,<4.0.0",
    "fastapi>=0.136.0,<0.137.0",
    "uvicorn[standard]>=0.44.0,<0.45.0",
    "pydantic>=2.13.1,<3.0.0"
)
$script:PipDev = @(
    "pytest>=9.0.3,<10.0.0",
    "pytest-cov>=7.1.0,<8.0.0"
)
$script:ComposeImages = @(
    "postgres:16-alpine",
    "grafana/tempo:2.7.2",
    "otel/opentelemetry-collector-contrib:0.102.1",
    "grafana/grafana:12.0.0"
)

$ErrorActionPreference = "Continue"
$missing = New-Object System.Collections.Generic.List[string]

function Add-Missing([string]$msg) {
    if ($missing -notcontains $msg) { [void]$missing.Add($msg) }
}

function Get-FirstSemVer([string]$text) {
    if ([string]::IsNullOrWhiteSpace($text)) { return $null }
    $m = [regex]::Match($text, '(\d+)\.(\d+)\.(\d+)(?:\.(\d+))?')
    if (-not $m.Success) { return $null }
    $maj = [int]$m.Groups[1].Value
    $min = [int]$m.Groups[2].Value
    $pat = [int]$m.Groups[3].Value
    $q = if ($m.Groups[4].Success) { [int]$m.Groups[4].Value } else { 0 }
    return [PSCustomObject]@{ Major = $maj; Minor = $min; Patch = $pat; Quad = $q; Raw = $m.Value }
}

function Test-SemVerMeetsPythonConstraint {
    param($sv)
    if ($null -eq $sv) { return $false }
    # Project requires >=3.12, <4
    if ($sv.Major -lt 3) { return $false }
    if ($sv.Major -eq 3 -and $sv.Minor -lt 12) { return $false }
    if ($sv.Major -ge 4) { return $false }
    return $true
}

function Compare-SemVer {
    param($a, $b)
    if ($null -eq $a -or $null -eq $b) { return $null }
    foreach ($pair in @(
 @($a.Major, $b.Major),
            @($a.Minor, $b.Minor),
            @($a.Patch, $b.Patch),
            @($a.Quad, $b.Quad)
        )) {
        if ($pair[0] -lt $pair[1]) { return -1 }
        if ($pair[0] -gt $pair[1]) { return 1 }
    }
    return 0
}

function Test-PoetryMajorOk {
    param([string]$out)
    if ([string]::IsNullOrWhiteSpace($out)) { return $false }
    $m = [regex]::Match($out, '(?i)Poetry\s*\(version\s+(\d+)')
    if ($m.Success) {
        $maj = [int]$m.Groups[1].Value
        if ($maj -ge $script:PoetryMinMajor) { return $true }
    }
    $m2 = [regex]::Match($out, '^(\d+)\.')
    if ($m2.Success) {
        $maj2 = [int]$m2.Groups[1].Value
        if ($maj2 -ge $script:PoetryMinMajor) { return $true }
    }
    return $false
}

function Write-PrecheckPyproject {
    param([string]$Dir)
    function Esc([string]$s) { return $s.Replace('\', '\\').Replace('"', '\"') }
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine('[project]')
    [void]$sb.AppendLine('name = "first-app-langgraph-precheck"')
    [void]$sb.AppendLine('version = "0.0.0"')
    [void]$sb.AppendLine(('requires-python = "{0}"' -f $script:RequiresPythonDesc))
    [void]$sb.AppendLine('dependencies = [')
    $i = 0
    foreach ($p in $script:PipProd) {
        if ($i -gt 0) { [void]$sb.AppendLine(',') }
        [void]$sb.Append(('    "{0}"' -f (Esc $p)))
        $i++
    }
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine(']')
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine('[dependency-groups]')
    [void]$sb.AppendLine('dev = [')
    $i = 0
    foreach ($p in $script:PipDev) {
        if ($i -gt 0) { [void]$sb.AppendLine(',') }
        [void]$sb.Append(('    "{0}"' -f (Esc $p)))
        $i++
    }
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine(']')
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine('[build-system]')
    [void]$sb.AppendLine('requires = ["poetry-core>=2.0.0,<3.0.0"]')
    [void]$sb.AppendLine('build-backend = "poetry.core.masonry.api"')
    $path = Join-Path $Dir 'pyproject.toml'
    [System.IO.File]::WriteAllText($path, $sb.ToString())
}

Write-Host ""
Write-Host "=== Dev environment checklist (read-only) ===" -ForegroundColor Cyan
Write-Host ""
if (-not [string]::IsNullOrWhiteSpace($ProjectPath)) {
    Write-Host "`[INFO`] -ProjectPath is ignored; dependency catalog is embedded in this script." -ForegroundColor DarkGray
}

# --- Cursor desktop (Windows) ---
$cursorExe = $null
foreach ($candidate in @(
    (Join-Path $env:LOCALAPPDATA "Programs\cursor\Cursor.exe"),
    (Join-Path $env:ProgramFiles "cursor\Cursor.exe")
)) {
    if (Test-Path -LiteralPath $candidate) { $cursorExe = $candidate; break }
}
$cursorInstalled = $null -ne $cursorExe
$cursorAppVer = $null
$cursorAppVerRaw = $null

if ($cursorInstalled) {
    try {
        $vi = (Get-Item -LiteralPath $cursorExe).VersionInfo
        $cursorAppVerRaw = $vi.FileVersion
        if ([string]::IsNullOrWhiteSpace($cursorAppVerRaw)) { $cursorAppVerRaw = $vi.ProductVersion }
        $cursorAppVer = Get-FirstSemVer $cursorAppVerRaw
    } catch { }
}

if (-not $cursorAppVer -and $cursorInstalled) {
    try {
        $wingetList = & winget list -e --id Anysphere.Cursor --accept-source-agreements 2>$null
        $line = $wingetList | Where-Object { $_ -match "Anysphere\.Cursor" } | Select-Object -First 1
        if ($line) {
            $cursorAppVer = Get-FirstSemVer $line
            if ($cursorAppVer) { $cursorAppVerRaw = $cursorAppVer.Raw }
        }
    } catch { }
}

$latestCursor = $null
$latestCursorRaw = $null
try {
    $show = & winget show -e --id Anysphere.Cursor --accept-source-agreements 2>$null
    if ($show) {
        $verLine = $show | Select-String -Pattern '^\s*Version:\s*(.+)\s*$' | Select-Object -First 1
        if ($verLine -and $verLine.Matches.Count -gt 0) {
            $latestCursorRaw = $verLine.Matches[0].Groups[1].Value.Trim()
            $latestCursor = Get-FirstSemVer $latestCursorRaw
        }
    }
} catch { }

if (-not $cursorInstalled) {
    Write-Host "`[WARN`] Cursor desktop: not found under %LOCALAPPDATA%\Programs\cursor\ or %ProgramFiles%\cursor\" -ForegroundColor Yellow
    Add-Missing "Install Cursor for Windows (expected under %LOCALAPPDATA%\Programs\cursor\ or %ProgramFiles%\cursor\)"
} else {
    Write-Host "`[OK`]   Cursor desktop: $cursorExe" -ForegroundColor Green
    if ($cursorAppVer) {
        Write-Host "       Version (detected): $($cursorAppVer.Major).$($cursorAppVer.Minor).$($cursorAppVer.Patch)" -ForegroundColor Gray
        if ($cursorAppVer.Major -lt 3) {
            Write-Host "`[WARN`] Cursor major version is $($cursorAppVer.Major); need 3+" -ForegroundColor Yellow
            Add-Missing "Upgrade Cursor to version 3.x or newer (winget / cursor.com)"
        }
    } else {
        Write-Host "`[WARN`] Could not parse Cursor version from file metadata" -ForegroundColor Yellow
        Add-Missing "Verify Cursor version manually (Help > About); ensure Cursor 3+"
    }
    if ($latestCursor -and $cursorAppVer) {
        $cmp = Compare-SemVer $cursorAppVer $latestCursor
        if ($cmp -lt 0) {
            Write-Host "`[WARN`] Installed Cursor may be older than winget catalog ($($latestCursor.Major).$($latestCursor.Minor).$($latestCursor.Patch))" -ForegroundColor Yellow
            Add-Missing "Update Cursor to latest (winget shows $latestCursorRaw); installed appears $($cursorAppVerRaw)"
        } else {
            Write-Host "`[OK`]   Cursor vs winget latest: OK ($latestCursorRaw)" -ForegroundColor Green
        }
    } elseif (-not $latestCursor) {
        Write-Host "`[INFO`] Could not read latest Cursor version from winget (offline or winget unavailable)" -ForegroundColor DarkGray
    }
}

# --- Cursor agent CLI (cursor-agent or: cursor agent …) ---
$agentExe = Get-Command cursor-agent -ErrorAction SilentlyContinue
$cursorExeCmd = Get-Command cursor -ErrorAction SilentlyContinue
$cliLabel = ""
$cliOut = ""
$cliExit = 1
if ($agentExe) {
    $cliLabel = "cursor-agent ($($agentExe.Source))"
    try {
        $cliOut = & cursor-agent --version 2>&1 | Out-String
        $cliExit = $LASTEXITCODE
        if ($cliExit -ne 0) {
            $cliOut = & cursor-agent -v 2>&1 | Out-String
            $cliExit = $LASTEXITCODE
        }
    } catch { $cliOut = $_.Exception.Message }
} elseif ($cursorExeCmd) {
    $cliLabel = "cursor agent ($($cursorExeCmd.Source))"
    try {
        $cliOut = & cursor agent --version 2>&1 | Out-String
        $cliExit = $LASTEXITCODE
        if ($cliExit -ne 0) {
            $cliOut = & cursor agent version 2>&1 | Out-String
            $cliExit = $LASTEXITCODE
        }
        if ($cliExit -ne 0) {
            $cliOut = & cursor agent --help 2>&1 | Out-String
            $cliExit = $LASTEXITCODE
        }
    } catch { $cliOut = $_.Exception.Message }
}
if (-not $cliLabel) {
    Write-Host "`[WARN`] Cursor agent CLI: neither 'cursor-agent' nor 'cursor' on PATH" -ForegroundColor Yellow
    Add-Missing "Install Cursor agent CLI: add 'cursor-agent' or 'cursor' to PATH (Cursor agent installer / docs)"
} else {
    Write-Host "       $cliLabel" -ForegroundColor Gray
    if ($cliOut) {
        $one = ($cliOut.Trim() -replace '\s+', ' ')
        if ($one.Length -gt 500) { $one = $one.Substring(0, 500) + '…' }
        Write-Host "       $one" -ForegroundColor Gray
    }
    $cliBad = ($cliExit -ne 0) -or ($cliOut -match '(?i)error\s*:')
    if ($cliBad) {
        Write-Host "`[WARN`] Cursor agent CLI: probe failed (cursor-agent --version / cursor agent --version / --help)" -ForegroundColor Yellow
        Add-Missing "Fix Cursor agent CLI: verify 'cursor-agent' or 'cursor agent'; reinstall from Cursor"
    } else {
        Write-Host "`[OK`]   Cursor agent CLI responds" -ForegroundColor Green
        $cliVer = Get-FirstSemVer $cliOut
        if ($cliVer) {
            if ($cliVer.Major -lt 3) {
                Add-Missing "Cursor agent reports major $($cliVer.Major); upgrade to Cursor 3 era"
            }
            if ($latestCursor -and $cliVer) {
                $cmpc = Compare-SemVer $cliVer $latestCursor
                if ($cmpc -lt 0) {
                    Add-Missing "Cursor agent ($($cliVer.Raw)) older than winget app ($latestCursorRaw); update Cursor / agent"
                }
            }
        }
    }
}

# --- Git ---
$gitCmd = Get-Command git -ErrorAction SilentlyContinue
if (-not $gitCmd) {
    Write-Host "`[WARN`] git: not on PATH" -ForegroundColor Yellow
    Add-Missing "Install Git for Windows and ensure git is on PATH"
} else {
    try {
        $gv = & git --version 2>&1
        Write-Host "`[OK`]   $gv" -ForegroundColor Green
    } catch {
        Write-Host "`[WARN`] git found but --version failed" -ForegroundColor Yellow
        Add-Missing "Fix Git installation (git --version fails)"
    }
}

# --- Embedded first-app-langgraph catalog (pre-clone) ---
Write-Host ""
Write-Host "--- Embedded catalog: first-app-langgraph (pre-clone check) ---" -ForegroundColor Cyan
Write-Host "requires-python: $script:RequiresPythonDesc"
Write-Host "build-system: $script:PoetryCoreSpec (Poetry PEP 517 backend)"
Write-Host "Poetry CLI: major version >= $($script:PoetryMinMajor)"
Write-Host ""
Write-Host "Production dependencies ($($script:PipProd.Count)):"
foreach ($p in $script:PipProd) { Write-Host "  - $p" }
Write-Host ""
Write-Host "Dev dependencies ($($script:PipDev.Count)):"
foreach ($p in $script:PipDev) { Write-Host "  - $p" }
Write-Host ""
Write-Host "Docker Compose images (full local stack):"
foreach ($im in $script:ComposeImages) { Write-Host "  - $im" }
Write-Host ""

$pyExe = $null
foreach ($name in @("python3", "python")) {
    $c = Get-Command $name -ErrorAction SilentlyContinue
    if ($c) {
        # Validate the candidate actually works (Windows Store stubs for python3
        # exist on PATH but emit an error instead of a version string)
        $testVer = ""
        try { $testVer = & $c.Source --version 2>&1 | Out-String } catch { }
        if ($testVer -match 'Python\s+\d+\.\d+') {
            $pyExe = $c.Source
            break
        }
    }
}
if (-not $pyExe) {
    Write-Host "`[WARN`] python3/python not on PATH (or only Windows Store stub found)" -ForegroundColor Yellow
    Add-Missing "Install Python 3.12+ (requires-python $script:RequiresPythonDesc)"
} else {
    $pyVerStr = ""
    try { $pyVerStr = & $pyExe --version 2>&1 | Out-String } catch { }
    $pySv = Get-FirstSemVer $pyVerStr
    Write-Host "`[OK`]   Python: $($pyVerStr.Trim()) ($pyExe)" -ForegroundColor Green
    if (-not (Test-SemVerMeetsPythonConstraint $pySv)) {
        Add-Missing "Python must satisfy $script:RequiresPythonDesc (got: $($pyVerStr.Trim()))"
    }
}

$PoetryUsable = $false
$poetryCmd = Get-Command poetry -ErrorAction SilentlyContinue
if (-not $poetryCmd) {
    Write-Host "`[WARN`] poetry: not on PATH" -ForegroundColor Yellow
    Add-Missing ('Install Poetry {0}.x (https://python-poetry.org/) - project uses poetry-core 2.x' -f $script:PoetryMinMajor)
} else {
    $pv = ""
    try { $pv = (& poetry --version 2>&1 | Out-String).Trim() } catch { }
    Write-Host "`[OK`]   $pv" -ForegroundColor Green
    if (-not (Test-PoetryMajorOk $pv)) {
        Write-Host "`[WARN`] Poetry major version should be >= $($script:PoetryMinMajor)" -ForegroundColor Yellow
        Add-Missing ('Upgrade Poetry to 2.x (matches {0} in pyproject)' -f $script:PoetryCoreSpec)
    } else {
        $PoetryUsable = $true
    }
}

if ($PoetryUsable -and $pyExe) {
    $tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("first-app-precheck-" + [Guid]::NewGuid().ToString("n"))
    try {
        New-Item -ItemType Directory -Path $tmp -Force | Out-Null
        Write-PrecheckPyproject $tmp
        Write-Host '[INFO] Poetry: poetry check + poetry lock in temp dir (embedded catalog; needs PyPI network)' -ForegroundColor DarkGray
        Push-Location $tmp
        try {
            $chkOut = ""
            try { $chkOut = & poetry check 2>&1 | Out-String } catch { $chkOut = $_.Exception.Message }
            if ($LASTEXITCODE -ne 0) {
                Write-Host "`[WARN`] poetry check failed on generated pyproject" -ForegroundColor Yellow
                ($chkOut -split "`n" | Select-Object -First 25) | ForEach-Object { Write-Host $_ -ForegroundColor Gray }
                Add-Missing "poetry check failed for generated pyproject (see output above)"
            } else {
                Write-Host "`[OK`]   poetry check (generated pyproject)" -ForegroundColor Green
                $lockOut = ""
                try { $lockOut = & poetry lock --no-interaction 2>&1 | Out-String } catch { $lockOut = $_.Exception.Message }
                if ($LASTEXITCODE -ne 0) {
                    Write-Host "`[WARN`] poetry lock failed" -ForegroundColor Yellow
                    ($lockOut -split "`n" | Select-Object -First 40) | ForEach-Object { Write-Host $_ -ForegroundColor Gray }
                    Add-Missing "Poetry cannot resolve embedded first-app-langgraph set (network/constraints); see output above"
                } else {
                    Write-Host "`[OK`]   poetry lock: embedded prod + dev dependencies are resolvable" -ForegroundColor Green
                }
            }
        } finally {
            Pop-Location
        }
    } catch {
        Add-Missing "Could not run Poetry precheck temp project: $($_.Exception.Message)"
    } finally {
        Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}

$dockerCmd = Get-Command docker -ErrorAction SilentlyContinue
if (-not $dockerCmd) {
    Write-Host "`[WARN`] docker: not on PATH" -ForegroundColor Yellow
    Add-Missing "Install Docker Desktop (or Engine) for embedded compose stack (Postgres/Tempo/Grafana)"
    Add-Missing "Install Docker Compose v2 (docker compose) or v1 (docker-compose) for embedded stack images"
} else {
    try {
        $null = & docker version 2>&1
        if ($LASTEXITCODE -eq 0) {
            Write-Host "`[OK`]   docker client responds" -ForegroundColor Green
        } else {
            Add-Missing "docker installed but daemon not reachable - start Docker"
        }
    } catch {
        Add-Missing "docker installed but 'docker version' failed - start Docker daemon"
    }
    $dcOut = & docker compose version 2>&1 | Out-String
    $dcOk = ($LASTEXITCODE -eq 0)
    if (-not $dcOk) {
        $dcOut = & docker-compose version 2>&1 | Out-String
        $dcOk = ($LASTEXITCODE -eq 0)
    }
    if (-not $dcOk) {
        Write-Host "`[WARN`] docker compose: not available" -ForegroundColor Yellow
        Add-Missing "Install Docker Compose v2 (docker compose) or v1 (docker-compose) for embedded stack images"
    } else {
        Write-Host "`[OK`]   $($dcOut.Trim())" -ForegroundColor Green
    }
}

# --- Qodo rules (cursor skills) ---
Write-Host ""
$npxCmd = Get-Command npx -ErrorAction SilentlyContinue
if (-not $npxCmd) {
    Write-Host "`[WARN`] npx: not on PATH (needed for Qodo rules)" -ForegroundColor Yellow
    Add-Missing "Install Node.js/npm so 'npx' is available, then run: npx skills add qodo-ai/qodo-skills/skills/"
} else {
    Write-Host "`[OK`]   npx available" -ForegroundColor Green
    $skillsCliOk = $false
    $skillsOut = ""
    try {
        $skillsOut = (& npx -y skills --version 2>&1 | Out-String).Trim()
    } catch {
        $skillsOut = $_.Exception.Message
    }
    $skillsRc = $LASTEXITCODE
    $skillsProbeBad = ($skillsRc -ne 0) -or ($skillsOut -match '(?i)error|not found|could not')
    if (-not $skillsProbeBad) {
        $skillsCliOk = $true
        Write-Host "`[OK`]   npx skills CLI responds" -ForegroundColor Green
    } else {
        Write-Host "`[WARN`] npx skills CLI: probe failed" -ForegroundColor Yellow
        if ($skillsOut) {
            $one = ($skillsOut -replace '\s+', ' ')
            if ($one.Length -gt 300) { $one = $one.Substring(0, 300) + '…' }
            Write-Host "       $one" -ForegroundColor Gray
        }
        Add-Missing "Install Skills CLI so 'npx skills' works (example: npx -y skills --version)"
    }

    $qodoInstalled = $false
    # Check global install first, then warn if only project-level
    $globalLock = Join-Path $env:USERPROFILE ".agents\.skill-lock.json"
    if ($skillsCliOk -and (Test-Path $globalLock) -and (Select-String -Path $globalLock -Pattern 'qodo-' -Quiet -ErrorAction SilentlyContinue)) {
        $qodoInstalled = $true
        Write-Host "`[OK`]   Qodo skills: installed (global)" -ForegroundColor Green
    } else {
        $scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
        $projectRoot = Split-Path -Parent $scriptDir
        $projectLock = Join-Path $projectRoot "skills-lock.json"
        if ($skillsCliOk -and (Test-Path $projectLock) -and (Select-String -Path $projectLock -Pattern 'qodo-' -Quiet -ErrorAction SilentlyContinue)) {
            Write-Host "`[WARN`] Qodo skills: installed at project-level only - must be installed globally" -ForegroundColor Yellow
            Add-Missing "Install Qodo skills globally: npx skills add -g qodo-ai/qodo-skills/skills/"
        } elseif ($skillsCliOk) {
            Write-Host "`[WARN`] Qodo skills: not installed" -ForegroundColor Yellow
            Add-Missing "Install Qodo skills globally: npx skills add -g qodo-ai/qodo-skills/skills/"
        }
    }
}

Write-Host ""
Write-Host "--- MISSING OR NOT LATEST ---" -ForegroundColor $(if ($missing.Count -eq 0) { "Green" } else { "Yellow" })
if ($missing.Count -eq 0) {
    Write-Host "(none)" -ForegroundColor Green
} else {
    foreach ($m in $missing) { Write-Host " * $m" -ForegroundColor Yellow }
}

Write-Host ""
$failed = $missing.Count -gt 0
if ($WarnOnly) {
    exit 0
}
exit $(if ($failed) { 1 } else { 0 })
