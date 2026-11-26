#Requires -Version 5.1
<#
    HzzzzToolkit — diagnóstico e manutenção SEGURA de PCs Windows.
    Princípios: somente leitura por padrão; tudo que altera o sistema suporta -WhatIf/-Confirm.
#>

Set-StrictMode -Version Latest

function Show-HzBanner {
    <#
    .SYNOPSIS
        Exibe o banner do toolkit.
    #>
    [CmdletBinding()]
    param()
    $banner = @'
  ██╗  ██╗███████╗███████╗███████╗███████╗
  ██║  ██║╚══███╔╝╚══███╔╝╚══███╔╝╚══███╔╝
  ███████║  ███╔╝   ███╔╝   ███╔╝   ███╔╝
  ██╔══██║ ███╔╝   ███╔╝   ███╔╝   ███╔╝
  ██║  ██║███████╗███████╗███████╗███████╗
  ╚═╝  ╚═╝╚══════╝╚══════╝╚══════╝╚══════╝  toolkit
'@
    Write-Host $banner -ForegroundColor Magenta
    Write-Host '  Diagnóstico e manutenção segura de PCs Windows' -ForegroundColor DarkMagenta
    Write-Host ''
}

function ConvertTo-HzTamanho {
    <#
    .SYNOPSIS
        Converte bytes para texto legível (KB, MB, GB, TB).
    .EXAMPLE
        ConvertTo-HzTamanho 1536    # 1,5 KB
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory, ValueFromPipeline)][double]$Bytes)
    process {
        $unidades = 'B', 'KB', 'MB', 'GB', 'TB'
        $i = 0
        while ($Bytes -ge 1024 -and $i -lt $unidades.Count - 1) { $Bytes /= 1024; $i++ }
        '{0:N1} {1}' -f $Bytes, $unidades[$i]
    }
}

function Get-HzStatusDisco {
    <#
    .SYNOPSIS
        Classifica a saúde de um disco pelo percentual livre.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)][ValidateRange(0, 100)][double]$PercentualLivre)
    if ($PercentualLivre -lt 10) { 'CRITICO' }
    elseif ($PercentualLivre -lt 20) { 'ATENCAO' }
    else { 'OK' }
}

function Get-HzSystemInfo {
    <#
    .SYNOPSIS
        Coleta um resumo do sistema: SO, CPU, RAM, uptime e discos.
    .EXAMPLE
        Get-HzSystemInfo | Format-List
    #>
    [CmdletBinding()]
    param()
    $os = Get-CimInstance -ClassName Win32_OperatingSystem
    $cpu = Get-CimInstance -ClassName Win32_Processor | Select-Object -First 1
    $cs = Get-CimInstance -ClassName Win32_ComputerSystem
    $discos = Get-CimInstance -ClassName Win32_LogicalDisk -Filter 'DriveType=3' | ForEach-Object {
        $livre = if ($_.Size) { [math]::Round(($_.FreeSpace / $_.Size) * 100, 1) } else { 0 }
        [pscustomobject]@{
            Unidade         = $_.DeviceID
            Tamanho         = ConvertTo-HzTamanho $_.Size
            Livre           = ConvertTo-HzTamanho $_.FreeSpace
            PercentualLivre = $livre
            Status          = Get-HzStatusDisco -PercentualLivre $livre
        }
    }
    [pscustomobject]@{
        Computador = $env:COMPUTERNAME
        Usuario    = $env:USERNAME
        Sistema    = "$($os.Caption) ($($os.Version))"
        CPU        = $cpu.Name.Trim()
        Nucleos    = $cpu.NumberOfCores
        RAM        = ConvertTo-HzTamanho $cs.TotalPhysicalMemory
        RAMLivre   = ConvertTo-HzTamanho ($os.FreePhysicalMemory * 1KB)
        Uptime     = '{0:%d}d {0:hh}h {0:mm}m' -f ((Get-Date) - $os.LastBootUpTime)
        Discos     = @($discos)
    }
}

