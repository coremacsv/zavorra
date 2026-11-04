# =====================================================================
#
#   ZAVORRA  -  trova e alleggerisce cio' che parte da solo sul tuo PC
#   Versione 1.1  -  by lozy
#
#   Windows fa partire decine di programmi ad ogni accensione senza
#   dirtelo: servizi, attivita' pianificate, voci di avvio automatico.
#   Zavorra li trova, ti dice chi sono e cosa fanno in italiano
#   semplice, e ti lascia spegnere quelli che non ti servono - con un
#   interruttore SEMPRE reversibile: nulla viene cancellato per sempre.
#
#   Non tocca MAI nulla firmato da Microsoft: quello e' Windows stesso,
#   non zavorra.
#
# =====================================================================

$ErrorActionPreference = 'SilentlyContinue'
$ProgressPreference    = 'SilentlyContinue'
$VERSIONE = '1.1'

function Larghezza {
    $w = 100
    try { $w = $Host.UI.RawUI.WindowSize.Width } catch { $w = 100 }
    if (-not $w -or $w -lt 40) { $w = 80 }
    return $w
}
function Firma([int]$bordoDestro) {
    $testo = '~ by lozy ~'
    $pad = $bordoDestro - $testo.Length
    if ($pad -lt 0) { $pad = 0 }
    Write-Host (" " * $pad) -NoNewline
    Write-Host '~ ' -NoNewline -ForegroundColor DarkGray
    Write-Host 'by ' -NoNewline -ForegroundColor DarkGray
    Write-Host 'lozy' -NoNewline -ForegroundColor Yellow
    Write-Host ' ~' -ForegroundColor DarkGray
}
# Font a matrice 5x5 per lettera, reso a doppia larghezza (ogni bit = 2
# colonne di blocco): generato e controllato riga per riga fuori da
# questo script prima di essere incollato qui, per evitare gli stessi
# disallineamenti avuti col logo di Sentinella.
function Insegna {
    $w = Larghezza
    $font = @{
        'Z' = @('11111','00011','00100','01000','11111')
        'A' = @('01110','10001','11111','10001','10001')
        'V' = @('10001','10001','10001','01010','00100')
        'O' = @('01110','10001','10001','10001','01110')
        'R' = @('11110','10001','11110','10100','10010')
    }
    $parola = 'ZAVORRA'
    $righe = @('', '', '', '', '')
    foreach ($c in $parola.ToCharArray()) {
        $glifo = $font[[string]$c]
        for ($r = 0; $r -lt 5; $r++) {
            $out = ''
            foreach ($bit in $glifo[$r].ToCharArray()) { if ($bit -eq '1') { $out += '██' } else { $out += '  ' } }
            $righe[$r] += $out + '  '
        }
    }
    # Gradiente giallo -> grigio: il colore del nastro di segnalazione,
    # per il tema "peso da togliere". 84 colonne, sotto quella soglia si
    # passa alla versione compatta a una riga.
    $colori = @('Yellow', 'Yellow', 'DarkYellow', 'DarkYellow', 'Gray')
    if ($w -ge 88) {
        Write-Host ""
        for ($i = 0; $i -lt $righe.Count; $i++) { Write-Host ("  " + $righe[$i]) -ForegroundColor $colori[$i] }
        Firma 84
    } else {
        Write-Host ""
        Write-Host "  ZAVORRA" -ForegroundColor Yellow
    }
    Write-Host ""
    Write-Host "  " -NoNewline
    Write-Host "[ " -NoNewline -ForegroundColor DarkGray
    Write-Host "alleggerisci il tuo PC" -NoNewline -ForegroundColor White
    Write-Host " ]" -NoNewline -ForegroundColor DarkGray
    Write-Host "  v$VERSIONE" -ForegroundColor DarkYellow
    Write-Host ("  " + ("=" * ([Math]::Min(80, (Larghezza) - 4)))) -ForegroundColor DarkGray
}
function Riquadro($righe, $colore) {
    $L = 68
    Write-Host ("   +" + ("-" * $L) + "+") -ForegroundColor $colore
    foreach ($r in $righe) {
        $sp = $L - 2 - $r.Length
        if ($sp -lt 0) { $sp = 0 }
        Write-Host ("   | " + $r + (" " * $sp) + " |") -ForegroundColor $colore
    }
    Write-Host ("   +" + ("-" * $L) + "+") -ForegroundColor $colore
}

