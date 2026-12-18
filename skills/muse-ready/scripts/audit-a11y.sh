#!/usr/bin/env bash
# audit-a11y.sh — varredura heurística de problemas de acessibilidade que
# atrapalham agentes de IA (Muse da Meta e similares) a ler a Árvore de
# Acessibilidade. Cobre web (HTML/JSX/TSX/Vue/Svelte/Astro) e React Native/Expo.
#
# Uso:   bash audit-a11y.sh [diretório]   (padrão: diretório atual)
# Env:   MAX=30       máximo de ocorrências listadas por regra
#        NO_COLOR=1   desativa cores
# Saída: 0 sem achados, 1 com achados, 2 erro de uso.
#
# É heurístico: cada achado é um CANDIDATO. Confirme no código antes de mudar.

set -euo pipefail

ROOT="${1:-.}"
MAX="${MAX:-30}"
[ -d "$ROOT" ] || { echo "Diretório não encontrado: $ROOT" >&2; exit 2; }

if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
  B=$'\033[1m'; R=$'\033[31m'; Y=$'\033[33m'; C=$'\033[36m'; G=$'\033[32m'; N=$'\033[0m'
else
  B=''; R=''; Y=''; C=''; G=''; N=''
fi

FILES="$(mktemp)"
trap 'rm -f "$FILES"' EXIT

find "$ROOT" \
  \( -name node_modules -o -name .git -o -name .next -o -name .nuxt -o -name .expo \
     -o -name dist -o -name build -o -name out -o -name coverage -o -name .turbo \
     -o -name ios -o -name android -o -name vendor -o -name storybook-static \) -prune -o \
  -type f \( -name '*.html' -o -name '*.jsx' -o -name '*.tsx' -o -name '*.js' \
     -o -name '*.vue' -o -name '*.svelte' -o -name '*.astro' \) \
  ! -name '*.min.js' ! -name '*.test.*' ! -name '*.spec.*' ! -name '*.stories.*' \
  -print0 > "$FILES"

if [ ! -s "$FILES" ]; then
  echo "Nenhum arquivo de interface encontrado em $ROOT"; exit 0
fi

TOTAL=0
P0=0; P1=0; P2=0

# Imprime o resultado de uma regra a partir das linhas "arquivo:linha: trecho".
report() {
  local prio="$1" title="$2" fix="$3" results="$4" count color
  [ -z "$results" ] && return 0
  count=$(printf '%s\n' "$results" | wc -l | tr -d ' ')
  TOTAL=$((TOTAL + count))
  case "$prio" in
    P0) P0=$((P0 + count)); color="$R" ;;
    P1) P1=$((P1 + count)); color="$Y" ;;
    *)  P2=$((P2 + count)); color="$C" ;;
  esac
  printf '\n%s[%s]%s %s%s%s (%s)\n' "$color" "$prio" "$N" "$B" "$title" "$N" "$count"
  printf '      ↳ %s\n' "$fix"
  printf '%s\n' "$results" | head -n "$MAX" | sed 's/^/      /'
  [ "$count" -gt "$MAX" ] && printf '      … e mais %s\n' "$((count - MAX))"
  return 0
}