function Test-HzNetwork {
    <#
    .SYNOPSIS
        Diagnóstico de rede em camadas (estilo modelo OSI): IP → gateway → internet → DNS.
    .DESCRIPTION
        Responde em segundos a pergunta clássica do suporte: "onde a conexão está quebrando?".
    .PARAMETER Alvo
        Nome usado no teste de DNS (padrão: www.microsoft.com).
    .EXAMPLE
        Test-HzNetwork | Format-Table
    #>
    [CmdletBinding()]
    param(
        [string]$Alvo = 'www.microsoft.com',
        [string]$IpExterno = '1.1.1.1'
    )
    $resultados = [System.Collections.Generic.List[object]]::new()
    $add = { param($Etapa, $Ok, $Detalhe) $resultados.Add([pscustomobject]@{ Etapa = $Etapa; Ok = [bool]$Ok; Detalhe = $Detalhe }) }

    $config = Get-NetIPConfiguration -ErrorAction SilentlyContinue |
        Where-Object { $_.IPv4DefaultGateway -and $_.NetAdapter.Status -eq 'Up' } | Select-Object -First 1
    if (-not $config) {
        & $add '1. Placa de rede / IP' $false 'Nenhuma interface ativa com gateway (cabo/Wi-Fi/DHCP?)'
        return $resultados
    }
    $ip = $config.IPv4Address.IPAddress
    & $add '1. Placa de rede / IP' ($ip -notlike '169.254.*') "$($config.InterfaceAlias): $ip $(if ($ip -like '169.254.*') {'(APIPA: DHCP falhou)'})"

    $gw = $config.IPv4DefaultGateway.NextHop
    & $add '2. Gateway (roteador)' (Test-Connection -ComputerName $gw -Count 1 -Quiet) $gw
    & $add '3. Internet (IP externo)' (Test-Connection -ComputerName $IpExterno -Count 1 -Quiet) $IpExterno

    try {
        $dns = Resolve-DnsName -Name $Alvo -Type A -ErrorAction Stop | Where-Object Type -EQ 'A' | Select-Object -First 1
        & $add '4. DNS (resolução de nome)' $true "$Alvo → $($dns.IPAddress)"
    }
    catch { & $add '4. DNS (resolução de nome)' $false "Falha ao resolver $Alvo" }

    $proxy = (Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings' -ErrorAction SilentlyContinue)
    $proxyTxt = if ($proxy -and $proxy.ProxyEnable -eq 1) { "Ativo: $($proxy.ProxyServer)" } else { 'Desativado' }
    & $add '5. Proxy do usuário' $true $proxyTxt
    $resultados
}

function Get-HzPendingReboot {
    <#
    .SYNOPSIS
        Verifica se o Windows está aguardando reinicialização (updates, instalações).
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param()
    $chaves = @(
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending',
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired'
    )
    [bool]($chaves | Where-Object { Test-Path $_ })
}

function Get-HzStartupApp {
    <#
    .SYNOPSIS
        Lista programas que iniciam com o Windows (causa comum de lentidão).
    #>
    [CmdletBinding()]
    param()
    Get-CimInstance -ClassName Win32_StartupCommand |
        Select-Object @{ n = 'Nome'; e = { $_.Name } }, @{ n = 'Comando'; e = { $_.Command } }, @{ n = 'Origem'; e = { $_.Location } }
}

function Clear-HzTempFile {
    <#
    .SYNOPSIS
        Remove arquivos temporários antigos de forma segura.
    .DESCRIPTION
        Apaga apenas arquivos com mais de N dias nas pastas TEMP do usuário (e do Windows, se executado
        como administrador). Arquivos em uso são ignorados. Suporta -WhatIf para simular.
    .EXAMPLE
        Clear-HzTempFile -WhatIf          # mostra o que seria apagado
    .EXAMPLE
        Clear-HzTempFile -DiasMinimos 7   # apaga temporários com mais de 7 dias
    #>
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
    param([ValidateRange(1, 365)][int]$DiasMinimos = 3)

    $pastas = @($env:TEMP)
    $admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
        [Security.Principal.WindowsBuiltInRole]::Administrator)
    if ($admin) { $pastas += Join-Path $env:SystemRoot 'Temp' }

    $limite = (Get-Date).AddDays(-$DiasMinimos)
    $liberado = 0L; $removidos = 0; $ignorados = 0
    foreach ($pasta in $pastas | Where-Object { Test-Path $_ }) {
        Get-ChildItem -LiteralPath $pasta -Recurse -File -Force -ErrorAction SilentlyContinue |
            Where-Object { $_.LastWriteTime -lt $limite } | ForEach-Object {
                if ($PSCmdlet.ShouldProcess($_.FullName, 'Remover arquivo temporário')) {
                    try { $tam = $_.Length; Remove-Item -LiteralPath $_.FullName -Force -ErrorAction Stop; $liberado += $tam; $removidos++ }
                    catch { $ignorados++ }
                }
            }
    }
    [pscustomobject]@{
        Pastas        = $pastas -join '; '
        Removidos     = $removidos
        EmUsoIgnorado = $ignorados
        Liberado      = ConvertTo-HzTamanho $liberado
    }
}

