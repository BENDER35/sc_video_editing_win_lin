<#
.SYNOPSIS
    Instalador interactivo de programas de edición de vídeo recomendados para Windows.
.DESCRIPTION
    Instala lanzadores oficiales con winget y abre las URL de
    instalacion de programas. Los programas de codigo abierto se ofrecen
    mediante enlaces oficiales. Sin cracks, sin claves, sin fuentes pirata.
    Es compatible con Windows PowerShell 5.1 y PowerShell 7+.
    En modo -DryRun funciona tambien en Linux/macOS para poder probarlo.
.EXAMPLE
    .\install_video_editing.ps1 -List -Lang es
.EXAMPLE
    .\install_video_editing.ps1 -Install kdenlive,shotcut,handbrake -Lang es
.EXAMPLE
    .\install_video_editing.ps1 -All -DryRun -Yes -Lang en
#>
[CmdletBinding()]
param(
    [string[]]$Install,
    [switch]$List,
    [switch]$All,
    [switch]$DryRun,
    [switch]$Yes,
    [ValidateSet('es', 'en', 'ast')][string]$Lang = 'es',
    [string]$LogPath,
    [switch]$Check,
    [switch]$Version,
    [switch]$Help
)

$ErrorActionPreference = 'Stop'
$ScriptVersion = '1.0.0'
$IsWindowsOS = $env:OS -eq 'Windows_NT' -or [System.Runtime.InteropServices.RuntimeInformation]::IsOSPlatform([System.Runtime.InteropServices.OSPlatform]::Windows)
if ([string]::IsNullOrWhiteSpace($LogPath)) {
    $LogPath = Join-Path ([System.IO.Path]::GetTempPath()) 'video_editing_installer_windows.log'
}