# Senza questo i caratteri a blocchi escono come punti interrogativi.
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}

# Il file .bat imposta la finestra a 40 righe visibili con "mode con", ma
# senza questo la "memoria" della finestra (il buffer) resta anch'essa a
# 40: appena l'elenco piu' l'osservazione superano quella soglia, le righe
# vecchie non sono solo fuori vista, sono CANCELLATE per sempre - stesso
# bug gia' trovato e risolto su Sentinella. Si allarga solo la memoria
# (altezza del buffer), la finestra visibile resta uguale.
try {
    $rawui = $Host.UI.RawUI
    $buffer = $rawui.BufferSize
    if ($buffer.Height -lt 3000) {
        $buffer.Height = 3000
        $rawui.BufferSize = $buffer
    }
} catch { }

function Titolo($t) {
    Write-Host ""
    Write-Host ("-" * 74) -ForegroundColor DarkGray
    Write-Host "  $t" -ForegroundColor Cyan
    Write-Host ("-" * 74) -ForegroundColor DarkGray
}

# --- stesso controllo oggettivo di Sentinella: la firma digitale --------
function FirmaValida($percorso) {
    if (-not $percorso -or -not (Test-Path -LiteralPath $percorso -ErrorAction SilentlyContinue)) { return $false }
    $f = Get-AuthenticodeSignature -LiteralPath $percorso
    return ($f.Status -eq 'Valid')
}
function NomeFirmatario($percorso) {
    if (-not $percorso -or -not (Test-Path -LiteralPath $percorso -ErrorAction SilentlyContinue)) { return $null }
    $f = Get-AuthenticodeSignature -LiteralPath $percorso
    if ($f.Status -ne 'Valid' -or -not $f.SignerCertificate) { return $null }
    $s = $f.SignerCertificate.Subject
    # Il nome puo' essere tra virgolette e contenere virgole al suo interno
    # (es. CN="Corsair Memory, Inc.", O=...): senza controllare prima questo
    # caso, il taglio al primo "," tronca il nome a meta' e lascia dentro
    # la virgoletta di apertura.
    $m = [regex]::Match($s, '^CN="([^"]+)"')
    if ($m.Success) { return $m.Groups[1].Value }
    $m = [regex]::Match($s, '^CN=([^,]+)')
    if ($m.Success) { return $m.Groups[1].Value.Trim() }
    return $null
}
function EMicrosoft($firmatario) {
    if (-not $firmatario) { return $false }
    return ($firmatario -match '^Microsoft\b')
}
# Spegnerli lascerebbe il PC meno protetto: si mostrano ma con un avviso esplicito.
function EProtezione($nome, $percorso) {
    return ("$nome $percorso" -match '(?i)malwarebytes|bitdefender|kaspersky|norton|avast|\bavg\b|eset|mcafee|sophos|trend ?micro|f-secure|webroot|antivirus|firewall|vpn')
}
# Un servizio/attivita' punta a un eseguibile dentro una riga di comando
# spesso tra virgolette e con parametri dietro: qui si isola solo il
# percorso del file, che e' l'unica parte da controllare per la firma.
function EstraiPercorsoEseguibile($comando) {
    if (-not $comando) { return $null }
    $c = [Environment]::ExpandEnvironmentVariables([string]$comando).Trim()
    if ($c.StartsWith('"')) {
        $fine = $c.IndexOf('"', 1)
        if ($fine -gt 0) { return $c.Substring(1, $fine - 1) }
    }
    # Il primo ".exe" chiude il percorso anche se contiene spazi ("C:\Program Files\...").
    $m = [regex]::Match($c, '^.+?\.exe(?=\s|$)', 'IgnoreCase')
    if ($m.Success) { return $m.Value }
    return $c
}

