<#
executar_dax_excel.ps1 -- executa as medidas e o validacao.dax no motor DAX do Excel (Power Pivot).

Chamado por conferir_dax.py. Monta, num livro novo do Excel:
  * as 13 tabelas do modelo, lidas dos CSVs das views (Power Query -> Modelo de Dados);
  * os 19 relacionamentos e as medidas, lidos do proprio model.bim;
e roda cada consulta de validacao.dax (EVALUATE ...) como tabela DAX, gravando um CSV por consulta.
O livro e fechado sem salvar. Requer Excel 2016+ (Windows) com Power Pivot.
#>
param(
    [Parameter(Mandatory)] [string]$Bim,
    [Parameter(Mandatory)] [string]$Csv,
    [Parameter(Mandatory)] [string]$Dax,
    [Parameter(Mandatory)] [string]$Saida
)
$ErrorActionPreference = "Stop"
New-Item -ItemType Directory -Force $Saida | Out-Null
$modelo = [IO.File]::ReadAllText($Bim, [Text.Encoding]::UTF8) | ConvertFrom-Json
$tiposM = @{ "string" = "type text"; "int64" = "Int64.Type"; "double" = "type number";
             "decimal" = "Currency.Type"; "dateTime" = "type date" }

$xl = New-Object -ComObject Excel.Application
$xl.Visible = $false
$xl.DisplayAlerts = $false
$wb = $xl.Workbooks.Add()
try {
    # ---- 1. tabelas (menos _Medidas) ----
    foreach ($t in $modelo.model.tables) {
        if ($t.name -eq "_Medidas") { continue }
        $arq = Join-Path $Csv ($t.name + ".csv")
        $tipos = ($t.columns | ForEach-Object { '{"' + $_.name + '", ' + $tiposM[$_.dataType] + '}' }) -join ", "
        $m = @"
let
    Fonte = Csv.Document(File.Contents("$arq"), [Delimiter = ",", Encoding = 65001, QuoteStyle = QuoteStyle.Csv]),
    Cab = Table.PromoteHeaders(Fonte, [PromoteAllScalars = true]),
    Nulos = Table.TransformColumns(Cab, {}, each if _ = "" then null else _),
    Tipos = Table.TransformColumnTypes(Nulos, {$tipos}, "en-US")
in
    Tipos
"@
        $null = $wb.Queries.Add($t.name, $m)
        $cx = "OLEDB;Provider=Microsoft.Mashup.OleDb.1;Data Source=`$Workbook`$;Location=" + $t.name + ";Extended Properties="""""
        $null = $wb.Connections.Add2("Query - " + $t.name, "", $cx, '"' + $t.name + '"', 6, $true, $false)
        Write-Output ("tabela {0}" -f $t.name)
    }
    $mdl = $wb.Model
    $tabs = @{}
    foreach ($mt in $mdl.ModelTables) { $tabs[$mt.Name] = $mt }
    Write-Output ("tabelas no modelo: {0}" -f (($tabs.Keys | Sort-Object) -join ", "))
    function Get-Coluna($tabela, $coluna) {
        foreach ($c in $tabs[$tabela].ModelTableColumns) { if ($c.Name -eq $coluna) { return $c } }
        throw "coluna $tabela[$coluna] nao encontrada no modelo do Excel"
    }
    # ---- 2. relacionamentos ----
    foreach ($r in $modelo.model.relationships) {
        $fk = Get-Coluna $r.fromTable $r.fromColumn
        $pk = Get-Coluna $r.toTable $r.toColumn
        $null = $mdl.ModelRelationships.Add($fk, $pk)
    }
    Write-Output ("relacionamentos: {0}" -f $mdl.ModelRelationships.Count)
    # ---- 3. medidas (na ordem de dependencia) ----
    $medidas = @{}
    foreach ($t in $modelo.model.tables) { foreach ($x in $t.measures) { $medidas[$x.name] = $x } }
    $feitas = New-Object System.Collections.Generic.HashSet[string]
    $anfitria = $tabs["fato_vagas"]
    $fmt = $mdl.ModelFormatGeneral
    $falhas = @()
    # O Excel 2016/2019 traz o motor 13.0, sem SELECTEDVALUE e ISINSCOPE (que o Power BI tem).
    # So para este teste, as duas funcoes sao trocadas pelos equivalentes da versao 13.0.
    function Convert-Motor13([string]$f) {
        $f = [regex]::Replace($f, 'SELECTEDVALUE\s*\(\s*([^,\)]+?)\s*,\s*("[^"]*")\s*\)', 'IF ( HASONEVALUE ( $1 ), VALUES ( $1 ), $2 )')
        $f = [regex]::Replace($f, 'SELECTEDVALUE\s*\(\s*([^,\)]+?)\s*\)', 'IF ( HASONEVALUE ( $1 ), VALUES ( $1 ) )')
        $f = [regex]::Replace($f, 'ISINSCOPE\s*\(\s*([^\)]+?)\s*\)', 'HASONEVALUE ( $1 )')
        # o 13.0 nao cria o contexto "selecionado" dentro de SUMMARIZECOLUMNS; numa consulta
        # sem filtros externos (o caso do validacao.dax), ALLSELECTED equivale a ALL
        $f = [regex]::Replace($f, '\bALLSELECTED\b', 'ALL')
        return $f
    }
    function Get-Formula($x) {
        $f = if ($x.expression -is [array]) { $x.expression -join "`n" } else { [string]$x.expression }
        $g = Convert-Motor13 $f
        if ($g -ne $f) { Write-Output ("ADAPTADA para o motor 13.0: [{0}]" -f $x.name) | Out-Host }
        return $g
    }
    $restantes = [System.Collections.ArrayList]@($medidas.Keys)
    while ($restantes.Count -gt 0) {
        $progresso = $false
        foreach ($n in @($restantes)) {
            $f = Get-Formula $medidas[$n]
            $deps = [regex]::Matches(($f -replace '"[^"]*"', '""' -replace "(?:'[^']+'|\b[A-Za-z_]\w*)\[[^\]]+\]", ""), "\[([^\]]+)\]") |
                    ForEach-Object { $_.Groups[1].Value } | Where-Object { $medidas.ContainsKey($_) }
            if (@($deps | Where-Object { -not $feitas.Contains($_) }).Count -eq 0) {
                try {
                    $null = $mdl.ModelMeasures.Add($n, $anfitria, $f, $fmt)
                } catch {
                    $falhas += ("{0}: {1}" -f $n, $_.Exception.Message)
                }
                $null = $feitas.Add($n); $restantes.Remove($n); $progresso = $true
            }
        }
        if (-not $progresso) { $falhas += "dependencia circular: $($restantes -join ', ')"; break }
    }
    Write-Output ("medidas criadas: {0} de {1}" -f $mdl.ModelMeasures.Count, $medidas.Count)
    $falhas | ForEach-Object { Write-Output ("FALHA medida " + $_) }
    # conexao ADO do proprio Modelo de Dados do livro: executa DAX direto no motor
    $script:ado = $mdl.DataModelConnection.ModelConnection.ADOConnection
    Write-Output ("motor: {0}" -f $script:ado.Properties.Item("DBMS Version").Value)
    function Invoke-Dax([string]$consulta) {
        $ado = $script:ado
        try { $rs = $ado.Execute($consulta) }
        catch {
            $d = @(); foreach ($e in $ado.Errors) { $d += $e.Description }
            throw ("{0} {1}" -f $_.Exception.Message, ($d -join " | "))
        }
        $nc = $rs.Fields.Count
        $out = @((0..($nc - 1) | ForEach-Object { '"' + $rs.Fields.Item($_).Name.Replace('"', '""') + '"' }) -join ";")
        while (-not $rs.EOF) {
            $cel = @()
            for ($b = 0; $b -lt $nc; $b++) {
                $v = $rs.Fields.Item($b).Value
                if ($v -is [double] -or $v -is [decimal] -or $v -is [int] -or $v -is [long]) {
                    $s = ([double]$v).ToString("R", [Globalization.CultureInfo]::InvariantCulture)
                } elseif ($null -eq $v -or $v -is [DBNull]) { $s = "" } else { $s = [string]$v }
                $cel += '"' + $s.Replace('"', '""') + '"'
            }
            $out += ($cel -join ";")
            $rs.MoveNext()
        }
        $rs.Close()
        return ,$out
    }
    # ---- 4. valor de cada medida no total (prova que todas calculam) ----
    $nomes = $medidas.Keys | Sort-Object
    $linhas = @("medida;valor")
    foreach ($n in $nomes) {
        try {
            $r = Invoke-Dax ('EVALUATE ROW ( "valor", [' + $n + '] )')
            $linhas += ('"{0}";{1}' -f $n, $r[1])
        } catch {
            Write-Output ("FALHA medida no total [{0}]: {1}" -f $n, $_.Exception.Message)
        }
    }
    [IO.File]::WriteAllLines((Join-Path $Saida "medidas_total.csv"), $linhas, (New-Object Text.UTF8Encoding $true))
    Write-Output ("medidas avaliadas no total: {0}" -f $nomes.Count)
    # ---- 5. consultas do validacao.dax ----
    $texto = [IO.File]::ReadAllText($Dax, [Text.Encoding]::UTF8)
    $blocos = [regex]::Split($texto, "(?m)^// (V-[A-Z0-9]+)\)")
    for ($k = 1; $k -lt $blocos.Count; $k += 2) {
        $nome = $blocos[$k]
        $corpo = ($blocos[$k + 1] -split "`n" | Where-Object { -not $_.TrimStart().StartsWith("//") }) -join "`n"
        $corpo = $corpo.Substring($corpo.IndexOf("EVALUATE"))
        try {
            $out = Invoke-Dax $corpo
            [IO.File]::WriteAllLines((Join-Path $Saida ($nome + ".csv")), $out, (New-Object Text.UTF8Encoding $true))
            Write-Output ("{0}: {1} linhas" -f $nome, ($out.Count - 1))
        } catch {
            Write-Output ("FALHA consulta {0}: {1}" -f $nome, $_.Exception.Message)
        }
    }
} finally {
    $wb.Close($false)
    $xl.Quit()
    [void][Runtime.InteropServices.Marshal]::ReleaseComObject($xl)
}
