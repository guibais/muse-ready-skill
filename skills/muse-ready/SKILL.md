---
name: muse-ready
description: Audita e refatora apps web (React, Next.js, Vue, HTML) e mobile (React Native / Expo) para que agentes pessoais de IA — como o Muse da Meta, Claude, Gemini ou Operator — consigam ler a Árvore de Acessibilidade, entender a interface e executar ações com confiabilidade. Use quando o usuário pedir para deixar um app "agent-ready", "muse-ready", "legível por agentes de IA", melhorar a acessibilidade semântica, revisar roles/labels/aria, ou auditar a árvore de acessibilidade de telas e componentes.
---

# Muse-Ready: interfaces que agentes de IA conseguem operar

Agentes pessoais de IA (Muse da Meta e similares) não "veem" a tela como uma pessoa. Eles leem, principalmente, a **Árvore de Acessibilidade** — a mesma estrutura usada por leitores de tela — e às vezes a combinam com capturas de tela. Cada nó tem **role** (o que é), **name** (como se chama), **state/value** (como está) e **ações** possíveis. Se esses quatro campos estão errados ou vazios, o agente adivinha, clica no lugar errado ou desiste.

**Não é só para o Muse.** O nome é uma referência, não um limite: as mesmas regras valem para qualquer IA agêntica que navega interfaces em nome do usuário — agentes de navegador e de computer use (Claude, ChatGPT agent / Operator, Gemini, Copilot), assistentes que operam apps nativos no celular e frameworks de automação (Playwright, Maestro). Uns leem a árvore, outros o DOM, outros capturas de tela, mas todos acertam mais quando cada controle expõe role, nome, estado e um caminho determinístico de ação. De quebra, usuários de leitores de tela também ganham.

O objetivo desta skill é que cada elemento interativo responda, sem ambiguidade, a quatro perguntas:

1. **O que é?** → role nativo correto (`button`, `link`, `textbox`, `checkbox`, `tab`…).
2. **Como se chama?** → nome acessível único e descritivo na tela ("Excluir pedido #1042", não "Excluir").
3. **Em que estado está?** → `checked`, `expanded`, `selected`, `disabled`, `busy`, valor atual.
4. **O que aconteceu depois da ação?** → mudança anunciada (região live, foco movido, mensagem de erro associada).

## Quando usar

- Pedidos como "deixe o app pronto para agentes", "muse-ready", "agent-friendly", "melhorar acessibilidade semântica", "auditar a11y".
- Antes de lançar fluxos críticos (checkout, cadastro, agendamento, busca) que um agente pode executar em nome do usuário.
- Ao revisar PRs que adicionam componentes interativos customizados.

## Fluxo de trabalho

### 1. Detectar a stack

Leia `package.json` (e `app.json`/`app.config.*` no Expo). Classifique:

| Sinal | Stack | Referência |
|---|---|---|
| `react-dom`, `next`, `vue`, `nuxt`, `svelte`, só `.html` | Web | `references/web-accessibility.md` |
| `react-native`, `expo` | Mobile | `references/react-native-expo.md` |
| Ambos (monorepo, `react-native-web`) | Os dois | ambas |

Carregue **apenas** a referência da stack detectada.

### 2. Rodar a auditoria estática

```bash
bash skills/muse-ready/scripts/audit-a11y.sh [diretório-do-projeto]
```

O script faz um varrimento heurístico (grep) e lista suspeitos por categoria, com `arquivo:linha`. Ele **não** substitui leitura de código: trate cada achado como candidato e confirme no contexto. Ferramentas reais, se o projeto já as tiver, têm prioridade: `eslint-plugin-jsx-a11y`, `eslint-plugin-vuejs-accessibility`, `@axe-core/*`, `eslint-plugin-react-native-a11y`, Lighthouse.

### 3. Auditar com o checklist

Percorra `references/checklist-audit.md` nas telas/fluxos mais importantes primeiro (os que um agente executaria: login, busca, carrinho, formulários, navegação). Classifique cada problema:

- **P0 — bloqueia o agente**: elemento clicável sem role ou sem nome; ação só via hover/gesto; formulário sem labels; modal que não prende o foco; conteúdo essencial só em imagem/canvas.
- **P1 — confunde o agente**: nomes duplicados ("Saiba mais" ×10); estado não exposto (toggle sem `aria-pressed`/`accessibilityState`); erros sem associação ao campo; ordem de leitura diferente da visual.
- **P2 — atrito**: landmarks ausentes; headings fora de ordem; IDs de teste instáveis; textos de botão genéricos.