# ---------------------------------------------------------------------------
# Textos en espanol / ingles / asturiano (bable)
# ---------------------------------------------------------------------------
$T = @{
    es = @{
        title = "Instalador de programas de edición de vídeo recomendados para Windows v$ScriptVersion"
        legal = "Solo fuentes legales: winget, tiendas oficiales y proyectos de codigo abierto. Sin cracks ni claves."
        usage = "Uso:
  .\\install_video_editing.ps1 -List [-Lang es|en|ast]
  .\\install_video_editing.ps1 -Check
  .\\install_video_editing.ps1 -Install kdenlive,shotcut,handbrake [-DryRun] [-Yes]
  .\\install_video_editing.ps1 -All [-DryRun] [-Yes]
  .\\install_video_editing.ps1 -Help"
        list = "Catalogo de programas disponibles:"
        hdrId = "ID"; hdrName = "NOMBRE"; hdrKind = "TIPO"; hdrNote = "NOTA"
        kindSteam = "Enlace oficial"; kindLauncher = "Lanzador winget"; kindLink = "Web oficial"
        detected = "Entorno detectado:"
        os = "Sistema"; winget = "winget disponible"; steam = "Lanzadores disponibles"; dry = "Simulacion"
        dryRun = "MODO SIMULACION (-DryRun): no se hara ningun cambio."
        plan = "Plan de instalacion:"
        confirm = "Continuar? [s/N] "
        cancel = "Operacion cancelada. No se ha instalado nada."
        installWinget = "Instalar con winget: {0}"
        installSteam = "Abrir el enlace oficial de {0} ({1})"
        openLink = "Abrir enlace oficial: {0}"
        steamMissing = "No se pudo abrir el enlace oficial de {0}"
        wingetMissing = "winget no esta disponible. Instala 'App Installer' desde Microsoft Store e inténtalo de nuevo."
        winOnly = "Esta accion requiere Windows; ejecuta -List o -DryRun para ver el catalogo."
        checkTitle = "Comprobacion del entorno"
        done = "Proceso terminado. Registro: {0}"
        unknown = "ID desconocido: {0} (usa -List para ver los IDs validos)"
        noAction = "No has indicado ninguna accion. Usa -Help."
        error = "Error: {0}"; errorLabel = "Error"
        yesFlag = "Confirmacion automatica activada (-Yes)."
        langFlag = "Idioma: {0}"
        bye = "¡A crear!"
        warning = "AVISO"
        ok = "OK"
        help = "Escribe get-help .\install_video_editing.ps1 -Detailed para ver todos los parametros."
    }
    en = @{
        title = "Recommended video editing installer for Windows v$ScriptVersion"
        legal = "Legal sources only: winget, official stores and open-source projects. No cracks or keys."
        usage = "Usage:
  .\\install_video_editing.ps1 -List [-Lang es|en|ast]
  .\\install_video_editing.ps1 -Check
  .\\install_video_editing.ps1 -Install kdenlive,shotcut,handbrake [-DryRun] [-Yes]
  .\\install_video_editing.ps1 -All [-DryRun] [-Yes]
  .\\install_video_editing.ps1 -Help"
        list = "Available program catalog:"
        hdrId = "ID"; hdrName = "NAME"; hdrKind = "TYPE"; hdrNote = "NOTE"
        kindSteam = "Official link"; kindLauncher = "winget launcher"; kindLink = "Official site"
        detected = "Detected environment:"
        os = "OS"; winget = "winget available"; steam = "Launchers available"; dry = "Simulation"
        dryRun = "DRY RUN (-DryRun): no changes will be made."
        plan = "Installation plan:"
        confirm = "Continue? [y/N] "
        cancel = "Cancelled. Nothing was installed."
        installWinget = "Install with winget: {0}"
        installSteam = "Open the official link for {0} ({1})"
        openLink = "Open official link: {0}"
        steamMissing = "Could not open the official link for {0}"
        wingetMissing = "winget is not available. Install 'App Installer' from the Microsoft Store and try again."
        winOnly = "This action requires Windows; use -List or -DryRun to see the catalog."
        checkTitle = "Environment check"
        done = "Finished. Log file: {0}"
        unknown = "Unknown ID: {0} (use -List to see valid IDs)"
        noAction = "No action requested. Use -Help."
        error = "Error: {0}"; errorLabel = "Error"
        yesFlag = "Automatic confirmation enabled (-Yes)."
        langFlag = "Language: {0}"
        bye = "Have fun!"
        warning = "WARNING"
        ok = "OK"
        help = "Type get-help .\install_video_editing.ps1 -Detailed for all parameters."
    }
    ast = @{
        title = "Instalador de programes d'edición de videu recomendados pa Windows v$ScriptVersion"
        legal = "Namás fontes llexítimes: winget, tiendes oficiales y proyeutos de códigu abiertu. Nun s'usen cracks nin claves."
        usage = "Usu:
  .\\install_video_editing.ps1 -List [-Lang es|en|ast]
  .\\install_video_editing.ps1 -Check
  .\\install_video_editing.ps1 -Install kdenlive,shotcut,handbrake [-DryRun] [-Yes]
  .\\install_video_editing.ps1 -All [-DryRun] [-Yes]
  .\\install_video_editing.ps1 -Help"
        list = "Catálogu de programes disponibles:"
        hdrId = "ID"; hdrName = "NOME"; hdrKind = "TIPU"; hdrNote = "NOTA"
        kindSteam = "Enllaz oficial"; kindLauncher = "Lanzador winget"; kindLink = "Web oficial"
        detected = "Entornu detectáu:"
        os = "Sistema"; winget = "winget disponible"; steam = "Lanzadores disponibles"; dry = "Simulación"
        dryRun = "MODO SIMULACIÓN (-DryRun): nun se van facer cambeos."
        plan = "Plan d'instalación:"
        confirm = "¿Siguir? [s/N] "
        cancel = "Operación cancelada. Nun s'instaló nada."
        installWinget = "Instalar con winget: {0}"
        installSteam = "Abrir l'enllaz oficial de {0} ({1})"
        openLink = "Abrir enllaz oficial: {0}"
        steamMissing = "Nun se pudo abrir l'enllaz oficial de {0}"
        wingetMissing = "winget nun tá disponible. Instala 'App Installer' dende Microsoft Store y vuelve a intentar."
        winOnly = "Esta aición rique Windows; usa -List o -DryRun pa ver el catálogu."
        checkTitle = "Comprobación del entornu"
        done = "Procesu termináu. Rexistru: {0}"
        unknown = "ID desconocíu: {0} (usa -List pa ver los IDs válidos)"
        noAction = "Nun indicasti nenguna aición. Usa -Help."
        error = "Error: {0}"; errorLabel = "Error"
        yesFlag = "Confirmación automática activada (-Yes)."
        langFlag = "Idioma: {0}"
        bye = "¡A crear!"
        warning = "AVISU"
        ok = "OK"
        help = "Escribe get-help .\install_video_editing.ps1 -Detailed pa ver tolos parámetros."
    }
}