# Archivio di programmi comuni, per spiegare in italiano semplice senza
# dover indovinare: parte piccolo apposta, cresce con casi reali (stessa
# filosofia dell'archivio di Sentinella). Le voci sotto vengono da un
# vero elenco di avvio automatico controllato stasera.
$archivioNoto = [ordered]@{
    'RtkAudUService'          = "Servizio audio Realtek: gestisce la scheda audio della scheda madre."
    'iCUE'                    = "Software Corsair per tastiera/mouse/ventole/RGB."
    'OneDrive'                = "Sincronizzazione file cloud di Microsoft OneDrive."
    'Discord'                 = "Client di chat Discord: parte per farti risultare online piu' in fretta."
    'Steam'                   = "Client Steam: parte per controllare aggiornamenti dei giochi in sottofondo."
    'NoiseSuppression'        = "Filtro audio per ridurre il rumore di sottofondo nel microfono."
    'Stream Deck'             = "Software di controllo per la Elgato Stream Deck."
    'MicrosoftEdgeAutoLaunch' = "Fa partire un processo di Edge in sottofondo per aprirlo piu' in fretta."
    'AMDRSServ'               = "Host di Radeon Software (AMD): serve solo se usi ReLive per registrare clip."
    'RSServCmd'               = "Lanciatore di Radeon Software (AMD): come sopra, serve solo per ReLive."
    'cncmd'                   = "Supervisore di Radeon Software (AMD) che tiene tutto attivo in sottofondo."
    'Spotify'                 = "Client musicale Spotify: parte per farti trovare l'app gia' pronta."
    'Adobe'                   = "Componente di aggiornamento o avvio rapido dei programmi Adobe."
    'Razer'                   = "Software di controllo periferiche Razer."
    'Logitech'                = "Software di controllo periferiche Logitech (mouse, tastiera, webcam)."
    'NVIDIA'                  = "Componente del software NVIDIA per la scheda video."
    'RealtekAudioUniversal'   = "Servizio audio Realtek: gestisce la scheda audio della scheda madre."
    'EpicGamesLauncher'       = "Launcher di Epic Games: controlla aggiornamenti dei giochi in sottofondo."
    'GalaxyClient'            = "Launcher GOG Galaxy: controlla aggiornamenti dei giochi in sottofondo."
}
function CercaNoto($nome) {
    foreach ($chiave in $archivioNoto.Keys) {
        if ($nome -like "*$chiave*") { return $archivioNoto[$chiave] }
    }
    return $null
}

function ProcessoDi($idProcesso) {
    if (-not $idProcesso -or $idProcesso -eq 0) { return $null }
    return (Get-Process -Id $idProcesso -ErrorAction SilentlyContinue)
}
function DescriviCosto($proc) {
    if (-not $proc) { return "non in esecuzione ora (parte solo all'avvio)" }
    $mb = [math]::Round($proc.WorkingSet64 / 1MB, 0)
    return "in esecuzione ora: $mb MB di memoria"
}

# Per le voci senza un servizio dietro (Attivita' pianificata, Avvio
# automatico) il processo non e' gia' noto: si prova a risalirci dal nome
# del file, cosi' si puo' osservare anche Discord/Steam/ecc. e non solo
# i servizi veri.
function TrovaProcessoInEsecuzione($voce) {
    if ($voce.Processo) { return $voce.Processo }
    if ($voce.Percorso) {
        $nomeFile = [System.IO.Path]::GetFileNameWithoutExtension($voce.Percorso)
        if ($nomeFile) {
            $p = Get-Process -Name $nomeFile -ErrorAction SilentlyContinue | Select-Object -First 1
            if ($p) { return $p }
        }
    }
    return $null
}

