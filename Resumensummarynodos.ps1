# Definir la ruta del Excel común
$rutaExcel = "C:\Purview\Scripts\Resumen_Summary_Nodos.xlsx"
 # Obtener la fecha y hora actuales
$fechaHora = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
 $a=get-scanstatus
 $resumen = $a.NodesInfo.summary
 # Cuántos nodos hay en los arrays
$count = $resumen.ScannerId.Count
 # Lista para los resultados planos
$exportList = @()
 for ($i = 0; $i -lt $count; $i++) {
    $exportList += [PSCustomObject]@{
        FechaHora               = $fechaHora
        ScannerId               = $resumen.ScannerId[$i]
        ScannedFiles            = $resumen.ScannedFiles[$i]
        FailedFiles             = $resumen.FailedFiles[$i]
        ScannedBytes            = $resumen.ScannedBytes[$i]
        Classified              = $resumen.Classified[$i]
        Labeled                 = $resumen.Labeled[$i]
        Protect                 = $resumen.Protect[$i]
        RemoveProtection        = $resumen.RemoveProtection[$i]
        RemoveLabel             = $resumen.RemoveLabel[$i]
        SkippedNoMatch          = $resumen.SkippedNoMatch[$i]
        MatchedInformationTypes = $resumen.MatchedInformationTypes[$i]
        SkippedAlreadyLabeled   = $resumen.SkippedAlreadyLabeled[$i]
        SkippedAlreadyScanned   = $resumen.SkippedAlreadyScanned[$i]
        SkippedJustification    = $resumen.SkippedJustification[$i]
        SkippedNotSupported     = $resumen.SkippedNotSupported[$i]
        SkippedUnknown          = $resumen.SkippedUnknown[$i]
        SkippedExcluded         = $resumen.SkippedExcluded[$i]
        SkippedDueAttribute     = $resumen.SkippedDueAttribute[$i]
        DlpEnforceCount         = $resumen.DlpEnforceCount[$i]
        DlpMatchCount           = $resumen.DlpMatchCount[$i]
    }
}
 # Exportar al Excel (append si ya existe)
if (Test-Path $rutaExcel) {
    $exportList | Export-Excel -Path $rutaExcel -WorksheetName "Resumen" -Append -TableName "SummaryData" -AutoSize
} else {
    $exportList | Export-Excel -Path $rutaExcel -WorksheetName "Resumen" -TableName "SummaryData" -AutoSize
}
 Write-Output "Exportacion finalizada correctamente."