function L([string]$key) {
    if ($T.ContainsKey($Lang) -and $T[$Lang].ContainsKey($key)) { return $T[$Lang][$key] }
    if ($T['es'].ContainsKey($key)) { return $T['es'][$key] }
    return $key
}

function Say([string]$text) { Write-Host $text }
function Log-Line([string]$text) {
    $line = '[{0}] {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $text
    Add-Content -LiteralPath $LogPath -Value $line -ErrorAction SilentlyContinue
}
function Say-Log([string]$text) { Say $text; Log-Line $text }
function Warn([string]$text) {
    $line = '{0}: {1}' -f (L 'warning'), $text
    Say $line
    Log-Line $line
    $script:Warnings++
}

# Id | Nombre | Tipo | SteamApp | WingetId | URL | Nota
$Catalog = @(
    [pscustomobject]@{ Id='kdenlive'; Name='Kdenlive'; Kind='link'; SteamApp=''; WingetId=''; Url='https://kdenlive.org/'; Note='Edición de vídeo, libre' }
    [pscustomobject]@{ Id='shotcut'; Name='Shotcut'; Kind='link'; SteamApp=''; WingetId=''; Url='https://shotcut.org/'; Note='Edición de vídeo, libre (Flatpak)' }
    [pscustomobject]@{ Id='handbrake'; Name='HandBrake'; Kind='link'; SteamApp=''; WingetId=''; Url='https://handbrake.fr/'; Note='Conversión de vídeo, libre' }
    [pscustomobject]@{ Id='winget'; Name='App Installer (winget)'; Kind='launcher'; SteamApp=''; WingetId='Microsoft.AppInstaller'; Url='https://learn.microsoft.com/windows/package-manager/'; Note='Gestor de paquetes de Windows' }
    [pscustomobject]@{ Id='store'; Name='Microsoft Store'; Kind='launcher'; SteamApp=''; WingetId='Microsoft.WindowsStore'; Url='https://apps.microsoft.com/'; Note='Tienda oficial de aplicaciones' }
)

$Warnings = 0
$WingetPath = $null
$SteamFound = $false

function Test-Tool([string]$name) { return [bool](Get-Command $name -ErrorAction SilentlyContinue) }

function Detect-Environment {
    $script:WingetPath = Get-Command winget -ErrorAction SilentlyContinue
    $script:SteamFound = $false
    if ($IsWindowsOS) {
        $steamRoots = @()
        if ($env:ProgramFiles) { $steamRoots += Join-Path $env:ProgramFiles 'Steam' }
        if (${env:ProgramFiles(x86)}) { $steamRoots += Join-Path ${env:ProgramFiles(x86)} 'Steam' }
        if ($env:LOCALAPPDATA) { $steamRoots += Join-Path $env:LOCALAPPDATA 'Programs\Steam' }
        foreach ($root in $steamRoots) {
            if (Test-Path (Join-Path $root 'steam.exe')) {
                $script:SteamFound = $true
                break
            }
        }
    }
}

function Show-Environment {
    Say (L 'detected')
    Say '----------------------------------------'
    Say ('{0}: {1}' -f (L 'os'), $(if ($IsWindowsOS) { 'Windows' } else { [System.Runtime.InteropServices.RuntimeInformation]::OSDescription }))
    Say ('{0}: {1}' -f (L 'winget'), $(if ($script:WingetPath) { (L 'ok') } else { 'NO' }))
    Say ('{0}: {1}' -f (L 'dry'), $(if ($DryRun) { 'YES' } else { 'NO' }))
    Say ("log: $LogPath")
    Say '----------------------------------------'
}

function Show-Catalog {
    $kindKey = @{ steam='kindSteam'; launcher='kindLauncher'; link='kindLink' }
    $rows = foreach ($g in $Catalog) {
        [pscustomobject]@{
            (L 'hdrId') = $g.Id
            (L 'hdrName') = $g.Name
            (L 'hdrKind') = L $kindKey[$g.Kind]
            (L 'hdrNote') = $g.Note
        }
    }
    $rows | Format-Table -AutoSize | Out-String | Write-Host
}

function Show-Usage {
    Say (L 'title')
    Say (L 'legal')
    Say ''
    Say (L 'usage')
}

function Confirm-Action {
    if ($Yes -or $DryRun) { return $true }
    $answer = Read-Host (L 'confirm')
    return ($answer -match '^(s|si|y|yes)$')
}