# Un solo scatto di CPU/RAM (quello che mostra gia' Task Manager) non dice
# se un programma sta fermo con un picco isolato ogni tanto o se lavora di
# continuo: sono due situazioni molto diverse anche a parita' di "media".
# Si campiona quindi piu' volte nel tempo, come si e' fatto a mano stasera
# per scoprire il comportamento di AMDRSServ.
function OsservaConsumo($voci, [int]$durataSecondi, [int]$intervalloSecondi) {
    $daOsservare = @()
    foreach ($v in $voci) {
        $p = TrovaProcessoInEsecuzione $v
        if ($p) { $daOsservare += [pscustomobject]@{ Voce = $v; Processo = $p; Campioni = New-Object System.Collections.ArrayList } }
    }
    if ($daOsservare.Count -eq 0) {
        Write-Host ""
        Write-Host "  Nessuno dei programmi trovati e' in esecuzione ora: niente da osservare." -ForegroundColor Gray
        return
    }

    Write-Host ""
    Write-Host "  Osservo $($daOsservare.Count) programmi per $durataSecondi secondi. Continua pure a usare il PC normalmente." -ForegroundColor Gray
    Write-Host -NoNewline "  "

    $cicli = [math]::Max(2, [math]::Floor($durataSecondi / $intervalloSecondi))
    for ($ciclo = 0; $ciclo -lt $cicli; $ciclo++) {
        foreach ($d in $daOsservare) {
            $pAgg = Get-Process -Id $d.Processo.Id -ErrorAction SilentlyContinue
            if ($pAgg) {
                [void]$d.Campioni.Add([pscustomobject]@{ Momento = Get-Date; CpuTotale = $pAgg.CPU; RamMB = [math]::Round($pAgg.WorkingSet64 / 1MB, 1) })
            }
        }
        Write-Host -NoNewline "." -ForegroundColor DarkGray
        Start-Sleep -Seconds $intervalloSecondi
    }
    Write-Host ""

    Titolo "Cosa e' emerso dall'osservazione"
    foreach ($d in $daOsservare) {
        $campioni = @($d.Campioni)
        if ($campioni.Count -lt 2) { continue }
        $percentuali = @()
        for ($i = 1; $i -lt $campioni.Count; $i++) {
            $deltaCpu = $campioni[$i].CpuTotale - $campioni[$i - 1].CpuTotale
            $deltaTempo = ($campioni[$i].Momento - $campioni[$i - 1].Momento).TotalSeconds
            if ($deltaTempo -gt 0) { $percentuali += [math]::Round(($deltaCpu / $deltaTempo) * 100, 1) }
        }
        if ($percentuali.Count -eq 0) { continue }
        $media = [math]::Round(($percentuali | Measure-Object -Average).Average, 1)
        $picco = [math]::Round(($percentuali | Measure-Object -Maximum).Maximum, 1)
        $ramMedia = [math]::Round((($campioni | ForEach-Object { $_.RamMB }) | Measure-Object -Average).Average, 0)

        Write-Host ""
        Write-Host "  $($d.Voce.Nome)" -ForegroundColor Yellow
        Write-Host "       CPU media: $media% di un core   -   picco: $picco%   -   RAM media: $ramMedia MB" -ForegroundColor Gray
        if ($media -lt 1 -and $picco -gt 10) {
            Write-Host "       comportamento: quasi fermo, con scatti isolati - si sveglia solo ogni tanto" -ForegroundColor Gray
        } elseif ($media -gt 5) {
            Write-Host "       comportamento: attivo con continuita' per tutto il periodo osservato" -ForegroundColor Gray
        } else {
            Write-Host "       comportamento: consumo trascurabile per tutto il periodo osservato" -ForegroundColor Gray
        }
    }
    Write-Host ""
}

# --- permessi di amministratore: servono per spegnere/riaccendere -------
$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

# --- backup: si scrive SOLO la prima volta che si tocca una voce, mai
# sovrascritto dopo - cosi' "ripristina tutto" torna sempre allo stato
# originale vero, anche se nel frattempo hai acceso/spento la stessa
# cosa piu' volte. Stessa filosofia del backup di Fulmine. -------------
$cartellaZavorra = Join-Path $env:LOCALAPPDATA 'Zavorra'
$fileBackup = Join-Path $cartellaZavorra 'backup-zavorra.json'
$backup = [ordered]@{}
if (Test-Path -LiteralPath $fileBackup) {
    try {
        $letto = Get-Content -LiteralPath $fileBackup -Raw | ConvertFrom-Json
        foreach ($p in $letto.PSObject.Properties) { $backup[$p.Name] = $p.Value }
    } catch { }
}
function SalvaBackup {
    try {
        if (-not (Test-Path -LiteralPath $script:cartellaZavorra)) { New-Item -ItemType Directory -Path $script:cartellaZavorra -Force | Out-Null }
        $script:backup | ConvertTo-Json -Depth 6 | Out-File -FilePath $script:fileBackup -Encoding utf8
    } catch { }
}
function RicordaOriginale($id, $stato) {
    # MAI sovrascrivere un id gia' presente: la prima registrazione e'
    # quella vera, tutte le successive sarebbero gia' lo stato modificato.
    if ($script:backup.Contains($id)) { return }
    $script:backup[$id] = $stato
    SalvaBackup
}

