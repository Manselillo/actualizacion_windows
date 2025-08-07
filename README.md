# Script de Actualización de Windows

Este script de PowerShell automatiza el proceso de actualización de Windows en servidores, con las siguientes funcionalidades:

1. Toma una snapshot de la VM a través de VMware vSphere
2. Guarda una lista de los servicios en ejecución antes de la actualización
3. Instala todas las actualizaciones de Windows pendientes
4. Reinicia el servidor automáticamente después de completar las actualizaciones

## Requisitos

- Windows 10 o Windows Server 2016 o superior
- PowerShell 5.1 o superior
- Permisos de administrador
- Para la funcionalidad de snapshot:
  - VMware PowerCLI instalado
  - Credenciales de vCenter con permisos adecuados

## Instalación

1. Descargue el archivo `WindowsUpdateScript.ps1`
2. Abra PowerShell como administrador
3. Navegue hasta la ubicación del script

## Uso

```powershell
.\WindowsUpdateScript.ps1 -vCenterServer "vcenter.ejemplo.com" -vCenterUsername "usuario" -vCenterPassword "contraseña" -VMName "NombreDeVM"
```

### Parámetros

| Parámetro | Descripción | Obligatorio |
|-----------|-------------|------------|
| vCenterServer | Dirección del servidor vCenter | Sí |
| vCenterUsername | Nombre de usuario para vCenter | Sí |
| vCenterPassword | Contraseña para vCenter | Sí |
| VMName | Nombre de la máquina virtual | Sí |
| SnapshotName | Nombre personalizado para la snapshot (por defecto incluye fecha/hora) | No |
| ServicesLogPath | Ruta donde guardar el archivo de servicios (por defecto: C:\Windows\Temp\ServiciosAntes.txt) | No |

## Archivos de registro

El script genera los siguientes archivos de registro:

- `C:\Windows\Temp\WindowsUpdate.log` - Registro general del script
- `C:\Windows\Temp\WindowsUpdateInstall.log` - Detalles de la instalación de actualizaciones
- `C:\Windows\Temp\ServiciosAntes.txt` - Lista de servicios en ejecución antes de la actualización

## Notas

- Si el módulo VMware PowerCLI no está instalado, el script continuará sin tomar la snapshot
- Si no hay actualizaciones pendientes, el servidor no se reiniciará
- El reinicio está programado para 1 minuto después de completar las actualizaciones