### 4. Refatorar

Regras na ordem de preferência:

1. **HTML/componente nativo primeiro.** `<button>` > `<div role="button" tabIndex={0} onKeyDown=…>`. `Pressable` com `accessibilityRole` > `View` com `onTouchEnd`.
2. **ARIA só para preencher lacunas.** "No ARIA is better than bad ARIA": não adicione role que contradiz o elemento.
3. **Nomes vêm do texto visível** sempre que possível (`<label>`, conteúdo do botão). Use `aria-label`/`accessibilityLabel` para ícones e para desambiguar.
4. **Estado é dado, não estilo.** Se a cor muda para indicar seleção, o atributo de estado tem que mudar junto.
5. **Toda ação tem caminho determinístico**: clicável por role+nome, sem depender de hover, long-press, swipe ou coordenada.
6. **Mudanças assíncronas são anunciadas** (`aria-live`, `role="status"`/`alert`, `AccessibilityInfo.announceForAccessibility`).
7. **Não quebrar o visual nem testes.** Mantenha `data-testid`/`testID`; ao trocar `div` por `button`, resete estilos (`all: unset` ou classe utilitária) para não alterar o layout.

Prefira mudanças centralizadas: corrija o componente base (`Button`, `IconButton`, `Input`, `Modal`) em vez de cada uso. Se o projeto tiver design system, comece por ele.

### 5. Verificar

- **Web**: inspecione a árvore no Chrome DevTools → Elements → Accessibility (ative "full-page accessibility tree"), ou rode `npx @axe-core/cli <url>` / Lighthouse. Se houver Playwright: `await expect(page.getByRole('button', { name: 'Finalizar compra' })).toBeVisible()` — se `getByRole` acha o elemento, um agente também acha.
- **Mobile**: Accessibility Inspector (Xcode) no iOS, Accessibility Scanner / TalkBack no Android; em testes, `getByRole`/`getByLabelText` do `@testing-library/react-native`.
- Teste de fumaça "modo agente": para cada fluxo crítico, escreva a sequência de passos só com `role + nome` (ex.: `textbox "E-mail"` → `button "Entrar"`). Se algum passo exigir coordenada, seletor CSS ou "o terceiro ícone", ainda não está pronto.

### 6. Reportar

Entregue um relatório curto:

```markdown
## Auditoria Muse-Ready — <projeto>
Stack: <web|mobile|ambos>  •  Telas auditadas: <lista>

| Prioridade | Problema | Local | Correção |
|---|---|---|---|
| P0 | Ícone de lixeira sem nome | src/components/OrderRow.tsx:42 | aria-label="Excluir pedido {id}" |

Corrigido nesta sessão: N  •  Pendente: M (motivo)
Fluxos validados por role+nome: login ✅, checkout ⚠️ (passo 3)
```

## Anti-padrões a caçar sempre

- `onClick` em `div`/`span`/`img`/`li` sem role, `tabIndex` e teclado.
- `<a>` sem `href` usado como botão; `<button>` usado para navegar.
- Ícones (`<svg>`, `<Icon/>`, emoji) como único conteúdo de um controle.
- `placeholder` no lugar de `<label>`.
- `outline: none` sem substituto de foco.
- `aria-hidden="true"` em algo focável; `display:none` para "esconder só visualmente".
- Toasts/spinners sem região live; skeletons sem `aria-busy`.
- Listas infinitas/virtualizadas sem forma de alcançar itens (ofereça busca ou paginação).
- Ações destrutivas sem confirmação explícita nomeada (agentes precisam de um "Confirmar exclusão" claro).
- RN: `TouchableOpacity`/`Pressable` sem `accessibilityRole` e `accessibilityLabel` quando o filho é ícone; `accessible={false}` em contêineres clicáveis; texto dividido em vários `<Text>` que vira vários nós.

## Princípios de escopo

- Não reescreva telas inteiras; faça diffs mínimos e revisáveis.
- Não invente textos de negócio: se o nome correto de uma ação não for óbvio, pergunte ou deixe `TODO(a11y)`.
- Respeite o idioma da interface nos labels.
- Não adicione dependências sem necessidade; ESLint a11y plugins são a exceção recomendada (dev-only).