# =====================================================================
#   SCANSIONE
# =====================================================================

function ScansionaServizi {
    $trovati = @()
    foreach ($s in (Get-CimInstance Win32_Service | Where-Object { $_.StartMode -eq 'Auto' })) {
        $percorso = EstraiPercorsoEseguibile $s.PathName
        $firmatario = NomeFirmatario $percorso
        if (EMicrosoft $firmatario) { continue }
        $proc = ProcessoDi $s.ProcessId
        $trovati += [pscustomobject]@{
            Tipo        = 'Servizio'
            Id          = "servizio:$($s.Name)"
            Nome        = $s.DisplayName
            NomeInterno = $s.Name
            Percorso    = $percorso
            Firmatario  = $firmatario
            Spiegazione = CercaNoto $s.DisplayName
            Processo    = $proc
        }
    }
    return $trovati
}

function ScansionaAttivita {
    $trovati = @()
    foreach ($t in (Get-ScheduledTask -ErrorAction SilentlyContinue | Where-Object { $_.State -ne 'Disabled' })) {
        $haTriggerAvvio = $false
        foreach ($tr in $t.Triggers) {
            if ($tr.CimClass.CimClassName -match 'LogonTrigger|BootTrigger') { $haTriggerAvvio = $true }
        }
        if (-not $haTriggerAvvio) { continue }
        foreach ($a in $t.Actions) {
            if (-not $a.Execute) { continue }
            $percorso = EstraiPercorsoEseguibile $a.Execute
            $firmatario = NomeFirmatario $percorso
            if (EMicrosoft $firmatario) { continue }
            # Le attivita' proprie di Windows (Microsoft-Windows-...) restano
            # anche senza un eseguibile firmato disponibile da controllare:
            # si escludono anche per percorso, per prudenza.
            if ($t.TaskPath -like '\Microsoft\Windows\*') { continue }
            $trovati += [pscustomobject]@{
                Tipo        = 'Attivita pianificata'
                Id          = "attivita:$($t.TaskPath)$($t.TaskName)"
                Nome        = $t.TaskName
                TaskPath    = $t.TaskPath
                Percorso    = $percorso
                Firmatario  = $firmatario
                Spiegazione = CercaNoto $t.TaskName
                Processo    = $null
            }
        }
    }
    return $trovati
}

function ScansionaAvvio {
    $trovati = @()
    $chiaviRegistro = @(
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run',
        'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run',
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run'
    )
    foreach ($k in $chiaviRegistro) {
        $item = Get-ItemProperty -Path $k -ErrorAction SilentlyContinue
        if (-not $item) { continue }
        foreach ($pr in $item.PSObject.Properties) {
            if (@('PSPath', 'PSParentPath', 'PSChildName', 'PSDrive', 'PSProvider') -contains $pr.Name) { continue }
            $percorso = EstraiPercorsoEseguibile $pr.Value
            $firmatario = NomeFirmatario $percorso
            if (EMicrosoft $firmatario) { continue }
            $trovati += [pscustomobject]@{
                Tipo        = 'Avvio automatico'
                Id          = "avvioreg:$k\$($pr.Name)"
                Nome        = $pr.Name
                ChiaveReg   = $k
                ValoreReg   = $pr.Value
                Percorso    = $percorso
                Firmatario  = $firmatario
                Spiegazione = CercaNoto $pr.Name
                Processo    = $null
            }
        }
    }
    foreach ($cart in @("$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup")) {
        foreach ($f in (Get-ChildItem -LiteralPath $cart -File -ErrorAction SilentlyContinue)) {
            $trovati += [pscustomobject]@{
                Tipo        = 'Avvio automatico'
                Id          = "avviofile:$($f.FullName)"
                Nome        = $f.Name
                PercorsoFile = $f.FullName
                Percorso    = $null
                Firmatario  = $null
                Spiegazione = CercaNoto $f.Name
                Processo    = $null
            }
        }
    }
    return $trovati
}

