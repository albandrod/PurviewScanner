<#
.SYNOPSIS
  Script para ejecutar desde Control-M que comprueba el estado del
  Purview Information Protection Scanner en el servidor local y, si
  está en Idle (sin escaneo en curso), lanza un Start-AIPScan.

.NOTES
  - Debe ejecutarse con la misma cuenta de servicio del scanner
    (por ejemplo: DOM\app-purviewtask) o con una cuenta con permisos equivalentes.
  - Pensado para ejecutarse en cada nodo escáner.
  - Códigos de salida:
      0 = OK (scanner ya estaba en marcha o se ha lanzado correctamente)
      1 = Error al obtener estado del scanner
      2 = Servicio del scanner no existe o no accesible
      3 = No se ha podido arrancar el servicio del scanner
      4 = Error al lanzar Start-AIPScan
#>

param(
    [string]$LogPath = "C:\Purview\Scripts\PurviewstartScanner.log"
)

# =======================
# Función de logging
# =======================
function Write-Log {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Message,
        [ValidateSet("INFO","WARN","ERROR")]
        [string]$Level = "INFO"
    )

    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $line = "$timestamp [$Level] $Message"

    # Sacar por pantalla (útil para Control-M)
    Write-Output $line

    # Registrar en fichero
    try {
        $logDir = Split-Path -Path $LogPath -Parent
        if (-not (Test-Path $logDir)) {
            New-Item -Path $logDir -ItemType Directory -Force | Out-Null
        }
        Add-Content -Path $LogPath -Value $line
    } catch {
        # Si falla el log a fichero, al menos dejamos el mensaje en salida estándar
        Write-Warning "No se ha podido escribir en el log: $($_.Exception.Message)"
    }
}

# =======================
# 1. Comprobar servicio
# =======================
$serviceName = "Microsoft Purview Information Protection Scanner"

Write-Log "Comprobando existencia del servicio '$serviceName'..."

$svc = Get-Service -Name $serviceName -ErrorAction SilentlyContinue

if (-not $svc) {
    Write-Log "El servicio '$serviceName' no existe en este servidor. Saliendo." "ERROR"
    exit 2
}

if ($svc.Status -ne 'Running') {
    Write-Log "El servicio '$serviceName' está en estado '$($svc.Status)'. Intentando arrancarlo..." "WARN"
    try {
        Start-Service -Name $serviceName -ErrorAction Stop
        Start-Sleep -Seconds 10
        $svc = Get-Service -Name $serviceName
        if ($svc.Status -ne 'Running') {
            Write-Log "No se ha podido arrancar el servicio '$serviceName'. Estado actual: $($svc.Status)" "ERROR"
            exit 3
        } else {
            Write-Log "Servicio '$serviceName' arrancado correctamente."
        }
    } catch {
        Write-Log "Excepción al intentar arrancar el servicio '$serviceName': $($_.Exception.Message)" "ERROR"
        exit 3
    }
} else {
    Write-Log "El servicio '$serviceName' ya está en ejecución."
}

# =======================
# 2. Obtener estado del scanner
# =======================
Write-Log "Obteniendo estado del scanner con Get-AIPScannerStatus..."

try {
    $status = Get-AIPScannerStatus -ErrorAction Stop
} catch {
    Write-Log "Error al ejecutar Get-AIPScannerStatus: $($_.Exception.Message)" "ERROR"
    exit 1
}

if (-not $status) {
    Write-Log "Get-AIPScannerStatus no ha devuelto resultados. Se considera que no hay escaneo en curso." "WARN"
    $isIdle = $true
} else {
    # Algunos entornos devuelven múltiples filas (por job/repository). 
    # Consideramos que "Idle" es cuando TODOS están en Idle.
    $statuses = $status | Select-Object -Property Cluster, ClusterStatus, StartTime, TimeFromStart, NodesInfo

    Write-Log "Estados actuales:"
    $statuses 

    $nonIdle = $statuses | Where-Object { $_.Status -and ($_.Status -ne "Idle") }

    if ($nonIdle) {
        $isIdle = $false
    } else {
        $isIdle = $true
    }
}

if (-not $isIdle) {
    Write-Log "El scanner NO está Idle (hay escaneos en curso o en otro estado). No se lanza Start-Scan." "INFO"
    # Esto es un escenario OK para Control-M: el job no necesita arrancar nada.
    exit 0
}

Write-Log "El scanner está en estado Idle. Se procederá a lanzar Start-Scan." "INFO"

# =======================
# 3. Lanzar Start-AIPScan
# =======================
try {
    Start-Scan -ErrorAction Stop
    Write-Log "Start-Scan ejecutado correctamente." "INFO"
    exit 0
} catch {
    Write-Log "Error al ejecutar Start-AIPScan: $($_.Exception.Message)" "ERROR"
    exit 4
}
