<div align="center">

```
  ██╗  ██╗███████╗███████╗███████╗███████╗
  ██║  ██║╚══███╔╝╚══███╔╝╚══███╔╝╚══███╔╝
  ███████║  ███╔╝   ███╔╝   ███╔╝   ███╔╝
  ██╔══██║ ███╔╝   ███╔╝   ███╔╝   ███╔╝
  ██║  ██║███████╗███████╗███████╗███████╗
  ╚═╝  ╚═╝╚══════╝╚══════╝╚══════╝╚══════╝  toolkit
```

**Diagnóstico e manutenção SEGURA de PCs Windows, em PowerShell.**

[![CI](https://github.com/Hzzz300/hzzzz-toolkit/actions/workflows/ci.yml/badge.svg)](https://github.com/Hzzz300/hzzzz-toolkit/actions/workflows/ci.yml)
![PowerShell](https://img.shields.io/badge/PowerShell-5.1%20%7C%207%2B-6d28d9?logo=powershell&logoColor=white)
![Windows](https://img.shields.io/badge/Windows-10%20%7C%2011-a855f7?logo=windows&logoColor=white)
![Testes](https://img.shields.io/badge/Pester-15%20testes-ec4899)
![Licença](https://img.shields.io/badge/licen%C3%A7a-MIT-8b5cf6)
![Status](https://img.shields.io/badge/status-v1.0%20est%C3%A1vel-4ade80)

</div>

---

## 💡 O problema

No suporte de TI, os mesmos chamados se repetem: *"o PC está lento"*, *"estou sem internet"*, *"o disco está cheio"*. O **hzzzz-toolkit** junta, em comandos simples, o roteiro de diagnóstico que um técnico faria à mão, com **segurança em primeiro lugar**:

- 🔍 **Somente leitura por padrão**: diagnosticar nunca altera nada.
- 🛡️ **Tudo que altera o sistema suporta `-WhatIf` e `-Confirm`**: você vê antes o que será feito.
- 🧾 **Relatório HTML** pronto para anexar no chamado.

## ⚡ Comandos

| Comando | O que faz |
|---|---|
| `Get-HzSystemInfo` | SO, CPU, RAM, uptime e saúde dos discos (OK / ATENÇÃO / CRÍTICO) |
| `Test-HzNetwork` | Diagnóstico de rede **em camadas**: IP → gateway → internet → DNS → proxy |
| `Get-HzPendingReboot` | Verifica se o Windows aguarda reinicialização |
| `Get-HzStartupApp` | Programas que iniciam com o Windows (causa comum de lentidão) |
| `Clear-HzTempFile` | Remove temporários antigos (**suporta `-WhatIf`**, ignora arquivos em uso) |
| `New-HzReport` | Gera o relatório HTML completo (tema escuro/roxo) |

## 🖼️ Relatório gerado

<p align="center"><img src="docs/relatorio.png" alt="Relatório HTML do hzzzz-toolkit" width="85%"/></p>

> Exemplo com dados fictícios: disco C: crítico e falha de DNS detectada na camada 4.

## 🚀 Uso rápido

```powershell
git clone https://github.com/Hzzz300/hzzzz-toolkit.git
Import-Module .\hzzzz-toolkit\HzzzzToolkit\HzzzzToolkit.psd1

Show-HzBanner
Test-HzNetwork | Format-Table
Clear-HzTempFile -WhatIf                # simula a limpeza
New-HzReport -Abrir                     # gera e abre o relatório
```

## 🌐 Diagnóstico de rede em camadas

O `Test-HzNetwork` segue a lógica do **modelo OSI**: se uma camada falha, as de cima também falham. Por isso o primeiro ✖ mostra onde está o problema.

```text
Etapa                        Ok Detalhe
-----                        -- -------
1. Placa de rede / IP      True Ethernet: 192.168.15.5
2. Gateway (roteador)      True 192.168.15.1
3. Internet (IP externo)   True 1.1.1.1
4. DNS (resolução de nome) True www.microsoft.com → 23.201.217.217
5. Proxy do usuário        True Desativado
```

| Falhou em… | Provável causa |
|---|---|
| 1 (IP `169.254.x.x`) | DHCP não respondeu: cabo, Wi-Fi ou servidor DHCP |
| 2 | Roteador/switch, VLAN ou cabo |
| 3 | Link do provedor, firewall |
| 4 (mas 3 ok) | **DNS**: o clássico "pinga o IP mas não abre o site" |

## 🛡️ Segurança

- `Clear-HzTempFile` só toca em arquivos **com mais de N dias** nas pastas `TEMP` (usuário, e Windows se for admin).
- Arquivos em uso são **ignorados**, nunca forçados.
- Nenhum comando desativa serviços, mexe em registro de sistema ou baixa nada da internet.
- O relatório **escapa HTML** (testado) para não executar conteúdo malicioso.

## 🧪 Qualidade

```powershell
Install-Module Pester, PSScriptAnalyzer -Scope CurrentUser
Invoke-Pester .\tests                                     # 15 testes
Invoke-ScriptAnalyzer .\HzzzzToolkit -Recurse             # 0 avisos
```

O CI roda os testes e o analisador a cada push no **Windows** (PowerShell 7 e Windows PowerShell 5.1).

## 📚 O que aprendi

- **Funções avançadas de PowerShell** (`[CmdletBinding(SupportsShouldProcess)]`) para ter `-WhatIf` e `-Confirm` de graça.
- **Diagnóstico em camadas** transformado em código: o mesmo raciocínio do atendimento N1, só que repetível.
- **Testes com Pester** e **análise estática com PSScriptAnalyzer**, rodando no CI em Windows PowerShell 5.1 e PowerShell 7.
- **Segurança em relatório HTML**: escapar o conteúdo para não executar nada vindo da máquina analisada.

## 📌 Status

✅ **v1.0.0 estável** (nov/2026), com CI verde. Próximas funções no roadmap abaixo.

## 🗺️ Roadmap
- [ ] Verificação de Windows Update e drivers desatualizados
- [ ] Coleta remota (vários PCs) via `Invoke-Command`
- [ ] Exportar o relatório também em JSON (integração com chamados)
- [ ] Publicar no PowerShell Gallery

## 📜 História
Nasceu dos meus antigos scripts `.BAT` de manutenção ("Hzzzz"), reescritos em PowerShell com boas práticas: funções avançadas, `-WhatIf`, testes automatizados e análise estática.

---
<div align="center">Feito por <a href="https://github.com/Hzzz300">Patryck Hartz</a> 💜 · Suporte de TI → Cloud</div>
