# Script para actualizar Windows, guardar servicios y reiniciar
# Autor: OpenHands
# Fecha: 2025-08-07
# Requisitos: PowerShell 5.1 o superior, VMware PowerCLI

# Parámetros
param(
    [Parameter(Mandatory=$true)]
    [string]$vCenterServer,
    
    [Parameter(Mandatory=$true)]
    [string]$vCenterUsername,
    
    [Parameter(Mandatory=$true)]
    [string]$vCenterPassword,
    
    [Parameter(Mandatory=$true)]
    [string]$VMName,
    
    [Parameter(Mandatory=$false)]
    [string]$SnapshotName = "Pre-Windows-Update-$(Get-Date -Format 'yyyy-MM-dd-HHmm')",
    
    [Parameter(Mandatory=$false)]
    [string]$ServicesLogPath = "C:\Windows\Temp\ServiciosAntes.txt"
)

# Función para escribir logs
function Write-Log {
    param (
        [string]$Message,
        [string]$LogPath = "C:\Windows\Temp\WindowsUpdate.log"
    )
    
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    "$timestamp - $Message" | Out-File -FilePath $LogPath -Append
    Write-Host "$timestamp - $Message"
}

# Inicio del script
Write-Log "Iniciando script de actualización de Windows"

# Verificar si PowerCLI está instalado
try {
    $moduleName = "VMware.PowerCLI"
    if (-not (Get-Module -ListAvailable -Name $moduleName)) {
        Write-Log "Instalando módulo VMware PowerCLI..."
        Install-Module -Name $moduleName -Scope CurrentUser -Force -AllowClobber
    }
    Import-Module $moduleName -ErrorAction Stop
    Write-Log "Módulo VMware PowerCLI cargado correctamente"
} catch {
    Write-Log "Error al cargar VMware PowerCLI: $_"
    Write-Log "Continuando sin tomar snapshot. Por favor instale VMware PowerCLI manualmente."
}

# Tomar snapshot de la VM
try {
    Write-Log "Conectando a vCenter Server: $vCenterServer"
    Connect-VIServer -Server $vCenterServer -User $vCenterUsername -Password $vCenterPassword -ErrorAction Stop
    
    Write-Log "Tomando snapshot de la VM: $VMName"
    New-Snapshot -VM $VMName -Name $SnapshotName -Description "Snapshot automático antes de Windows Update" -ErrorAction Stop
    
    Write-Log "Snapshot creado correctamente: $SnapshotName"
    Disconnect-VIServer -Server $vCenterServer -Confirm:$false
} catch {
    Write-Log "Error al tomar snapshot: $_"
    Write-Log "Continuando con el proceso de actualización sin snapshot"
}

# Guardar lista de servicios en ejecución
try {
    Write-Log "Guardando lista de servicios en: $ServicesLogPath"
    Get-Service | Where-Object {$_.Status -eq "Running"} | 
        Select-Object Name, DisplayName, Status | 
        Format-Table -AutoSize | 
        Out-File -FilePath $ServicesLogPath -Encoding UTF8
    Write-Log "Lista de servicios guardada correctamente"
} catch {
    Write-Log "Error al guardar lista de servicios: $_"
}

# Instalar módulo PSWindowsUpdate si no está instalado
try {
    if (-not (Get-Module -ListAvailable -Name PSWindowsUpdate)) {
        Write-Log "Instalando módulo PSWindowsUpdate..."
        Install-Module -Name PSWindowsUpdate -Force -Confirm:$false
    }
    Import-Module PSWindowsUpdate -ErrorAction Stop
    Write-Log "Módulo PSWindowsUpdate cargado correctamente"
} catch {
    Write-Log "Error al cargar PSWindowsUpdate: $_"
    exit 1
}

# Buscar actualizaciones de Windows
try {
    Write-Log "Buscando actualizaciones de Windows..."
    $updates = Get-WindowsUpdate
    
    if ($updates.Count -eq 0) {
        Write-Log "No hay actualizaciones pendientes"
    } else {
        Write-Log "Se encontraron $($updates.Count) actualizaciones pendientes"
        
        # Instalar todas las actualizaciones
        Write-Log "Instalando actualizaciones..."
        Install-WindowsUpdate -AcceptAll -AutoReboot:$false -Verbose | Out-File "C:\Windows\Temp\WindowsUpdateInstall.log" -Append
        
        Write-Log "Actualizaciones instaladas correctamente"
        
        # Programar reinicio
        Write-Log "Programando reinicio del servidor en 1 minuto..."
        $shutdownTime = (Get-Date).AddMinutes(1)
        $shutdownCommand = "shutdown /r /t 60 /c 'Reinicio programado después de instalar actualizaciones de Windows'"
        Invoke-Expression $shutdownCommand
        
        Write-Log "Script completado. El servidor se reiniciará en 1 minuto."
    }
} catch {
    Write-Log "Error durante la actualización de Windows: $_"
}