function New-HzReport {
    <#
    .SYNOPSIS
        Gera um relatório HTML (tema escuro/roxo) com sistema, discos, rede e inicialização.
    .EXAMPLE
        New-HzReport -Caminho "$env:USERPROFILE\Desktop\diagnostico.html" -Abrir
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [string]$Caminho = (Join-Path $env:TEMP "Hzzzz-Relatorio-$(Get-Date -Format 'yyyyMMdd-HHmm').html"),
        [switch]$Abrir,
        [psobject]$Sistema,
        [object[]]$Rede,
        [object[]]$Inicializacao
    )
    if (-not $Sistema) { $Sistema = Get-HzSystemInfo }
    if (-not $Rede) { $Rede = Test-HzNetwork }
    if (-not $Inicializacao) { $Inicializacao = @(Get-HzStartupApp) }

    $esc = { param($t) [System.Net.WebUtility]::HtmlEncode([string]$t) }
    $linhasDisco = ($Sistema.Discos | ForEach-Object {
            "<tr><td>$(& $esc $_.Unidade)</td><td>$(& $esc $_.Tamanho)</td><td>$(& $esc $_.Livre)</td><td>$($_.PercentualLivre)%</td><td class='$($_.Status)'>$($_.Status)</td></tr>"
        }) -join ''
    $linhasRede = ($Rede | ForEach-Object {
            "<tr><td>$(& $esc $_.Etapa)</td><td class='$(if ($_.Ok) {'OK'} else {'CRITICO'})'>$(if ($_.Ok) {'✔'} else {'✖'})</td><td>$(& $esc $_.Detalhe)</td></tr>"
        }) -join ''
    $linhasInicio = ($Inicializacao | ForEach-Object { "<tr><td>$(& $esc $_.Nome)</td><td>$(& $esc $_.Origem)</td></tr>" }) -join ''

    $html = @"
<!doctype html><html lang="pt-BR"><head><meta charset="utf-8"><title>Hzzzz — Diagnóstico $($Sistema.Computador)</title>
<style>
body{background:#0d0618;color:#e9d5ff;font-family:Consolas,'Fira Code',monospace;margin:0;padding:24px}
h1{color:#ec4899;margin:0}h2{color:#a855f7;border-bottom:1px solid #3b2a6b;padding-bottom:4px;margin-top:28px}
.sub{color:#8b5cf6;margin-bottom:18px}table{border-collapse:collapse;width:100%;margin-top:8px}
td,th{border:1px solid #2e1d5a;padding:6px 10px;text-align:left}th{background:#24164a;color:#f0abfc}
.OK{color:#4ade80;font-weight:bold}.ATENCAO{color:#facc15;font-weight:bold}.CRITICO{color:#f87171;font-weight:bold}
.kv td:first-child{color:#c4b5fd;width:180px}
</style></head><body>
<h1>⚡ HZZZZ TOOLKIT — Diagnóstico</h1><div class="sub">$(& $esc $Sistema.Computador) · gerado em $(Get-Date -Format 'dd/MM/yyyy HH:mm')</div>
<h2>🖥️ Sistema</h2><table class="kv">
<tr><td>Sistema</td><td>$(& $esc $Sistema.Sistema)</td></tr><tr><td>CPU</td><td>$(& $esc $Sistema.CPU) ($($Sistema.Nucleos) núcleos)</td></tr>
<tr><td>RAM</td><td>$(& $esc $Sistema.RAM) (livre: $(& $esc $Sistema.RAMLivre))</td></tr><tr><td>Ligado há</td><td>$(& $esc $Sistema.Uptime)</td></tr></table>
<h2>💾 Discos</h2><table><tr><th>Unidade</th><th>Tamanho</th><th>Livre</th><th>% livre</th><th>Status</th></tr>$linhasDisco</table>
<h2>🌐 Rede (diagnóstico em camadas)</h2><table><tr><th>Etapa</th><th>OK</th><th>Detalhe</th></tr>$linhasRede</table>
<h2>🚀 Programas na inicialização</h2><table><tr><th>Nome</th><th>Origem</th></tr>$linhasInicio</table>
</body></html>
"@
    if ($PSCmdlet.ShouldProcess($Caminho, 'Gerar relatório HTML')) {
        Set-Content -LiteralPath $Caminho -Value $html -Encoding UTF8
        if ($Abrir) { Invoke-Item -LiteralPath $Caminho }
        Get-Item -LiteralPath $Caminho
    }
}

Export-ModuleMember -Function Show-HzBanner, ConvertTo-HzTamanho, Get-HzStatusDisco, Get-HzSystemInfo,
Test-HzNetwork, Get-HzPendingReboot, Get-HzStartupApp, Clear-HzTempFile, New-HzReport