# =====================================================================
#   AZIONI  -  sempre: backup dell'originale PRIMA di toccare nulla
# =====================================================================

# Win32_Service.StartMode usa parole diverse da quelle accettate da
# Set-Service -StartupType: vanno tradotte, altrimenti il ripristino
# fallirebbe con un errore invece di tornare allo stato di prima.
function TraduciStartMode($wmiValue) {
    switch ($wmiValue) {
        'Auto'     { return 'Automatic' }
        'Manual'   { return 'Manual' }
        'Disabled' { return 'Disabled' }
        default    { return 'Manual' }
    }
}

function Alleggerisci($voce) {
    switch ($voce.Tipo) {
        'Servizio' {
            $wmi = Get-CimInstance Win32_Service -Filter "Name='$($voce.NomeInterno)'"
            RicordaOriginale $voce.Id @{ tipo = 'servizio'; nome = $voce.NomeInterno; avvioOriginale = (TraduciStartMode $wmi.StartMode) }
            try {
                Set-Service -Name $voce.NomeInterno -StartupType Manual -ErrorAction Stop
                return $true
            } catch { return $false }
        }
        'Attivita pianificata' {
            RicordaOriginale $voce.Id @{ tipo = 'attivita'; taskPath = $voce.TaskPath; taskName = $voce.Nome }
            try {
                Disable-ScheduledTask -TaskName $voce.Nome -TaskPath $voce.TaskPath -ErrorAction Stop | Out-Null
                return $true
            } catch { return $false }
        }
        'Avvio automatico' {
            if ($voce.PercorsoFile) {
                RicordaOriginale $voce.Id @{ tipo = 'avviofile'; percorsoOriginale = $voce.PercorsoFile }
                try {
                    $cartellaDisattivati = Join-Path $script:cartellaZavorra 'Disattivati'
                    if (-not (Test-Path -LiteralPath $cartellaDisattivati)) { New-Item -ItemType Directory -Path $cartellaDisattivati -Force | Out-Null }
                    $dest = Join-Path $cartellaDisattivati (Split-Path $voce.PercorsoFile -Leaf)
                    Move-Item -LiteralPath $voce.PercorsoFile -Destination $dest -Force -ErrorAction Stop
                    return $true
                } catch { return $false }
            } else {
                RicordaOriginale $voce.Id @{ tipo = 'avvioreg'; chiave = $voce.ChiaveReg; nome = $voce.Nome; valore = [string]$voce.ValoreReg }
                try {
                    Remove-ItemProperty -Path $voce.ChiaveReg -Name $voce.Nome -ErrorAction Stop
                    return $true
                } catch { return $false }
            }
        }
    }
    return $false
}