# Regra por TAG (multilinha): acha tags que casam TAG_RE, contêm MUST_RE
# (opcional) e NÃO contêm REQ_RE.
tag_rule() {
  local tag_re="$1" req_re="$2" must_re="${3:-}"
  # Padrões via ambiente: "awk -v" processaria as barras invertidas (\{ viraria {).
  TAG_RE="$tag_re" REQ_RE="$req_re" MUST_RE="$must_re" xargs -0 awk '
    BEGIN { tagre = ENVIRON["TAG_RE"]; reqre = ENVIRON["REQ_RE"]; mustre = ENVIRON["MUST_RE"] }
    function finish(tag,   first) {
      if ((mustre == "" || tag ~ mustre) && tag !~ reqre) {
        first = tag; sub(/\n.*/, "", first); gsub(/^[ \t]+/, "", first)
        if (length(first) > 110) first = substr(first, 1, 107) "..."
        printf "%s:%d: %s\n", FILENAME, start, first
      }
    }
    # Procura o ">" que fecha a tag, ignorando { } e strings. Retorna posição ou 0.
    function close_pos(s,   i, ch, depth, q, prev) {
      depth = 0; q = ""; prev = ""
      for (i = 2; i <= length(s); i++) {
        ch = substr(s, i, 1)
        if (q != "") { if (ch == q) q = "" }
        else if (ch == "{") depth++
        else if (ch == "}") depth--
        else if (depth == 0 && (ch == "\"" || ch == "\x27")) q = ch
        else if (depth == 0 && ch == ">" && prev != "=") return i
        prev = ch
      }
      return 0
    }
    FNR == 1 { buf = ""; intag = 0 }
    {
      if (intag) { buf = buf "\n" $0; lines++ } else rest = $0
      while (1) {
        if (!intag) {
          if (!match(rest, tagre)) break
          buf = substr(rest, RSTART); intag = 1; start = FNR; lines = 0
        }
        p = close_pos(buf)
        if (p == 0) { if (lines > 40) intag = 0; break }
        finish(substr(buf, 1, p)); intag = 0
        if (lines > 0) break   # só reanalisa o resto quando a tag está nesta linha
        rest = substr(buf, p + 1)
      }
    }
  ' < "$FILES" 2>/dev/null || true
}

# Regra por LINHA: casa LINE_RE e não casa EXCL_RE (opcional).
line_rule() {
  local line_re="$1" excl_re="${2:-}"
  xargs -0 grep -nHE -- "$line_re" < "$FILES" 2>/dev/null \
    | { if [ -n "$excl_re" ]; then grep -vE -- "$excl_re"; else cat; fi; } \
    | awk '{ s=$0; if (length(s) > 160) s = substr(s, 1, 157) "..."; print s }' || true
}

COUNT=$(tr -cd '\0' < "$FILES" | wc -c | tr -d ' ')
printf '%sAuditoria Muse-Ready%s — %s (%s arquivos)\n' "$B" "$N" "$ROOT" "$COUNT"

# ---------------------------------------------------------------- WEB
printf '\n%s== Web ==%s\n' "$B" "$N"

report P0 "Clique em elemento não interativo sem role" \
  "Troque por <button>/<a href>; se impossível, adicione role, tabIndex={0} e onKeyDown." \
  "$(tag_rule '<(div|span|li|p|img|section|article|td|tr)([ \t/>]|$)' 'role=' '(onClick|@click|v-on:click|on:click)')"

report P0 "<img> sem alt" \
  'Adicione alt descritivo, ou alt="" se for decorativa.' \
  "$(tag_rule '<img([ \t/>]|$)' '(alt=|:alt=|aria-label|aria-hidden)')"

report P0 "<input>/<select>/<textarea> sem nome acessível óbvio" \
  'Associe <label for/htmlFor> ao id, ou use aria-label/aria-labelledby. Placeholder não é label.' \
  "$(tag_rule '<(input|select|textarea)([ \t/>]|$)' '(aria-label|aria-labelledby|id=|:id=|type=.?(hidden|submit|button|reset)|\{\.\.\.)')"

report P1 "<a> sem href (link usado como botão?)" \
  "Use <button> para ações; links precisam de href/to." \
  "$(tag_rule '<a([ \t>]|$)' '(href|to=|\{\.\.\.)')"

report P1 "Botão com só ícone e sem aria-label" \
  'Adicione aria-label="Verbo + objeto" e aria-hidden="true" no ícone.' \
  "$(line_rule '<button[^>]*>[[:space:]]*<(svg|[A-Za-z]*Icon|i |img)' 'aria-label|aria-labelledby')"

report P1 "Ação ligada só a hover" \
  "Garanta que o mesmo conteúdo/ação exista por clique/foco." \
  "$(line_rule '(onMouseEnter|onMouseOver|@mouseenter|@mouseover|on:mouseenter)=' '(onFocus|@focus|on:focus)')"

