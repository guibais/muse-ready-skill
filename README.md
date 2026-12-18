# muse-ready-skill

Uma **Agent Skill** reutilizável que ensina IAs de desenvolvimento (Claude Code, Cursor, Codex, Antigravity, etc.) a auditar e refatorar aplicações **web** (React, Next.js, Vue, HTML) e **mobile** (React Native / Expo) para que agentes pessoais de IA — como o **Muse da Meta** — consigam ler a **Árvore de Acessibilidade**, entender a interface e executar ações com confiabilidade.

> Interface boa para leitor de tela é interface boa para agente. A skill trata acessibilidade semântica como a API que o agente usa para operar o seu app.

## Estrutura

```text
muse-ready-skill/
├── README.md
└── skills/
    └── muse-ready/
        ├── SKILL.md                     # instruções principais (frontmatter + fluxo)
        ├── references/
        │   ├── web-accessibility.md     # padrões web: roles, nomes, estados, ARIA
        │   ├── react-native-expo.md     # padrões RN/Expo: accessibility* props
        │   └── checklist-audit.md       # checklist P0/P1/P2 para auditoria
        └── scripts/
            └── audit-a11y.sh            # varredura heurística de suspeitos
```

## Instalação

### Claude Code

```bash
# por usuário (vale para todos os projetos)
mkdir -p ~/.claude/skills && cp -R skills/muse-ready ~/.claude/skills/

# ou por projeto
mkdir -p .claude/skills && cp -R /caminho/muse-ready-skill/skills/muse-ready .claude/skills/
```

Depois peça: *"audite este app com a skill muse-ready"*.

### Cursor / Codex / Antigravity / outras

Essas ferramentas leem instruções de arquivos do projeto (`AGENTS.md`, `.cursor/rules/`, etc.). Copie a pasta `skills/muse-ready` para o projeto e referencie-a:

```markdown
<!-- AGENTS.md ou .cursor/rules/muse-ready.mdc -->
Ao trabalhar em acessibilidade ou prontidão para agentes de IA, siga
skills/muse-ready/SKILL.md e as referências em skills/muse-ready/references/.
```

## Uso rápido do script

```bash
bash skills/muse-ready/scripts/audit-a11y.sh /caminho/do/projeto
```

Lista suspeitos por categoria (`arquivo:linha`) e um resumo. Saída com código `1` se houver achados — útil em CI como aviso. É heurístico (grep): confirme cada achado no código.

## Licença

Uso privado.