function RipristinaTutto {
    if ($backup.Count -eq 0) {
        Write-Host "  Nessuna modifica registrata: non c'e' nulla da ripristinare." -ForegroundColor Gray
        return
    }
    $riusciti = 0
    $falliti = 0
    $nonRiusciti = [ordered]@{}
    foreach ($id in @($backup.Keys)) {
        $s = $backup[$id]
        try {
            switch ($s.tipo) {
                'servizio' {
                    if (-not (Get-Service -Name $s.nome -ErrorAction SilentlyContinue)) {
                        Write-Host "  [..] Servizio non piu' presente sul PC: $($s.nome)" -ForegroundColor Gray
                        break
                    }
                    Set-Service -Name $s.nome -StartupType $s.avvioOriginale -ErrorAction Stop
                    Write-Host "  [OK] Servizio ripristinato: $($s.nome) -> $($s.avvioOriginale)" -ForegroundColor Green
                }
                'attivita' {
                    if (-not (Get-ScheduledTask -TaskName $s.taskName -TaskPath $s.taskPath -ErrorAction SilentlyContinue)) {
                        Write-Host "  [..] Attivita' non piu' presente sul PC: $($s.taskName)" -ForegroundColor Gray
                        break
                    }
                    Enable-ScheduledTask -TaskName $s.taskName -TaskPath $s.taskPath -ErrorAction Stop | Out-Null
                    Write-Host "  [OK] Attivita' riattivata: $($s.taskName)" -ForegroundColor Green
                }
                'avvioreg' {
                    Set-ItemProperty -Path $s.chiave -Name $s.nome -Value $s.valore -ErrorAction Stop
                    Write-Host "  [OK] Voce di avvio ripristinata: $($s.nome)" -ForegroundColor Green
                }
                'avviofile' {
                    $nomeFile = Split-Path $s.percorsoOriginale -Leaf
                    $attuale = Join-Path (Join-Path $script:cartellaZavorra 'Disattivati') $nomeFile
                    if (Test-Path -LiteralPath $attuale) {
                        Move-Item -LiteralPath $attuale -Destination $s.percorsoOriginale -Force -ErrorAction Stop
                        Write-Host "  [OK] File di avvio ripristinato: $nomeFile" -ForegroundColor Green
                    } elseif (Test-Path -LiteralPath $s.percorsoOriginale) {
                        Write-Host "  [OK] File di avvio gia' al suo posto: $nomeFile" -ForegroundColor Green
                    } else {
                        throw "file non trovato tra quelli messi da parte"
                    }
                }
            }
            $riusciti++
        } catch {
            Write-Host "  [XX] Non sono riuscito a ripristinare $id : $($_.Exception.Message)" -ForegroundColor Red
            $falliti++
            $nonRiusciti[$id] = $s
        }
    }
    # Solo cio' che e' tornato a posto esce dal backup: il resto si puo' ritentare.
    $script:backup = $nonRiusciti
    if ($nonRiusciti.Count -gt 0) { SalvaBackup }
    elseif (Test-Path -LiteralPath $fileBackup) { Remove-Item -LiteralPath $fileBackup -Force -ErrorAction SilentlyContinue }
    Write-Host ""
    Write-Host "  Ripristinate $riusciti voci." -ForegroundColor White
    if ($falliti -gt 0) { Write-Host "  $falliti non ripristinate (vedi sopra): restano registrate, puoi riprovare." -ForegroundColor Yellow }
}

# =====================================================================
#   MENU
# =====================================================================

Insegna
Write-Host "  Trova cosa parte da solo sul tuo PC e pesa senza motivo." -ForegroundColor Gray
Write-Host ""
if (-not $admin) {
    Write-Host "  ATTENZIONE: non stai eseguendo come amministratore." -ForegroundColor Yellow
    Write-Host "  Puoi vedere l'elenco, ma non spegnere o riaccendere nulla." -ForegroundColor Yellow
    Write-Host "  Per farlo, chiudi e avvia ZAVORRA.bat" -ForegroundColor Yellow
    Write-Host ""
}
Write-Host "     [1]  Scansiona e alleggerisci" -ForegroundColor Green
Write-Host "          Mostra tutto cio' che parte da solo, non firmato Microsoft," -ForegroundColor DarkGray
Write-Host "          e ti lascia scegliere cosa spegnere. Sempre reversibile." -ForegroundColor DarkGray
Write-Host ""
Write-Host "     [2]  Ripristina tutto" -ForegroundColor Cyan
Write-Host "          Riaccende tutto cio' che Zavorra ha spento finora." -ForegroundColor DarkGray
Write-Host ""
Write-Host "     [0]  Esci" -ForegroundColor DarkGray
Write-Host ""
$scelta = Read-Host "  Scrivi 1, 2 o 0 e premi INVIO"

if ($scelta -eq '2') {
    Titolo "Ripristino"
    if (-not $admin) {
        Write-Host "  Serve l'amministratore per ripristinare. Chiudi e avvia ZAVORRA.bat" -ForegroundColor Yellow
    } else {
        RipristinaTutto
    }
    Write-Host ""
    Read-Host "Premi INVIO per chiudere..."
    exit
}
if ($scelta -ne '1') { exit }

Titolo "Scansione in corso..."
$tutti = @()
$tutti += ScansionaServizi
$tutti += ScansionaAttivita
$tutti += ScansionaAvvio

if ($tutti.Count -eq 0) {
    Write-Host ""
    Write-Host "  Non ho trovato nulla di terze parti che parte da solo all'avvio." -ForegroundColor Green
    Write-Host "  Il PC e' gia' leggero da questo punto di vista." -ForegroundColor Green
    Write-Host ""
    Read-Host "Premi INVIO per chiudere..."
    exit
}

