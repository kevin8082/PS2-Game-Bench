Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# --- Caminhos fixos ---
$RootDir    = Split-Path -Parent $MyInvocation.MyCommand.Path
$ToolsDir   = Join-Path $RootDir "tools"
$DataDir    = Join-Path $RootDir "data"
$LangDir    = Join-Path $DataDir "lang"
$LogDir     = Join-Path $RootDir "log"
$DefaultGamesDir = Join-Path $RootDir "Games"
$ConfigPath = Join-Path $RootDir "config.json"
$DbPath     = Join-Path $DataDir "TitlesDB_PS2_English.txt"

$HdlDumpExe  = Join-Path $ToolsDir "hdl_dump.exe"
$BchunkExe   = Join-Path $ToolsDir "bchunk.exe"
$BinmergeExe = Join-Path $ToolsDir "binmerge.exe"

foreach ($dir in @($ToolsDir, $DataDir, $LangDir, $LogDir, $DefaultGamesDir)) {
    if (-not (Test-Path -LiteralPath $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
}

$RunStamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
$LogFile  = Join-Path $LogDir "PS2-Game-Bench_$RunStamp.log"

function Write-Log {
    param(
        [ValidateSet("INFO", "WARN", "ERROR")]
        [string]$Level,
        [string]$Message
    )
    $ts   = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $line = "[$ts] [$Level] $Message"
    Add-Content -LiteralPath $LogFile -Value $line -Encoding UTF8
}

# --- Idiomas (fallback embutido caso o JSON nao exista ainda) ---
$FallbackStrings = @{
    EN = @{
        banner = "=== PS2-Game-Bench ==="
        setup_title = "First-Time Setup / Configuration"
        ask_lang = "Select language [1] EN (English) or [2] pt_BR (Portugues)"
        ask_ip = "Enter PS2 IP address (leave blank for none)"
        ask_change_games_dir = "Change games folder? Current [{0}] (y/N)"
        ask_games_dir = "Enter new games folder path (or Enter to keep [{0}])"
        ask_rename_iso = "Rename ISOs in folder to 'Title [ID].iso'? (y/N)"
        config_saved = "Configuration saved to config.json."
        cfg_menu_title = "Settings"
        cfg_opt_lang = "[1] Language [{0}]"
        cfg_opt_ip = "[2] PS2 IP [{0}]"
        cfg_opt_games_dir = "[3] Games Folder [{0}]"
        cfg_opt_rename_iso = "[4] Rename ISOs [{0}]"
        cfg_opt_back = "[5] Back to Main Menu"
        cfg_ask_option = "Choose setting to change [1-5]"
        menu_title = "Main Menu"
        opt_hdl = "[1] HDL Transfer (hdl_dump)"
        opt_nbd = "[2] NBD (ps2.sh via WSL2)"
        opt_cfg = "[3] Change Settings"
        opt_exit = "[4] Exit"
        ask_option = "Choose an option [1-4]"
        invalid_option = "Invalid option."
        press_enter = "Press Enter to continue..."
        no_ip = "PS2 IP is not configured. Configure it in Settings [3] first."
        net_fail = "Failed to reach PS2 at {0}. Check connection/HDL server and try again."
        net_ok = "PS2 reachable at {0}."
        no_games = "No supported disc/ISO files found in '{0}'."
        preparing_queue = "Preparing queue ({0} item(s))..."
        converting_cd = "Converting multi-track CD '{0}' via binmerge + bchunk..."
        convert_fail = "CD conversion failed for '{0}': {1}"
        id_not_found = "Could not detect valid PS2 Game ID in '{0}'."
        transfer_fail = "Transfer failed: {0}"
        summary_title = "=== Transfer Summary ==="
        summary_ok = "Succeeded ({0}):"
        summary_err = "Failed ({0}):"
        summary_none = "  (none)"
        nbd_running = "Launching ps2.sh via WSL2..."
        nbd_done = "ps2.sh finished with exit code {0}."
        nbd_fail = "Failed to start ps2.sh via WSL2: {0}"
        bye = "Exiting PS2-Game-Bench. Bye!"
    }
    pt_BR = @{
        banner = "=== PS2-Game-Bench ==="
        setup_title = "Configuracao Inicial / Ajustes"
        ask_lang = "Escolha o idioma [1] EN (Ingles) ou [2] pt_BR (Portugues)"
        ask_ip = "Informe o IP do PS2 (deixe em branco se nao for definir agora)"
        ask_change_games_dir = "Deseja alterar a pasta dos jogos? Atual [{0}] (s/N)"
        ask_games_dir = "Informe o caminho da pasta de jogos (ou Enter para manter [{0}])"
        ask_rename_iso = "Renomear ISOs na pasta para 'Titulo [ID].iso'? (s/N)"
        config_saved = "Configuracao salva em config.json."
        cfg_menu_title = "Configuracoes"
        cfg_opt_lang = "[1] Idioma [{0}]"
        cfg_opt_ip = "[2] IP do PS2 [{0}]"
        cfg_opt_games_dir = "[3] Pasta dos Jogos [{0}]"
        cfg_opt_rename_iso = "[4] Renomear ISOs [{0}]"
        cfg_opt_back = "[5] Voltar ao Menu Principal"
        cfg_ask_option = "Escolha a configuracao para alterar [1-5]"
        menu_title = "Menu Principal"
        opt_hdl = "[1] Transferencia HDL (hdl_dump)"
        opt_nbd = "[2] NBD (ps2.sh via WSL2)"
        opt_cfg = "[3] Alterar Configuracoes"
        opt_exit = "[4] Sair"
        ask_option = "Escolha uma opcao [1-4]"
        invalid_option = "Opcao invalida."
        press_enter = "Pressione Enter para continuar..."
        no_ip = "O IP do PS2 nao esta configurado. Configure na opcao [3] primeiro."
        net_fail = "Falha ao conectar ao PS2 em {0}. Verifique a rede/HDL e tente novamente."
        net_ok = "PS2 acessivel em {0}."
        no_games = "Nenhum arquivo de jogo suportado encontrado em '{0}'."
        preparing_queue = "Preparando fila ({0} item(ns))..."
        converting_cd = "Convertendo CD multi-track '{0}' com binmerge + bchunk..."
        convert_fail = "Falha na conversao do CD '{0}': {1}"
        id_not_found = "Nao foi possivel detectar um Game ID valido do PS2 em '{0}'."
        transfer_fail = "Falha na transferencia: {0}"
        summary_title = "=== Resumo da Transferencia ==="
        summary_ok = "Concluidos ({0}):"
        summary_err = "Com erro ({0}):"
        summary_none = "  (nenhum)"
        nbd_running = "Chamando ps2.sh via WSL2..."
        nbd_done = "ps2.sh finalizado com codigo de saida {0}."
        nbd_fail = "Falha ao executar ps2.sh via WSL2: {0}"
        bye = "Saindo do PS2-Game-Bench. Ate mais!"
    }
}

$script:Strings = $FallbackStrings["EN"]

function Load-Language {
    param([string]$LangCode)
    $code = if ($LangCode -eq "pt_BR") { "pt_BR" } else { "EN" }
    $file = Join-Path $LangDir "$code.json"
    $dict = @{}
    foreach ($k in $FallbackStrings[$code].Keys) {
        $dict[$k] = $FallbackStrings[$code][$k]
    }
    if (Test-Path -LiteralPath $file) {
        try {
            $jsonObj = Get-Content -LiteralPath $file -Raw -Encoding UTF8 | ConvertFrom-Json
            foreach ($prop in $jsonObj.PSObject.Properties) {
                $dict[$prop.Name] = [string]$prop.Value
            }
        } catch {
            Write-Log "WARN" "Falha ao ler arquivo de idioma '$file': $($_.Exception.Message)"
        }
    }
    $script:Strings = $dict
}

function T {
    param(
        [string]$Key,
        [object[]]$FormatArgs = @()
    )
    $template = if ($script:Strings.ContainsKey($Key)) { $script:Strings[$Key] } else { $Key }
    if ($FormatArgs.Count -gt 0) {
        return ($template -f $FormatArgs)
    }
    return $template
}

# --- Config e First Time Setup ---
function Get-DefaultConfig {
    return [PSCustomObject]@{
        ps2_ip     = ""
        language   = "EN"
        games_dir  = ".\Games"
        rename_iso = $false
    }
}

function Save-Config {
    param([PSCustomObject]$Cfg)
    $Cfg | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath $ConfigPath -Encoding UTF8
    Write-Log "INFO" "Configuracao salva em $ConfigPath (ps2_ip='$($Cfg.ps2_ip)', language='$($Cfg.language)', games_dir='$($Cfg.games_dir)', rename_iso='$($Cfg.rename_iso)')."
}

function Set-ConfigLanguage {
    param([string]$CurrentLang)
    while ($true) {
        $choice = (Read-Host (T "ask_lang")).Trim()
        if ($choice -eq "1" -or $choice -ieq "EN") {
            Load-Language -LangCode "EN"
            return "EN"
        }
        if ($choice -eq "2" -or $choice -ieq "pt_BR" -or $choice -ieq "PT_BR") {
            Load-Language -LangCode "pt_BR"
            return "pt_BR"
        }
        Write-Host (T "invalid_option")
    }
}

function Set-ConfigIp {
    return (Read-Host (T "ask_ip")).Trim()
}

function Set-ConfigGamesDir {
    param([string]$CurrentGamesDir)
    $currentGames = if ([string]::IsNullOrWhiteSpace($CurrentGamesDir)) { ".\Games" } else { $CurrentGamesDir }
    $changeAns = (Read-Host (T "ask_change_games_dir" @($currentGames))).Trim()
    if ($changeAns -match '^(y|yes|s|sim)$') {
        $newDir = (Read-Host (T "ask_games_dir" @($currentGames))).Trim()
        if (-not [string]::IsNullOrWhiteSpace($newDir)) {
            return $newDir
        }
    }
    return $currentGames
}

function Set-ConfigRenameIso {
    $renameAns = (Read-Host (T "ask_rename_iso")).Trim()
    return ($renameAns -match '^(y|yes|s|sim)$')
}

function Invoke-SetupWizard {
    param([PSCustomObject]$CurrentCfg)
    Clear-Host
    Write-Host (T "setup_title")
    $lang  = Set-ConfigLanguage -CurrentLang $CurrentCfg.language
    $ip    = Set-ConfigIp
    $dir   = Set-ConfigGamesDir -CurrentGamesDir $CurrentCfg.games_dir
    $ren   = Set-ConfigRenameIso
    $cfg   = [PSCustomObject]@{ ps2_ip = $ip; language = $lang; games_dir = $dir; rename_iso = $ren }
    Save-Config -Cfg $cfg
    Write-Host (T "config_saved")
    return $cfg
}

function Invoke-SettingsMenu {
    param([PSCustomObject]$CurrentCfg)
    $cfg = $CurrentCfg
    while ($true) {
        Clear-Host
        Write-Host (T "banner")
        Write-Host (T "cfg_menu_title")
        Write-Host (T "cfg_opt_lang" @($cfg.language))
        Write-Host (T "cfg_opt_ip" @($cfg.ps2_ip))
        Write-Host (T "cfg_opt_games_dir" @($cfg.games_dir))
        Write-Host (T "cfg_opt_rename_iso" @($cfg.rename_iso))
        Write-Host (T "cfg_opt_back")
        $sub = (Read-Host (T "cfg_ask_option")).Trim()
        switch ($sub) {
            "1" { $cfg.language = Set-ConfigLanguage -CurrentLang $cfg.language; Save-Config -Cfg $cfg }
            "2" { $cfg.ps2_ip = Set-ConfigIp; Save-Config -Cfg $cfg }
            "3" { $cfg.games_dir = Set-ConfigGamesDir -CurrentGamesDir $cfg.games_dir; Save-Config -Cfg $cfg }
            "4" { $cfg.rename_iso = Set-ConfigRenameIso; Save-Config -Cfg $cfg }
            "5" { return $cfg }
            default { Write-Host (T "invalid_option"); Start-Sleep -Milliseconds 700 }
        }
    }
}

function Resolve-GamesFullPath {
    param([string]$GamesDir)
    if ([string]::IsNullOrWhiteSpace($GamesDir)) {
        return $DefaultGamesDir
    }
    if ([System.IO.Path]::IsPathRooted($GamesDir)) {
        return $GamesDir
    }
    return [System.IO.Path]::GetFullPath((Join-Path $RootDir $GamesDir))
}

# --- Lookup, ID e Sanitizacao ---
$script:TitlesDbCache = $null

function Get-TitlesDatabase {
    if ($null -ne $script:TitlesDbCache) {
        return $script:TitlesDbCache
    }
    $map = @{}
    if (Test-Path -LiteralPath $DbPath) {
        foreach ($rawLine in (Get-Content -LiteralPath $DbPath -Encoding UTF8)) {
            $line = $rawLine.Trim()
            if ([string]::IsNullOrWhiteSpace($line) -or $line.StartsWith("#")) { continue }
            # Formato: SCUS_973.99 God of War (ID seguido de espaco/tab e o titulo)
            if ($line -match '^([A-Za-z]{4}[_-]\d{3}\.\d{2})\s+(.+)$') {
                $idKey = $matches[1].ToUpperInvariant().Replace('-', '_')
                $titleVal = $matches[2].Trim()
                if (-not $map.ContainsKey($idKey)) {
                    $map[$idKey] = $titleVal
                }
            }
        }
        Write-Log "INFO" "TitlesDB carregado com $($map.Count) entradas de '$DbPath'."
    } else {
        Write-Log "WARN" "TitlesDB nao encontrado em '$DbPath'; usando fallback no nome do arquivo."
    }
    $script:TitlesDbCache = $map
    return $map
}

function Get-Ps2GameId {
    param([string]$FilePath)

    # 1. Tenta extrair direto do nome do arquivo (ex.: SCUS_973.99 ou SLPS_256.51)
    $baseName = [System.IO.Path]::GetFileNameWithoutExtension($FilePath)
    if ($baseName -match '([A-Za-z]{4}[_-]\d{3}\.\d{2})') {
        return $matches[1].ToUpperInvariant().Replace('-', '_')
    }

    # 2. Usa hdl_dump cdvd_info2 (instantaneo, sem carregar a ISO na RAM)
    if (Test-Path -LiteralPath $HdlDumpExe) {
        $infoOut = (& $HdlDumpExe cdvd_info2 $FilePath 2>$null) -join " "
        if ($infoOut -match '([A-Za-z]{4}[_-]\d{3}\.\d{2})') {
            return $matches[1].ToUpperInvariant().Replace('-', '_')
        }
    }

    return $null
}

function Format-SanitizedTitle {
    param([string]$RawTitle)

    $s = $RawTitle
    # Troca ":" por "-"
    $s = $s -replace ':', ' -'
    # Remove tags comuns entre colchetes/parenteses no fim ou soltas de release
    $s = $s -replace '\[[^\]]*\]', ''
    $s = $s -replace '\([^)]*(?:USA|EUR|PAL|NTSC|JAP|JPN|SLUS|SLES|SCUS|SCES|SLPS|SLPM|ISO|BIN|CUE|RIP|DVD|CD)[^)]*\)', ''
    # Remove caracteres invalidos para Windows e APA
    $s = $s -replace '[<>:"/\\|?*]', ''
    $s = [Regex]::Replace($s, '[\x00-\x1F]', '')
    # Colapsa espacos e hifens duplicados
    $s = [Regex]::Replace($s, '\s+', ' ').Trim()
    $s = [Regex]::Replace($s, '(\s*-\s*){2,}', ' - ').Trim(' ', '-')

    if ([string]::IsNullOrWhiteSpace($s)) {
        return "PS2_Game"
    }
    return $s
}

function Resolve-GameTitle {
    param(
        [string]$GameId,
        [string]$FallbackName
    )
    $db = Get-TitlesDatabase
    $raw = $null
    if (-not [string]::IsNullOrWhiteSpace($GameId) -and $db.ContainsKey($GameId)) {
        $raw = $db[$GameId]
    } else {
        $raw = $FallbackName -replace '\[[^\]]+\]', '' -replace '\.[^.]+$', ''
    }
    return (Format-SanitizedTitle -RawTitle $raw)
}

# --- Pre-checagem de conexao com o PS2 ---
function Test-Ps2Connection {
    param(
        [string]$Ip,
        [string]$HdlPath
    )
    if ([string]::IsNullOrWhiteSpace($Ip) -or (-not (Test-Path -LiteralPath $HdlPath))) {
        return $false
    }
    for ($attempt = 1; $attempt -le 3; $attempt++) {
        try {
            $ping = Test-Connection -ComputerName $Ip -Count 1 -Quiet -ErrorAction SilentlyContinue
            if ($ping) {
                & $HdlPath hdl_toc $Ip > $null 2>&1
                if ($LASTEXITCODE -eq 0) {
                    return $true
                }
            }
        } catch { }
        if ($attempt -lt 3) {
            Start-Sleep -Seconds 1
        }
    }
    return $false
}

# --- Conversao de CD multi-track (binmerge + bchunk) ---
function Convert-CdToIso {
    param(
        [string]$CuePath,
        [string]$WorkDir
    )
    if (-not (Test-Path -LiteralPath $BinmergeExe)) {
        throw "binmerge.exe nao encontrado em '$BinmergeExe'."
    }
    if (-not (Test-Path -LiteralPath $BchunkExe)) {
        throw "bchunk.exe nao encontrado em '$BchunkExe'."
    }

    $stem       = [System.IO.Path]::GetFileNameWithoutExtension($CuePath)
    $mergedBase = Join-Path $WorkDir ("merged_" + $stem)
    $mergedCue  = "$mergedBase.cue"
    $mergedBin  = "$mergedBase.bin"
    $outIsoBase = Join-Path $WorkDir ("out_" + $stem)
    $outIso     = "$outIsoBase.iso"

    $cueContent = Get-Content -LiteralPath $CuePath -Raw
    $fileMatches = [Regex]::Matches($cueContent, '(?im)^\s*FILE\s+"([^"]+)"')
    if ($fileMatches.Count -le 1) {
        $singleBin = Join-Path (Split-Path -Parent $CuePath) $fileMatches[0].Groups[1].Value
        & $BchunkExe $singleBin $CuePath $outIsoBase > $null 2>&1
    } else {
        & $BinmergeExe $CuePath $mergedBase > $null 2>&1
        if ($LASTEXITCODE -ne 0 -or (-not (Test-Path -LiteralPath $mergedCue)) -or (-not (Test-Path -LiteralPath $mergedBin))) {
            throw "binmerge falhou ao mesclar '$CuePath' (ExitCode=$LASTEXITCODE)."
        }
        & $BchunkExe $mergedBin $mergedCue $outIsoBase > $null 2>&1
    }
    # bchunk pode gerar out_stem01.iso ou out_stem.iso conforme versao
    $generatedIso = $null
    if (Test-Path -LiteralPath $outIso) {
        $generatedIso = $outIso
    } else {
        $cand = Get-ChildItem -LiteralPath $WorkDir -Filter ("out_" + $stem + "*.iso") | Select-Object -First 1
        if ($null -ne $cand) {
            $generatedIso = $cand.FullName
        }
    }

    if ([string]::IsNullOrWhiteSpace($generatedIso) -or (-not (Test-Path -LiteralPath $generatedIso))) {
        throw "bchunk nao gerou arquivo .iso para '$CuePath' (ExitCode=$LASTEXITCODE)."
    }

    return $generatedIso
}

# --- Telemetria e transferencia HDL ---
function Format-Eta {
    param([double]$Seconds)
    if ($Seconds -le 0 -or [double]::IsInfinity($Seconds) -or [double]::IsNaN($Seconds)) {
        return "--m--s"
    }
    $ts = [TimeSpan]::FromSeconds([Math]::Ceiling($Seconds))
    if ($ts.TotalHours -ge 1) {
        return "{0:00}h{1:00}m" -f [Math]::Floor($ts.TotalHours), $ts.Minutes
    }
    return "{0:00}m{1:00}s" -f $ts.Minutes, $ts.Seconds
}

function Get-ProgressBar {
    param(
        [double]$Percent,
        [int]$Width = 20
    )
    $clamped = [Math]::Max(0.0, [Math]::Min(100.0, $Percent))
    $filled  = [int][Math]::Round(($clamped / 100.0) * $Width)
    $empty   = $Width - $filled
    return ("█" * $filled) + ("░" * $empty)
}

function Invoke-HdlTransferOption {
    param([PSCustomObject]$Cfg)
    
    Clear-Host

    if ([string]::IsNullOrWhiteSpace($Cfg.ps2_ip)) {
        Write-Host (T "no_ip")
        Write-Log "WARN" "Tentativa de transferencia HDL sem IP configurado."
        [void](Read-Host (T "press_enter"))
        return
    }

    if (-not (Test-Path -LiteralPath $HdlDumpExe)) {
        $msg = "hdl_dump.exe nao encontrado em '$HdlDumpExe'."
        Write-Host $msg
        Write-Log "ERROR" $msg
        [void](Read-Host (T "press_enter"))
        return
    }

    if (-not (Test-Ps2Connection -Ip $Cfg.ps2_ip -HdlPath $HdlDumpExe)) {
        Write-Host (T "net_fail" @($Cfg.ps2_ip))
        Write-Log "ERROR" "Falha na pre-checagem de conexao com o PS2 em '$($Cfg.ps2_ip)'."
        [void](Read-Host (T "press_enter"))
        return
    }

    Write-Host (T "net_ok" @($Cfg.ps2_ip))
    Write-Log "INFO" "Pre-checagem de rede OK para PS2 em '$($Cfg.ps2_ip)'."

    $gamesFullPath = Resolve-GamesFullPath -GamesDir $Cfg.games_dir
    if (-not (Test-Path -LiteralPath $gamesFullPath)) {
        New-Item -ItemType Directory -Path $gamesFullPath -Force | Out-Null
    }

    $candidates = Get-ChildItem -LiteralPath $gamesFullPath -File | Where-Object {
        $_.Extension -ieq ".iso" -or $_.Extension -ieq ".cue"
    } | Sort-Object Name

    if ($null -eq $candidates -or @($candidates).Count -eq 0) {
        Write-Host (T "no_games" @($gamesFullPath))
        Write-Log "WARN" "Nenhum arquivo .iso ou .cue encontrado em '$gamesFullPath'."
        [void](Read-Host (T "press_enter"))
        return
    }

    $tempWorkDir = Join-Path $env:TEMP ("PS2GameBench_" + $RunStamp)
    New-Item -ItemType Directory -Path $tempWorkDir -Force | Out-Null

    $succeeded = New-Object System.Collections.Generic.List[string]
    $failed    = New-Object System.Collections.Generic.List[string]
    $queueList = New-Object System.Collections.Generic.List[object]

    Write-Host (T "preparing_queue" @(@($candidates).Count))

    foreach ($f in @($candidates)) {
        try {
            $isoSource = $f.FullName
            $mediaType = "DVD"

            if ($f.Extension -ieq ".cue") {
                $mediaType = "CD"
                Write-Host (T "converting_cd" @($f.Name))
                Write-Log "INFO" "Convertendo CD '$($f.FullName)'."
                $isoSource = Convert-CdToIso -CuePath $f.FullName -WorkDir $tempWorkDir
            }

            $gameId = Get-Ps2GameId -FilePath $isoSource
            if ([string]::IsNullOrWhiteSpace($gameId)) {
                $gameId = Get-Ps2GameId -FilePath $f.FullName
            }
            if ([string]::IsNullOrWhiteSpace($gameId)) {
                $reason = (T "id_not_found" @($f.Name))
                Write-Log "ERROR" "$reason ($($f.FullName))"
                $failed.Add("$($f.Name) -> $reason")
                continue
            }

            $sanitizedTitle = Resolve-GameTitle -GameId $gameId -FallbackName $f.BaseName
            $finalIsoName = if ($Cfg.rename_iso) {
                "$sanitizedTitle [$gameId].iso"
            } else {
                "$($f.BaseName).iso"
            }
            $finalIsoPath   = Join-Path $gamesFullPath $finalIsoName

            if ($isoSource -ne $finalIsoPath) {
                if (Test-Path -LiteralPath $finalIsoPath) {
                    Remove-Item -LiteralPath $finalIsoPath -Force
                }
                if ($f.Extension -ieq ".iso") {
                    Move-Item -LiteralPath $isoSource -Destination $finalIsoPath -Force
                } else {
                    Copy-Item -LiteralPath $isoSource -Destination $finalIsoPath -Force
                }
            }

            Write-Log "INFO" "Preparado: Title='$sanitizedTitle', ID='$gameId', Tipo='$mediaType', ISO='$finalIsoPath'."

            $queueList.Add([PSCustomObject]@{
                Title     = $sanitizedTitle
                GameId    = $gameId
                MediaType = $mediaType
                IsoPath   = $finalIsoPath
            })
        } catch {
            $reason = $_.Exception.Message
            Write-Log "ERROR" "Erro ao preparar '$($f.Name)': $reason"
            $failed.Add("$($f.Name) -> $reason")
        }
    }

    $total = $queueList.Count
    for ($i = 0; $i -lt $total; $i++) {
        $item       = $queueList[$i]
        $num        = $i + 1
        $header     = "[$num/$total] $($item.Title) [$($item.GameId)] [$($item.MediaType)]"
        $subCommand = if ($item.MediaType -eq "CD") { "inject_cd" } else { "inject_dvd" }

        Write-Host ""
        Write-Host $header
        Write-Log "INFO" "Transferindo $header com '$subCommand' para $($Cfg.ps2_ip) | Arquivo: '$($item.IsoPath)'."

        try {
            $fileBytes   = [double](Get-Item -LiteralPath $item.IsoPath).Length
            $sw          = [System.Diagnostics.Stopwatch]::StartNew()
            $lastPct     = 0.0
            $lastSpeedMb = 5.0
            $lastEtaStr  = "--m--s"
            $stderrLines = New-Object System.Collections.Generic.List[string]

            $argList = @($subCommand, $Cfg.ps2_ip, $item.Title, $item.IsoPath, $item.GameId)
            $cmdLine = ($argList | ForEach-Object {
                if ($_ -match '\s') { '"' + $_ + '"' } else { $_ }
            }) -join " "

            $psi = New-Object System.Diagnostics.ProcessStartInfo
            $psi.FileName               = $HdlDumpExe
            $psi.Arguments              = $cmdLine
            $psi.UseShellExecute        = $false
            $psi.RedirectStandardOutput = $true
            $psi.RedirectStandardError  = $true
            $psi.CreateNoWindow         = $true

            $proc = New-Object System.Diagnostics.Process
            $proc.StartInfo = $psi
            [void]$proc.Start()

            $buf = New-Object System.Text.StringBuilder
            while (($ch = $proc.StandardOutput.Read()) -ne -1) {
                $c = [char]$ch
                if ($c -eq "`r" -or $c -eq "`n") {
                    $outLine = $buf.ToString()
                    [void]$buf.Clear()
                    if ([string]::IsNullOrWhiteSpace($outLine)) { continue }

                    if ($outLine -match '(\d{1,3}(?:\.\d+)?)\s*%') {
                        $lastPct = [Math]::Min(100.0, [double]$matches[1])
                    }
                    if ($outLine -match '(\d+(?:\.\d+)?)\s*MB/s') {
                        $lastSpeedMb = [double]$matches[1]
                    } elseif ($sw.Elapsed.TotalSeconds -gt 0.25 -and $lastPct -gt 0) {
                        $estBytes = ($lastPct / 100.0) * $fileBytes
                        $lastSpeedMb = [Math]::Max(0.01, ($estBytes / 1MB) / $sw.Elapsed.TotalSeconds)
                    }

                    if ($lastPct -gt 0 -and $lastPct -lt 100 -and $lastSpeedMb -gt 0) {
                        $remMb = ((100.0 - $lastPct) / 100.0) * ($fileBytes / 1MB)
                        $lastEtaStr = Format-Eta -Seconds ($remMb / $lastSpeedMb)
                    } elseif ($lastPct -ge 100) {
                        $lastEtaStr = "00m00s"
                    }

                    $bar = Get-ProgressBar -Percent $lastPct -Width 20
                    $statusLine = "[{0}] {1,5:N1}% | {2,5:N2} MB/s | ETA {3}" -f $bar, $lastPct, $lastSpeedMb, $lastEtaStr
                    Write-Host ("`r" + $statusLine) -NoNewline
                } else {
                    [void]$buf.Append($c)
                }
            }

            while (-not $proc.StandardError.EndOfStream) {
                $errLine = $proc.StandardError.ReadLine()
                if (-not [string]::IsNullOrWhiteSpace($errLine)) {
                    $stderrLines.Add($errLine)
                }
            }

            $proc.WaitForExit()
            $sw.Stop()

            if ($proc.ExitCode -eq 0) {
                $avgSpeed = if ($sw.Elapsed.TotalSeconds -gt 0) { ($fileBytes / 1MB) / $sw.Elapsed.TotalSeconds } else { $lastSpeedMb }
                $finalBar = Get-ProgressBar -Percent 100.0 -Width 20
                $doneLine = "[{0}] 100.0% | {1,5:N2} MB/s | ETA 00m00s" -f $finalBar, $avgSpeed
                Write-Host ("`r" + $doneLine)
                Write-Log "INFO" "Sucesso em $header ($([Math]::Round($sw.Elapsed.TotalSeconds, 1))s, $([Math]::Round($avgSpeed, 2)) MB/s)."
                $succeeded.Add($header)
            } else {
                Write-Host ""
                $errDetail = if ($stderrLines.Count -gt 0) { ($stderrLines -join " | ") } else { "hdl_dump exit code $($proc.ExitCode)" }
                $failMsg = (T "transfer_fail" @($errDetail))
                Write-Host $failMsg
                Write-Log "ERROR" "Falha em $header : $errDetail"
                $failed.Add("$header -> $errDetail")
            }
        } catch {
            Write-Host ""
            $reason = $_.Exception.Message
            Write-Host (T "transfer_fail" @($reason))
            Write-Log "ERROR" "Excecao ao transferir $header : $reason"
            $failed.Add("$header -> $reason")
        }
    }

    if (Test-Path -LiteralPath $tempWorkDir) {
        Remove-Item -LiteralPath $tempWorkDir -Recurse -Force -ErrorAction SilentlyContinue
    }

    # --- Resumo final ---
    Write-Host ""
    Write-Host (T "summary_title")
    Write-Host (T "summary_ok" @($succeeded.Count))
    if ($succeeded.Count -eq 0) {
        Write-Host (T "summary_none")
    } else {
        foreach ($okItem in $succeeded) { Write-Host "  + $okItem" }
    }

    Write-Host (T "summary_err" @($failed.Count))
    if ($failed.Count -eq 0) {
        Write-Host (T "summary_none")
    } else {
        foreach ($errItem in $failed) { Write-Host "  - $errItem" }
    }

    Write-Log "INFO" "Resumo final HDL -> Sucessos: $($succeeded.Count) | Falhas: $($failed.Count)."
    Write-Host ""
    [void](Read-Host (T "press_enter"))
}

# --- Opcao 2: NBD (ps2.sh via WSL2 sem modificacao nem argumentos) ---
function Invoke-NbdOption {
    Clear-Host
    Write-Host (T "nbd_running")
    Write-Log "INFO" "Acionando ~/ps2.sh via WSL2 (sem modificacoes no script nem argumentos)."

    try {
        wsl.exe bash -lc '~/ps2.sh'
        $code = $LASTEXITCODE
        Write-Host (T "nbd_done" @($code))
        if ($code -eq 0) {
            Write-Log "INFO" "~/ps2.sh finalizado com sucesso (ExitCode=0)."
        } else {
            Write-Log "WARN" "~/ps2.sh finalizou com codigo de saida $code."
        }
    } catch {
        $errMsg = $_.Exception.Message
        Write-Host (T "nbd_fail" @($errMsg))
        Write-Log "ERROR" "Erro ao chamar ~/ps2.sh via WSL2: $errMsg"
    }

    [void](Read-Host (T "press_enter"))
}

# --- Inicializacao ---
Write-Log "INFO" "Sessao PS2-Game-Bench iniciada. Log: $LogFile"

if (-not (Test-Path -LiteralPath $ConfigPath)) {
    $initCfg = Get-DefaultConfig
    Save-Config -Cfg $initCfg
    Load-Language -LangCode $initCfg.language
    $config = Invoke-SetupWizard -CurrentCfg $initCfg
} else {
    try {
        $loaded = Get-Content -LiteralPath $ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json
        $config = [PSCustomObject]@{
            ps2_ip    = if ($null -ne $loaded.ps2_ip) { [string]$loaded.ps2_ip } else { "" }
            language  = if ($loaded.language -eq "pt_BR") { "pt_BR" } else { "EN" }
            games_dir = if (-not [string]::IsNullOrWhiteSpace([string]$loaded.games_dir)) { [string]$loaded.games_dir } else { ".\Games" }
            rename_iso = if ($null -ne $loaded.PSObject.Properties['rename_iso']) { [bool]$loaded.rename_iso } else { $false }
        }
        Load-Language -LangCode $config.language
    } catch {
        Write-Log "WARN" "config.json invalido ou corrompido; aplicando fallback inicial."
        $fallback = Get-DefaultConfig
        Save-Config -Cfg $fallback
        Load-Language -LangCode $fallback.language
        $config = Invoke-SetupWizard -CurrentCfg $fallback
    }
}

# --- Loop Principal (4 Opcoes) ---
while ($true) {
    Clear-Host
    Write-Host (T "banner")
    Write-Host (T "menu_title")
    Write-Host (T "opt_hdl")
    Write-Host (T "opt_nbd")
    Write-Host (T "opt_cfg")
    Write-Host (T "opt_exit")

    $opt = (Read-Host (T "ask_option")).Trim()
    Write-Log "INFO" "Opcao selecionada no menu: '$opt'."

    switch ($opt) {
        "1" { Invoke-HdlTransferOption -Cfg $config }
        "2" { Invoke-NbdOption }
        "3" { $config = Invoke-SettingsMenu -CurrentCfg $config }
        "4" {
            Write-Host (T "bye")
            Write-Log "INFO" "Encerrando PS2-Game-Bench."
            break
        }
        default {
            Write-Host (T "invalid_option")
            Write-Log "WARN" "Opcao invalida digitada no menu: '$opt'."
        }
    }

    if ($opt -eq "4") {
        break
    }
}