function Install-WithWinget([string]$packageId, [string]$name) {
    $label = (L 'installWinget') -f $packageId
    Say "  - $label"
    if ($DryRun) { Write-Host "  `$ winget install --id $packageId --exact --accept-source-agreements --accept-package-agreements"; return }
    if (-not $script:WingetPath) { Warn (L 'wingetMissing'); return }
    try {
        & winget install --id $packageId --exact --accept-source-agreements --accept-package-agreements
        if ($LASTEXITCODE -ne 0) { throw "winget devolvio el codigo $LASTEXITCODE" }
        Log-Line "installed winget package: $packageId"
    } catch {
        Warn ("{0}: {1}" -f $name, $_.Exception.Message)
    }
}

function Install-SteamApp([string]$appId, [string]$name) {
    $label = (L 'installSteam') -f $appId, $name
    Say "  - $label"
    if ($DryRun) { Write-Host "  `$ steam://install/$appId"; return }
    if (-not $IsWindowsOS) { Warn (L 'winOnly'); return }
    if (-not $script:SteamFound) { Warn ((L 'steamMissing') -f $name); return }
    try {
        Start-Process "steam://install/$appId"
        Log-Line "opened official link for $appId"
    } catch {
        Warn ("{0}: {1}" -f $name, $_.Exception.Message)
    }
}

function Open-OfficialLink([string]$url, [string]$name) {
    Say ('  - {0}' -f ((L 'openLink') -f $url))
    if ($DryRun) { return }
    if (-not $IsWindowsOS) { Warn (L 'winOnly'); return }
    try {
        Start-Process $url
        Log-Line "opened official link for $name"
    } catch {
        Warn ("{0}: {1}" -f $name, $_.Exception.Message)
    }
}

function Install-One([string]$id) {
    $program = $Catalog | Where-Object { $_.Id -ieq $id } | Select-Object -First 1
    if (-not $program) { throw ((L 'unknown') -f $id) }
    switch ($program.Kind) {
        'steam'   { Install-SteamApp $program.SteamApp $program.Name }
        'launcher'{ Install-WithWinget $program.WingetId $program.Name }
        'link'    { Open-OfficialLink $program.Url $program.Name }
    }
    Log-Line ("processed: {0} ({1})" -f $program.Id, $program.Kind)
}

function Main {
    try { [void](New-Item -ItemType File -Path $LogPath -Force -ErrorAction Stop) } catch { }

    if ($Version) { Say $ScriptVersion; return }
    if ($Help) { Show-Usage; Say (L 'help'); return }
    if ($List) { Show-Catalog; return }

    Detect-Environment
    Say ('=== {0} ===' -f (L 'title'))
    Say (L 'legal')
    Say ((L 'langFlag') -f $Lang)

    if ($Check) { Say ''; Show-Environment; return }

    if (-not $Install -and -not $All) { Say (L 'noAction'); Show-Usage; exit 2 }

    $targets = @()
    if ($All) {
        $targets = @($Catalog | ForEach-Object { $_.Id })
    } else {
        foreach ($raw in $Install) {
            foreach ($piece in ($raw -split ',')) {
                $trimmed = $piece.Trim()
                if ([string]::IsNullOrWhiteSpace($trimmed)) { continue }
                $targets += $trimmed
            }
        }
    }
    if ($targets.Count -eq 0) { Say (L 'noAction'); exit 2 }
    foreach ($id in $targets) {
        if (-not ($Catalog | Where-Object { $_.Id -ieq $id })) { throw ((L 'unknown') -f $id) }
    }

    if ($DryRun) { Say ''; Say (L 'dryRun') }
    if ($Yes) { Say (L 'yesFlag') }
    Say ''
    Say (L 'plan')
    Say '----------------------------------------'
    foreach ($id in $targets) { Say "  * $id" }
    Say '----------------------------------------'
    Show-Environment

    if (-not (Confirm-Action)) { Say (L 'cancel'); return }

    foreach ($id in $targets) { Install-One $id }

    Say ''
    Say ((L 'done') -f $LogPath)
    if ($Warnings -gt 0) { Say ('{0}: {1}' -f (L 'warning'), $Warnings) }
    Say (L 'bye')
    Log-Line ("finished with {0} warning(s)" -f $Warnings)
}

try {
    Main
} catch {
    $msg = '[{0}] {1}' -f (L 'errorLabel'), $_.Exception.Message
    Say $msg
    Log-Line $msg
    exit 1
}
