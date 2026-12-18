# Web: padrões para a Árvore de Acessibilidade

Vale para HTML puro, React, Next.js, Vue/Nuxt, Svelte. Exemplos em JSX; em Vue troque `className`→`class`, `onClick`→`@click`, `htmlFor`→`for`.

## 1. Role: use o elemento certo

| Intenção | Use | Evite |
|---|---|---|
| Executar ação na página | `<button type="button">` | `<div onClick>` |
| Ir para outra URL/rota | `<a href>` / `<Link href>` | `<button onClick={() => router.push()}>` |
| Enviar formulário | `<button type="submit">` dentro de `<form>` | `div` com `onClick={submit}` |
| Liga/desliga | `<button aria-pressed>` ou `<input type="checkbox" role="switch">` | `div` que só troca cor |
| Escolha única | `<input type="radio">` em `<fieldset>` | cards clicáveis sem role |
| Seleção em lista | `<select>` ou combobox ARIA completo | dropdown de `div`s |

Se for **obrigatório** manter um `div` clicável:

```jsx
<div
  role="button"
  tabIndex={0}
  onClick={onDelete}
  onKeyDown={(e) => (e.key === 'Enter' || e.key === ' ') && (e.preventDefault(), onDelete())}
  aria-label={`Excluir pedido ${order.id}`}
/>
```

…mas prefira `<button>` com estilos resetados.

## 2. Nome acessível

Ordem de cálculo (simplificada): `aria-labelledby` → `aria-label` → `<label>`/conteúdo de texto → `title`/`alt`.

```jsx
// Ícone sozinho → precisa de nome
<button aria-label="Fechar diálogo"><XIcon aria-hidden="true" /></button>

// Nome único quando há repetição em lista
<button aria-label={`Adicionar ${product.name} ao carrinho`}>Adicionar</button>

// Imagens
<img src={logo} alt="Acme" />          // informativa
<img src={divider} alt="" />            // decorativa
```

- Nomes devem ser **únicos dentro da tela** para a mesma role. "Editar" ×20 → "Editar endereço Casa".
- Prefira texto visível; use `aria-describedby` para detalhes extras (preço, prazo), não para o nome.
- `aria-label` substitui o texto interno — mantenha-os coerentes (o agente pode ver a tela e ler a árvore).

## 3. Formulários

```jsx
<label htmlFor="email">E-mail</label>
<input
  id="email"
  type="email"
  name="email"
  autoComplete="email"
  required
  aria-invalid={!!errors.email}
  aria-describedby={errors.email ? 'email-error' : undefined}
/>
{errors.email && <p id="email-error" role="alert">{errors.email}</p>}
```

- Sempre `<label>` (ou `aria-label`); `placeholder` não é nome.
- `type`, `name`, `autoComplete`, `inputMode` corretos: agentes usam isso para saber o que preencher.
- Grupos (`radio`, `checkbox`) em `<fieldset><legend>`.
- Botão de envio com verbo claro: "Criar conta", não "OK".
- Em React use `useId()` para ids estáveis.

## 4. Estados

| Estado | Atributo |
|---|---|
| Expandido/recolhido (accordion, menu) | `aria-expanded` + `aria-controls` |
| Selecionado (tabs, opções) | `aria-selected` |
| Ligado (toggle) | `aria-pressed` ou `aria-checked` |
| Página/item atual na navegação | `aria-current="page"` |
| Desabilitado | `disabled` (nativo) ou `aria-disabled="true"` (se precisa continuar focável) |
| Carregando | `aria-busy="true"` no contêiner |
| Inválido | `aria-invalid="true"` |

Regra: se uma classe CSS muda para mostrar estado, o atributo muda junto.

## 5. Estrutura e landmarks

```html
<header>…</header>
<nav aria-label="Principal">…</nav>
<main>
  <h1>Carrinho</h1>
  <section aria-labelledby="resumo-h"><h2 id="resumo-h">Resumo</h2>…</section>
</main>
<footer>…</footer>
```

- Um `<h1>` por página; headings sem pular níveis.
- Múltiplos `<nav>` → cada um com `aria-label` distinto.
- Listas reais com `<ul>/<ol>/<li>`; tabelas de dados com `<table>`, `<th scope>`.
- `<html lang="pt-BR">` e `<title>` descritivo por rota (Next: `metadata.title`; Vue: `useHead`).

## 6. Diálogos, menus e widgets compostos

- Modal: `<dialog>` nativo (`showModal()`) ou `role="dialog" aria-modal="true" aria-labelledby`. Foco entra no modal, fica preso, volta ao gatilho ao fechar; `Esc` fecha.
- Prefira bibliotecas que já implementam padrões ARIA (Radix, React Aria, Headless UI, Reka/Radix Vue, Ark UI) a widgets feitos à mão.
- Tabs: `role="tablist"` / `tab` / `tabpanel` com `aria-selected` e `aria-controls`.
- Menus de contexto e tooltips **não** podem ser o único caminho para uma ação.

## 7. Conteúdo dinâmico

```jsx
<div role="status" aria-live="polite">{saved && 'Alterações salvas'}</div>
<div role="alert">{fatalError}</div>
```

- A região live deve existir no DOM **antes** da mensagem aparecer.
- Após navegação SPA, mova o foco para o `<h1>` ou anuncie o novo título (Next App Router já anuncia rotas; confira).
- Scroll infinito: ofereça "Carregar mais" como botão ou paginação.

## 8. Foco e teclado

- Tudo que é clicável é alcançável por `Tab` e ativável por `Enter`/`Espaço`.
- Nunca `outline: none` sem `:focus-visible` substituto.
- `tabIndex` > 0 é proibido; use a ordem do DOM.
- Ordem do DOM = ordem visual (cuidado com `order`, `flex-direction: row-reverse`, `position: absolute`).

## 9. Esconder corretamente

| Objetivo | Técnica |
|---|---|
| Esconder de todos | `hidden` / `display:none` |
| Esconder só visualmente (fica na árvore) | classe `sr-only` |
| Esconder só da árvore (decorativo) | `aria-hidden="true"` — nunca em elemento focável |
| Inerte (fundo de modal) | atributo `inert` |

## 10. Canvas, gráficos e mapas

Conteúdo em `<canvas>`/WebGL/SVG complexo é invisível para a árvore. Forneça alternativa: tabela de dados, `aria-label` resumindo, ou controles DOM equivalentes para cada ação possível no canvas.

## 11. Seletores estáveis (bônus para agentes)

- Mantenha `data-testid` estáveis em ações críticas; não gere classes/ids aleatórios em elementos que agentes precisam achar.
- Textos de botão estáveis entre deploys ajudam agentes que memorizam fluxos.

## Ferramentas

- `eslint-plugin-jsx-a11y` (React/Next — `next/core-web-vitals` já inclui parte), `eslint-plugin-vuejs-accessibility`.
- `@axe-core/playwright`, `@axe-core/react`, `npx @axe-core/cli <url>`, Lighthouse.
- Playwright `page.getByRole(...)` e `expect(page).toMatchAriaSnapshot()` para travar a árvore em testes.
