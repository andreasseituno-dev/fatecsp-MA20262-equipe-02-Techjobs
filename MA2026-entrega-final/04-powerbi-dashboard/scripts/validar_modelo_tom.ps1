<#
validar_modelo_tom.ps1 -- abre o model.bim com a biblioteca oficial da Microsoft (TOM),
a mesma que o Power BI Desktop usa para ler o modelo de um projeto .pbip.

Se o arquivo tiver propriedade invalida, referencia quebrada ou tipo errado, a
desserializacao falha aqui, antes de chegar ao Power BI. Mostra tabelas,
relacionamentos (cardinalidade, direcao, ativo), tabela de datas e grupos de consultas.

Uso (na pasta 04-powerbi-dashboard):  powershell -ExecutionPolicy Bypass -File scripts\validar_modelo_tom.ps1
Na primeira execucao baixa o pacote NuGet Microsoft.AnalysisServices.retail.amd64 para %TEMP%.
#>
$ErrorActionPreference = "Stop"
$bim = Join-Path $PSScriptRoot "..\TechJobs_Dashboard.SemanticModel\model.bim"
$pasta = Join-Path $env:TEMP "techjobs_tom"
$lib = Join-Path $pasta "pkg\lib\net45"
if (-not (Test-Path (Join-Path $lib "Microsoft.AnalysisServices.Tabular.dll"))) {
    New-Item -ItemType Directory -Force $pasta | Out-Null
    $zip = Join-Path $pasta "tom.zip"
    Write-Output "Baixando Microsoft.AnalysisServices.retail.amd64 (NuGet) ..."
    Invoke-WebRequest -UseBasicParsing "https://www.nuget.org/api/v2/package/Microsoft.AnalysisServices.retail.amd64" -OutFile $zip
    Expand-Archive $zip -DestinationPath (Join-Path $pasta "pkg") -Force
}
foreach ($d in "Microsoft.AnalysisServices.Core.dll", "Microsoft.AnalysisServices.Tabular.Json.dll", "Microsoft.AnalysisServices.Tabular.dll") {
    Add-Type -Path (Join-Path $lib $d)
}
$json = [IO.File]::ReadAllText((Resolve-Path $bim), [Text.Encoding]::UTF8)
$db = [Microsoft.AnalysisServices.Tabular.JsonSerializer]::DeserializeDatabase($json)
$m = $db.Model
$med = 0; foreach ($t in $m.Tables) { $med += $t.Measures.Count }
"Modelo {0} -- compatibilidade {1}, cultura {2}" -f $db.Name, $db.CompatibilityLevel, $m.Culture
"Tabelas {0} | Relacionamentos {1} | Medidas {2} | Consultas sem carga {3} | Grupos {4}" -f `
    $m.Tables.Count, $m.Relationships.Count, $med, $m.Expressions.Count, $m.QueryGroups.Count
$problemas = 0
foreach ($r in $m.Relationships) {
    $ok = ($r.FromCardinality -eq "Many" -and $r.ToCardinality -eq "One" -and
           $r.CrossFilteringBehavior -eq "OneDirection" -and $r.IsActive)
    if (-not $ok) { $problemas++ }
    "  {0,-28} {1,-15} -> {2,-16} {3}:{4} {5} {6}" -f $r.FromTable.Name, $r.FromColumn.Name, $r.ToTable.Name,
        $r.FromCardinality, $r.ToCardinality, $r.CrossFilteringBehavior, $(if ($ok) { "ok" } else { "VERIFICAR" })
}
$dt = $m.Tables["dim_tempo"]
"Tabela de datas: {0} (categoria {1}, chave {2})" -f $dt.Name, $dt.DataCategory, ($dt.Columns | Where-Object IsKey | ForEach-Object Name)
$res = $m.Validate()
"Validate(): {0} erro(s)" -f $res.Errors.Count
foreach ($e in $res.Errors) { "  - " + $e.Message; $problemas++ }
if ($problemas -gt 0) { "REPROVADO: $problemas problema(s)"; exit 1 }
"APROVADO: o modelo abre na biblioteca do Power BI sem erros."
