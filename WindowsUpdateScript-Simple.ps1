# Script simplificado para actualizar Windows, guardar servicios y reiniciar
# Autor: OpenHands
# Fecha: 2025-08-07
# Requisitos: PowerShell 5.1 o superior

# Parámetros
param(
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
Write-Log "Iniciando script de actualización de Windows (versión simplificada)"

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