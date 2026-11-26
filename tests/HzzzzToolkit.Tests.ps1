BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '..\HzzzzToolkit\HzzzzToolkit.psd1') -Force
}

Describe 'ConvertTo-HzTamanho' {
    It 'converte <Bytes> bytes em <Esperado>' -ForEach @(
        @{ Bytes = 512; Esperado = 'B' }
        @{ Bytes = 1536; Esperado = 'KB' }
        @{ Bytes = 5MB; Esperado = 'MB' }
        @{ Bytes = 3GB; Esperado = 'GB' }
        @{ Bytes = 2TB; Esperado = 'TB' }
    ) {
        ConvertTo-HzTamanho -Bytes $Bytes | Should -Match "$Esperado$"
    }

    It 'aceita entrada pelo pipeline' {
        1024 | ConvertTo-HzTamanho | Should -Match 'KB$'
    }
}

Describe 'Get-HzStatusDisco' {
    It 'classifica <Livre>% livre como <Status>' -ForEach @(
        @{ Livre = 5; Status = 'CRITICO' }
        @{ Livre = 15; Status = 'ATENCAO' }
        @{ Livre = 60; Status = 'OK' }
    ) {
        Get-HzStatusDisco -PercentualLivre $Livre | Should -Be $Status
    }

    It 'rejeita percentuais fora de 0–100' {
        { Get-HzStatusDisco -PercentualLivre 150 } | Should -Throw
    }
}

Describe 'New-HzReport' {
    BeforeAll {
        $sistema = [pscustomobject]@{
            Computador = 'PC-TESTE'; Sistema = 'Windows 11 Pro'; CPU = 'Intel i5'; Nucleos = 6
            RAM = '32,0 GB'; RAMLivre = '20,0 GB'; Uptime = '1d 02h 03m'
            Discos = @([pscustomobject]@{ Unidade = 'C:'; Tamanho = '476 GB'; Livre = '40 GB'; PercentualLivre = 8.4; Status = 'CRITICO' })
        }
        $rede = @([pscustomobject]@{ Etapa = '4. DNS'; Ok = $false; Detalhe = 'Falha <script>' })
        $inicio = @([pscustomobject]@{ Nome = 'OneDrive'; Comando = 'x'; Origem = 'HKU' })
        $destino = Join-Path $TestDrive 'relatorio.html'
        New-HzReport -Caminho $destino -Sistema $sistema -Rede $rede -Inicializacao $inicio | Out-Null
        $conteudo = Get-Content -LiteralPath $destino -Raw
    }

    It 'gera o arquivo HTML com o nome do computador' { $conteudo | Should -Match 'PC-TESTE' }
    It 'marca disco crítico' { $conteudo | Should -Match "class='CRITICO'>CRITICO" }
    It 'escapa HTML para evitar injeção' {
        $conteudo | Should -Not -Match '<script>'
        $conteudo | Should -Match '&lt;script&gt;'
    }
    It 'não cria arquivo com -WhatIf' {
        $simulado = Join-Path $TestDrive 'nao-existe.html'
        New-HzReport -Caminho $simulado -Sistema $sistema -Rede $rede -Inicializacao $inicio -WhatIf
        Test-Path $simulado | Should -BeFalse
    }
}

Describe 'Clear-HzTempFile' {
    It 'em modo -WhatIf não apaga nada' {
        $resultado = Clear-HzTempFile -WhatIf -DiasMinimos 365
        $resultado.Removidos | Should -Be 0
    }
}
