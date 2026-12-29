# Hyprland Setup — Arch Linux

> ⚠️ **Em construção:** Este repositório está em desenvolvimento inicial. As configurações, guias detalhados e scripts de automação serão adicionados em breve.

Guia pessoal com arquivos de configuração (*dotfiles*), instruções de instalação e scripts `.sh` para configurar e replicar meu ambiente **Hyprland** no **Arch Linux**.

## Objetivo

Centralizar e automatizar todo o processo de setup do Hyprland após uma instalação limpa do Arch Linux, permitindo reproduzir o ambiente completo de forma rápida, organizada e documentada.

## O que você vai encontrar aqui

- **Guia de instalação:** Passo a passo completo com dependências, pacotes essenciais e recomendações pós-instalação.
- **Configurações (dotfiles):** Arquivos de configuração do Hyprland e dos componentes do ambiente (barra, launcher, notificações, terminal, tema, atalhos, etc.).
- **Scripts de automação (`.sh`):** Scripts para instalar pacotes, aplicar symlinks/cópias das configurações e preparar o sistema automaticamente.

## Estrutura planejada

```text
hyprland-setup-arch/
├── configs/        # Arquivos de configuração (dotfiles)
├── scripts/        # Scripts .sh de instalação e configuração
├── docs/           # Guias detalhados, atalhos e referências
└── README.md
```

## Pré-requisitos

- **Arch Linux** instalado e atualizado
- Acesso à internet
- `git` instalado

## Como usar

As instruções de execução dos scripts e instalação manual serão documentadas aqui assim que os primeiros módulos forem adicionados.

```bash
git clone git@github.com:guicoelhodev/hyprland-setup-arch.git
cd hyprland-setup-arch
```

## Roadmap

- [x] Criação do repositório e documentação inicial
- [ ] Documentar pacotes e dependências do ambiente
- [ ] Adicionar arquivos de configuração do Hyprland e utilitários
- [ ] Criar scripts `.sh` de instalação automatizada
- [ ] Adicionar guia de atalhos e capturas de tela do setup
