# PurviewScanner

Este repositorio contiene scripts de PowerShell para la gestión y monitorización del **Microsoft Purview Information Protection Scanner** en entornos distribuidos.

## Scripts incluidos

### 1. StartAIPScan.ps1

- **Propósito:** Automatiza la comprobación y el arranque del servicio del Purview Scanner en el nodo local.
- **Funcionamiento:**
	- Comprueba si el servicio `Microsoft Purview Information Protection Scanner` existe y está en ejecución.
	- Si el servicio no está en marcha, intenta arrancarlo.
	- Verifica el estado del scanner (`Get-AIPScannerStatus`). Si está en estado `Idle`, lanza un nuevo escaneo (`Start-Scan`).
	- Incluye gestión de logs y códigos de salida para integración con sistemas de orquestación como Control-M.
- **Notas:** Debe ejecutarse con la cuenta de servicio adecuada y está pensado para ejecutarse en cada nodo escáner.

### 2. Resumensummarynodos.ps1

- **Propósito:** Genera un resumen de los resultados de los escaneos realizados por los nodos del scanner.
- **Funcionamiento:**
	- Obtiene información de estado y resumen de los nodos (`get-scanstatus`).
	- Extrae métricas clave (archivos escaneados, fallidos, bytes procesados, clasificaciones, etiquetas, etc.) para cada nodo.
	- Exporta los resultados a un archivo Excel común (`Resumen_Summary_Nodos.xlsx`), agregando los datos si el archivo ya existe.
	- Facilita el seguimiento histórico y la consolidación de resultados de los escaneos.

---
# PurviewScanner