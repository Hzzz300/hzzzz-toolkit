#
# Manifesto do módulo "HzzzzToolkit"
#
# Gerado por: Patryck Hartz
#
# Gerado em: 26/11/2026
#

@{

# Módulo de script ou arquivo de módulo binário associado a este manifesto.
RootModule = 'HzzzzToolkit.psm1'

# Número de versão deste módulo.
ModuleVersion = '1.0.0'

# PSEditions com suporte
# CompatiblePSEditions = @()

# ID usada para identificar exclusivamente este módulo
GUID = '3f53d1d3-d56d-41df-97f1-f9039a6fdec1'

# Autor deste módulo
Author = 'Patryck Hartz'

# Empresa ou fornecedor deste módulo
CompanyName = 'Desconhecido'

# Declaração de direitos autorais para este módulo
Copyright = '(c) Patryck Hartz. Todos os direitos reservados.'

# Descrição da funcionalidade fornecida por este módulo
Description = 'Diagnóstico e manutenção segura de PCs Windows: sistema, discos, rede em camadas, limpeza com -WhatIf e relatório HTML.'

# Versão mínima do mecanismo do PowerShell exigida por este módulo
PowerShellVersion = '5.1'

# Nome do host do PowerShell exigido por este módulo
# PowerShellHostName = ''

# Versão mínima do host do PowerShell exigida por este módulo
# PowerShellHostVersion = ''

# Versão mínima do Microsoft .NET Framework exigida por este módulo. Esse pré-requisito é válido apenas para a edição PowerShell Desktop.
# DotNetFrameworkVersion = ''

# Versão mínima do CLR (Common Language Runtime) exigida por este módulo. Esse pré-requisito é válido apenas para a edição PowerShell Desktop.
# ClrVersion = ''

# Arquitetura do processador (None, X86, Amd64) exigida por este módulo
# ProcessorArchitecture = ''

# Módulos que devem ser importados para o ambiente global antes de importar este módulo
# RequiredModules = @()

# Assemblies que devem ser carregados antes da importação deste módulo
# RequiredAssemblies = @()

# Arquivos de script (.ps1) que são executados no ambiente do chamador antes de importar este módulo.
# ScriptsToProcess = @()

# Arquivos de tipo (.ps1xml) a serem carregados ao importar este módulo
# TypesToProcess = @()

# Arquivos de formato (.ps1xml) a serem carregados ao importar este módulo
# FormatsToProcess = @()

# Módulos a serem importados como módulos aninhados do módulo especificado em RootModule/ModuleToProcess
# NestedModules = @()

# As funções a serem exportadas deste módulo, para melhor desempenho, não usam curingas e não excluem a entrada, usem uma matriz vazia se não houver funções para exportar.
FunctionsToExport = 'Show-HzBanner', 'ConvertTo-HzTamanho', 'Get-HzStatusDisco', 
               'Get-HzSystemInfo', 'Test-HzNetwork', 'Get-HzPendingReboot', 
               'Get-HzStartupApp', 'Clear-HzTempFile', 'New-HzReport'

# Os cmdlets a serem exportados deste módulo, para melhor desempenho, não usam curingas e não excluem a entrada, usem uma matriz vazia se não houver cmdlets para exportar.
CmdletsToExport = @()

# Variáveis a serem exportadas deste módulo
# VariablesToExport = @()

# Aliases a serem exportados deste módulo, para melhor desempenho, não usam curingas e não excluem a entrada, usem uma matriz vazia se não houver aliases para exportar.
AliasesToExport = @()

# Recursos DSC a serem exportados deste módulo
# DscResourcesToExport = @()

# Lista de todos os módulos empacotados com este módulo
# ModuleList = @()

# Lista de todos os arquivos empacotados com este módulo
# FileList = @()

# Dados privados a serem passados para o módulo especificado em RootModule/ModuleToProcess. Isso também pode conter uma tabela de hash PSData com metadados de módulo adicionais usados pelo PowerShell.
PrivateData = @{

    PSData = @{

        # Marcas aplicadas a este módulo. Elas ajudam na descoberta de módulos em galerias online.
        Tags = 'Windows', 'HelpDesk', 'Diagnostico', 'Suporte', 'Manutencao'

        # Uma URL para a licença deste módulo.
        LicenseUri = 'https://github.com/Hzzz300/hzzzz-toolkit/blob/main/LICENSE'

        # Uma URL para o site principal deste projeto.
        ProjectUri = 'https://github.com/Hzzz300/hzzzz-toolkit'

        # Uma URL para um ícone que representa este módulo.
        # IconUri = ''

        # ReleaseNotes deste módulo
        # ReleaseNotes = ''

        # Cadeia de caracteres de pré-lançamento deste módulo
        # Prerelease = ''

        # Sinalizador para indicar se o módulo requer aceitação explícita do usuário para instalar/atualizar/salvar
        # RequireLicenseAcceptance = $false

        # Módulos dependentes externos deste módulo
        # ExternalModuleDependencies = @()

    } # Fim da tabela de hash PSData

} # Fim da tabela de hash PrivateData

# URI de HelpInfo deste módulo
# HelpInfoURI = ''

# Prefixo padrão para comandos exportados deste módulo. Substitua o prefixo padrão usando Import-Module -Prefix.
# DefaultCommandPrefix = ''

}

