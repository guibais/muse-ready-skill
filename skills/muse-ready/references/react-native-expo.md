# React Native / Expo: padrões para a Árvore de Acessibilidade

No mobile, agentes leem a árvore nativa (UIAccessibility no iOS, AccessibilityNodeInfo no Android). O React Native mapeia as props abaixo para essas APIs. RN ≥ 0.71 também aceita props estilo ARIA (`role`, `aria-label`, `aria-checked`…); escolha **um** estilo por projeto e seja consistente.

## 1. Props essenciais

| Prop | Para quê | Exemplo |
|---|---|---|
| `accessible` | Agrupa filhos em um único nó | `accessible` em cards clicáveis |
| `accessibilityRole` / `role` | O que é | `"button"`, `"link"`, `"header"`, `"switch"`, `"checkbox"`, `"tab"`, `"search"`, `"image"`, `"adjustable"` |
| `accessibilityLabel` / `aria-label` | Nome | `"Excluir pedido 1042"` |
| `accessibilityHint` | O que acontece (curto) | `"Abre a tela de pagamento"` |
| `accessibilityState` | Estado | `{ disabled, selected, checked, busy, expanded }` |
| `accessibilityValue` | Valor de sliders/progresso | `{ min: 0, max: 100, now: 40 }` ou `{ text: '40%' }` |
| `accessibilityActions` + `onAccessibilityAction` | Ações alternativas a gestos | swipe-to-delete, long-press |
| `testID` | Seletor estável (vira `resource-id`/`accessibilityIdentifier`) | `"checkout-submit"` |

## 2. Botões e toques

```tsx
<Pressable
  onPress={onDelete}
  accessibilityRole="button"
  accessibilityLabel={`Excluir pedido ${order.id}`}
  accessibilityState={{ disabled: isDeleting, busy: isDeleting }}
  disabled={isDeleting}
  hitSlop={8}
  testID={`order-delete-${order.id}`}
>
  <TrashIcon />
</Pressable>
```

- Todo `Pressable`/`TouchableOpacity`/`TouchableHighlight` precisa de `accessibilityRole`.
- Se o filho é ícone/imagem, `accessibilityLabel` é obrigatório.
- Área de toque mínima 44×44 pt (iOS) / 48×48 dp (Android) — use `hitSlop`.
- Navegação → `accessibilityRole="link"` ou `"button"` com label que diga o destino.

## 3. Agrupamento (o problema nº 1 em RN)

Um card com vários `<Text>` vira vários nós soltos. Agrupe:

```tsx
<Pressable
  accessible
  accessibilityRole="button"
  accessibilityLabel={`${product.name}, ${formatPrice(product.price)}, ${product.stock} em estoque`}
  onPress={() => open(product.id)}
>
  <Text>{product.name}</Text>
  <Text>{formatPrice(product.price)}</Text>
</Pressable>
```

- Botões **dentro** de um card agrupado ficam inacessíveis. Nesse caso não agrupe o card; exponha cada botão, ou use `accessibilityActions` no card:

```tsx
<View
  accessible
  accessibilityLabel={product.name}
  accessibilityActions={[{ name: 'activate' }, { name: 'favorite', label: 'Favoritar' }]}
  onAccessibilityAction={(e) => e.nativeEvent.actionName === 'favorite' ? fav() : open()}
/>
```

## 4. Gestos → ações explícitas

Swipe, long-press, pinch e drag são invisíveis para agentes. Para cada gesto ofereça:

- um botão visível equivalente (preferido), **ou**
- `accessibilityActions` com `label` claro (`"Excluir"`, `"Arquivar"`).

Para `adjustable` (sliders, steppers), trate `increment`/`decrement`.

## 5. Formulários

```tsx
<Text nativeID="emailLabel">E-mail</Text>
<TextInput
  accessibilityLabelledBy="emailLabel"   // Android
  accessibilityLabel="E-mail"            // iOS (e fallback)
  autoComplete="email"
  textContentType="emailAddress"
  keyboardType="email-address"
  inputMode="email"
  aria-invalid={!!error}
/>
{error && <Text accessibilityRole="alert" accessibilityLiveRegion="polite">{error}</Text>}
```

- `placeholder` não é label.
- `autoComplete`/`textContentType` ajudam agentes e o preenchimento automático.
- Ao falhar validação, anuncie e mova o foco ao primeiro erro (`AccessibilityInfo.setAccessibilityFocus(findNodeHandle(ref))`).

## 6. Estrutura e cabeçalhos

- Títulos de tela/seção: `<Text accessibilityRole="header">`.
- Header da navegação (React Navigation / Expo Router) já expõe título; defina `title`/`headerTitle` em cada tela — agentes usam para saber onde estão.
- Tabs: `tabBarAccessibilityLabel` e `tabBarButtonTestID` em `screenOptions`.
- Botão voltar customizado: `accessibilityLabel="Voltar"`.

## 7. Conteúdo dinâmico

```ts
import { AccessibilityInfo } from 'react-native';
AccessibilityInfo.announceForAccessibility('Pedido enviado');
```

- Android: `accessibilityLiveRegion="polite" | "assertive"` em `Text`/`View` que mudam.
- Loading: `ActivityIndicator` com `accessibilityLabel="Carregando pedidos"`; contêiner com `accessibilityState={{ busy: true }}`.

## 8. Modais e sobreposições

- `<Modal>` nativo já isola o foco. Em bottom sheets/overlays customizados: `accessibilityViewIsModal` (iOS) no conteúdo e `importantForAccessibility="no-hide-descendants"` (Android) no fundo.
- Sempre um botão "Fechar" nomeado — não só tocar fora ou arrastar.

## 9. Esconder corretamente

| Objetivo | Técnica |
|---|---|
| Decorativo | `accessible={false}` + `importantForAccessibility="no"` / `accessibilityElementsHidden` (iOS) ou `aria-hidden` |
| Esconder subárvore | `importantForAccessibility="no-hide-descendants"` (Android) + `accessibilityElementsHidden` (iOS) |

Nunca esconda algo interativo.

## 10. Imagens e ícones

- `<Image accessibilityRole="image" accessibilityLabel="Foto do produto: tênis azul">`; decorativa → `accessible={false}`.
- `expo-image`: mesmas props (`accessibilityLabel`, `accessible`).
- Ícones de `@expo/vector-icons` não têm nome: o nome vai no `Pressable` pai.

## 11. Listas

- `FlatList`/`FlashList`: cada item com label agrupado e `testID` estável (`item-${id}`).
- Ofereça busca/filtro; agentes não rolam bem listas enormes.

## 12. Web via react-native-web / Expo Web

As props acima viram ARIA no DOM. Confira também `references/web-accessibility.md` e evite `onPress` em `View` sem role (vira `div` clicável).

## Ferramentas

- `eslint-plugin-react-native-a11y`.
- `@testing-library/react-native`: `screen.getByRole('button', { name: 'Excluir pedido 1042' })`.
- iOS: Xcode → Open Developer Tool → Accessibility Inspector; VoiceOver.
- Android: Accessibility Scanner, TalkBack, `adb shell uiautomator dump` para ver a árvore como um agente vê.
- Maestro/Detox com seletores por `id`(testID) e `text`.
