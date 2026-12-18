# Checklist de auditoria Muse-Ready

Marque por tela/fluxo. Comece pelos fluxos que um agente executaria em nome do usuário (login, busca, carrinho/checkout, agendamento, formulários, configurações).

Legenda: **P0** bloqueia o agente · **P1** confunde o agente · **P2** atrito.

## A. Identificação de controles

- [ ] **P0** Todo elemento clicável tem role nativo correto (`button`, `link`, `checkbox`…). Web: sem `onClick` em `div/span/img/li` sem role. RN: todo `Pressable/Touchable*` tem `accessibilityRole`.
- [ ] **P0** Todo controle tem nome acessível não vazio (ícones incluídos).
- [ ] **P1** Nomes são únicos na tela para a mesma role ("Editar endereço Casa", não "Editar" ×N).
- [ ] **P1** Nome acessível é coerente com o texto visível.
- [ ] **P1** Links navegam (`href`); botões executam ações. Nada de `<a>` sem `href`.
- [ ] **P2** Textos de ação usam verbo + objeto ("Finalizar compra", "Salvar endereço").

## B. Estado e valor

- [ ] **P1** Toggles/switches expõem ligado/desligado (`aria-pressed`/`aria-checked`/`accessibilityState.checked`).
- [ ] **P1** Accordions/menus expõem `expanded`.
- [ ] **P1** Tabs/opções expõem `selected`; navegação expõe `aria-current`.
- [ ] **P1** Desabilitado é exposto (`disabled`/`accessibilityState.disabled`), não só visual.
- [ ] **P1** Sliders/progresso expõem valor (`aria-valuenow`/`accessibilityValue`).
- [ ] **P2** Carregamento expõe `busy`.

## C. Formulários

- [ ] **P0** Todo campo tem label (não só placeholder).
- [ ] **P1** Tipo e `autoComplete` corretos (e-mail, telefone, CEP, cartão, senha nova vs atual).
- [ ] **P1** Erros associados ao campo (`aria-describedby` + `aria-invalid`) e anunciados.
- [ ] **P1** Campos obrigatórios marcados (`required`/`aria-required`).
- [ ] **P1** Radios/checkboxes agrupados com legenda (`fieldset/legend` ou `radiogroup` com nome).
- [ ] **P2** Botão de envio com nome específico; envio funciona com `Enter` (web).

## D. Ações sem atalhos invisíveis

- [ ] **P0** Nenhuma ação depende só de hover, long-press, swipe, drag, duplo toque ou gesto.
- [ ] **P0** Ações em menus de contexto/tooltips têm caminho alternativo visível.
- [ ] **P1** Ações destrutivas ou de pagamento têm confirmação nomeada ("Confirmar exclusão").
- [ ] **P1** Drag-and-drop tem alternativa (botões "Mover para cima/baixo", select de destino).

## E. Estrutura e navegação

- [ ] **P1** Cada tela tem título único (`<title>`/`h1` no web; `headerTitle`/`role="header"` no mobile).
- [ ] **P1** Ordem de leitura/foco segue a ordem visual.
- [ ] **P2** Landmarks presentes (`header`, `nav` com label, `main`, `footer`).
- [ ] **P2** Headings em hierarquia sem saltos.
- [ ] **P2** `<html lang>` definido.
- [ ] **P2** Cards com vários textos agrupados em um nó (RN `accessible`), sem esconder botões internos.

## F. Diálogos e sobreposições

- [ ] **P0** Modais prendem o foco/árvore (`aria-modal`, `inert`, `accessibilityViewIsModal`).
- [ ] **P1** Modal tem nome (`aria-labelledby`) e botão "Fechar" nomeado.
- [ ] **P1** Foco volta ao gatilho ao fechar; `Esc` fecha (web).
- [ ] **P2** Banners de cookies/consentimento acessíveis e com botões nomeados.

## G. Feedback assíncrono

- [ ] **P1** Sucesso/erro após ação é anunciado (`role="status"`/`alert`, `aria-live`, `announceForAccessibility`).
- [ ] **P1** Após navegação SPA, foco ou anúncio indica a nova tela.
- [ ] **P2** Toasts permanecem tempo suficiente ou ficam numa região consultável.

## H. Conteúdo não textual

- [ ] **P0** Informação essencial não está só em imagem, canvas, vídeo ou cor.
- [ ] **P1** Imagens informativas com `alt`/`accessibilityLabel`; decorativas escondidas.
- [ ] **P1** Gráficos têm resumo textual ou tabela.

## I. Teclado e foco (web)

- [ ] **P0** Tudo interativo alcançável via `Tab` e acionável via `Enter`/`Espaço`.
- [ ] **P1** Indicador de foco visível (`:focus-visible`).
- [ ] **P1** Sem `tabIndex` positivo; sem `aria-hidden` em focáveis.

## J. Estabilidade para automação

- [ ] **P2** `data-testid`/`testID` estáveis em ações críticas.
- [ ] **P2** Ids/classes não aleatórios em controles-chave.
- [ ] **P2** Listas longas têm busca/filtro/paginação.

## Teste final "modo agente"

Para cada fluxo crítico, descreva os passos apenas como `role "nome"`:

```text
Login:    textbox "E-mail" → textbox "Senha" → button "Entrar" → heading "Início"
Checkout: button "Adicionar Tênis Azul ao carrinho" → link "Carrinho (1)" → button "Finalizar compra" → status "Pedido confirmado"
```

Se algum passo precisar de coordenada, seletor CSS, índice ("o terceiro botão") ou gesto, o fluxo **não** está Muse-Ready.