report P1 "tabIndex positivo" \
  "Use 0 ou -1 e ajuste a ordem do DOM." \
  "$(line_rule '[tT]ab[iI]ndex=[\"{]?[\"]?[1-9]')"

report P1 "aria-hidden em elemento possivelmente focável" \
  "Nunca esconda da árvore algo interativo; use inert ou remova o aria-hidden." \
  "$(line_rule 'aria-hidden=[\"{]?[\"]?true.*(onClick|href=|tabIndex|<button|<a )')"

report P2 "outline removido (foco invisível)" \
  "Mantenha um estilo :focus-visible equivalente." \
  "$(line_rule 'outline(:|-style:)?[[:space:]]*(none|0)([^.0-9]|$)|outline-none' 'focus-visible|focus:')"

report P2 "<html> sem lang" \
  'Adicione lang="pt-BR" (ou o idioma da interface).' \
  "$(line_rule '<html([[:space:]>]|$)' 'lang=')"

# ---------------------------------------------------------------- REACT NATIVE
printf '\n%s== React Native / Expo ==%s\n' "$B" "$N"

report P0 "Pressable/Touchable sem accessibilityRole" \
  'Adicione accessibilityRole="button" (ou role) e accessibilityLabel se o filho for ícone.' \
  "$(tag_rule '<(Pressable|TouchableOpacity|TouchableHighlight|TouchableWithoutFeedback|TouchableNativeFeedback)([ \t/>]|$)' '(accessibilityRole|role=|\{\.\.\.)')"

report P0 "View/Text com onPress sem role" \
  "Use Pressable com accessibilityRole, ou adicione accessibilityRole/accessible." \
  "$(tag_rule '<(View|Text|Image)([ \t/>]|$)' '(accessibilityRole|role=)' 'on(Press|TouchEnd|ResponderRelease)=')"

report P1 "TextInput sem accessibilityLabel" \
  "Adicione accessibilityLabel (ou aria-label/accessibilityLabelledBy). Placeholder não é label." \
  "$(tag_rule '<TextInput([ \t/>]|$)' '(accessibilityLabel|aria-label|aria-labelledby|\{\.\.\.)')"

report P1 "Image sem accessibilityLabel nem marcação decorativa" \
  'accessibilityLabel/alt para informativa; accessible={false} para decorativa.' \
  "$(tag_rule '<(Image|ExpoImage)([ \t/>]|$)' '(accessibilityLabel|aria-label|alt=|accessible=\{false\}|aria-hidden|\{\.\.\.)')"

report P1 "Gesto sem alternativa acessível (onLongPress/Swipeable/Gesture)" \
  "Ofereça botão visível ou accessibilityActions + onAccessibilityAction." \
  "$(line_rule '(onLongPress=|<Swipeable|<GestureDetector|PanGestureHandler|useAnimatedGestureHandler)' 'accessibilityActions')"

report P1 "accessible={false} em elemento com onPress" \
  "Contêiner clicável precisa ser acessível." \
  "$(line_rule 'accessible=\{false\}.*onPress|onPress.*accessible=\{false\}')"

report P2 "Modal/BottomSheet customizado (verificar foco)" \
  "Confirme accessibilityViewIsModal / importantForAccessibility e botão Fechar nomeado." \
  "$(line_rule '<(BottomSheet|BottomSheetModal|Animated\.View[^>]*modal|ReactNativeModal)([[:space:]/>]|$)' 'accessibilityViewIsModal')"

# ---------------------------------------------------------------- RESUMO
printf '\n%s== Resumo ==%s\n' "$B" "$N"
if [ "$TOTAL" -eq 0 ]; then
  printf '%sNenhum suspeito encontrado.%s Ainda assim, rode o checklist manual e o teste "modo agente".\n' "$G" "$N"
  exit 0
fi
printf '%sP0%s (bloqueia agente): %s   %sP1%s (confunde): %s   %sP2%s (atrito): %s   Total: %s\n' \
  "$R" "$N" "$P0" "$Y" "$N" "$P1" "$C" "$N" "$P2" "$TOTAL"
printf 'Próximo passo: confirme cada achado e siga references/checklist-audit.md.\n'
exit 1