Titolo "Trovate $($tutti.Count) voci che partono da sole (non Microsoft)"
Write-Host ""
$i = 0
foreach ($v in $tutti) {
    $i++
    Write-Host "  [$i] " -NoNewline -ForegroundColor White
    Write-Host "$($v.Nome)" -ForegroundColor Yellow
    Write-Host "       tipo: $($v.Tipo)" -ForegroundColor DarkGray
    if ($v.Firmatario) { Write-Host "       firmato da: $($v.Firmatario)" -ForegroundColor DarkGray }
    elseif ($v.Percorso -and (Test-Path -LiteralPath $v.Percorso -ErrorAction SilentlyContinue)) { Write-Host "       NON firmato digitalmente" -ForegroundColor DarkGray }
    elseif ($v.Percorso) { Write-Host "       il file a cui punta non esiste piu' (probabilmente gia' rimosso)" -ForegroundColor DarkGray }
    if ($v.Spiegazione) { Write-Host "       cosa e': $($v.Spiegazione)" -ForegroundColor Gray }
    if (EProtezione $v.Nome $v.Percorso) { Write-Host "       ATTENZIONE: sembra un programma di protezione, spegnilo solo se sai cosa fa." -ForegroundColor Yellow }
    if ($v.Tipo -eq 'Servizio') { Write-Host "       $(DescriviCosto $v.Processo)" -ForegroundColor Gray }
    Write-Host ""
}

Write-Host ("-" * 74) -ForegroundColor DarkGray
Write-Host "  Nessuna di queste e' firmata da Microsoft: quella parte resta sempre" -ForegroundColor Gray
Write-Host "  intoccata. Tutto quello che spegni qui puoi riaccenderlo quando vuoi" -ForegroundColor Gray
Write-Host "  con l'opzione [2] Ripristina tutto." -ForegroundColor Gray
Write-Host ""

if (-not $admin) {
    Write-Host "  Sei senza permessi di amministratore: puoi solo guardare l'elenco." -ForegroundColor Yellow
    Write-Host "  Per spegnere qualcosa, chiudi e avvia ZAVORRA.bat" -ForegroundColor Yellow
    Write-Host ""
    Read-Host "Premi INVIO per chiudere..."
    exit
}

$vuoiOsservare = Read-Host "  Vuoi osservarli per un minuto prima di decidere? Vedi quanto pesano davvero, non solo se partono da soli (S/N)"
if ($vuoiOsservare -match '^\s*[SsYy]') {
    OsservaConsumo $tutti 60 3
}

$risposta = Read-Host "  Quali numeri vuoi spegnere? (es: 1 3 5, oppure INVIO per nessuno)"
if (-not $risposta -or $risposta.Trim() -eq '') {
    Write-Host ""
    Write-Host "  Nessuna modifica fatta." -ForegroundColor Gray
    Read-Host "Premi INVIO per chiudere..."
    exit
}

$numeri = $risposta -split '[\s,]+' | Where-Object { $_ -match '^\d+$' } | ForEach-Object { [int]$_ }
Write-Host ""
$spenti = 0
$falliti = 0
foreach ($n in $numeri) {
    if ($n -lt 1 -or $n -gt $tutti.Count) { Write-Host "  [!!] Numero $n non valido, saltato." -ForegroundColor Yellow; continue }
    $voce = $tutti[$n - 1]
    if (Alleggerisci $voce) {
        Write-Host "  [OK] Non partira' piu' da solo dal prossimo avvio: $($voce.Nome)" -ForegroundColor Green
        $spenti++
    } else {
        Write-Host "  [XX] Non sono riuscito a spegnere: $($voce.Nome)" -ForegroundColor Red
        $falliti++
    }
}

Write-Host ""
if ($spenti -gt 0) {
    $p = "voci alleggerite"; if ($spenti -eq 1) { $p = "voce alleggerita" }
    $righeBox = @("$spenti $p", "Per riaccendere tutto: riapri Zavorra e scegli [2] Ripristina tutto.")
    if ($falliti -gt 0) { $righeBox += "$falliti non riuscite (vedi sopra)." }
    Riquadro $righeBox 'Yellow'
} else {
    Write-Host "  Nessuna modifica riuscita." -ForegroundColor Gray
}
Write-Host ""
Read-Host "Premi INVIO per chiudere..."
