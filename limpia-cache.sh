#!/bin/zsh
# limpia-cache.sh — Muestra cuánto ocupan las cachés de tu Mac y, si lo pides,
# las mueve a una carpeta de cuarentena (~/Cuarentena-Mac) de donde se pueden regresar.
#
# Uso:
#   zsh limpia-cache.sh                   Solo muestra. No cambia nada.
#   zsh limpia-cache.sh --aplicar         Pregunta una por una y mueve las que digas que sí.
#   zsh limpia-cache.sh --min 500         Solo considera cachés de 500 MB o más (por defecto 100).
#   zsh limpia-cache.sh --solo Spotify    Solo considera cachés cuyo nombre contenga "Spotify".
#   zsh limpia-cache.sh --aplicar --si    Mueve todas sin preguntar (úsalo con cuidado).
#
# Las apps vuelven a crear su caché cuando la necesitan. Cierra las apps antes de limpiar.

setopt NULL_GLOB
TILDE="~"
aplicar=0; todas=0; min_mb=100; solo=""

ayuda() { sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'; }
while (( $# )); do
  case $1 in
    --aplicar) aplicar=1 ;;
    --si)      todas=1 ;;
    --min)     shift; min_mb=$1 ;;
    --solo)    shift; solo=$1 ;;
    -h|--help) ayuda; exit 0 ;;
    *) echo "Opción desconocida: $1  (usa --help)"; exit 1 ;;
  esac
  shift
done
[[ $min_mb == <-> ]] || { echo "--min necesita un número de MB"; exit 1; }

tam() { awk -v k="$1" 'BEGIN { if (k >= 1048576) printf "%5.1f GB", k/1048576; else printf "%5.0f MB", k/1024 }'; }

# Lugares de caché que es seguro vaciar: las apps los regeneran.
candidatos=(
  ~/Library/Caches/*(N/)
  ~/Library/Developer/Xcode/DerivedData(N/)
  ~/Library/Developer/CoreSimulator/Caches(N/)
  ~/.npm/_cacache(N/)
  ~/.cache/*(N/)
)

lista=()
for d in $candidatos; do
  [[ -n $solo && ${d:t:l} != *${solo:l}* ]] && continue
  kb=$(du -sk "$d" 2>/dev/null | cut -f1)
  [[ -z $kb ]] && continue
  (( kb >= min_mb * 1024 )) && lista+=("$kb"$'\t'"$d")
done

if (( ${#lista} == 0 )); then
  echo "✨ No hay cachés de ${min_mb} MB o más. Tu Mac está limpia."
  exit 0
fi

lista=("${(@f)$(printf '%s\n' $lista | sort -t$'\t' -k1,1nr)}")
total=0
echo "🧹 Cachés de ${min_mb} MB o más:"
echo
for linea in $lista; do
  kb=${linea%%$'\t'*}; d=${linea#*$'\t'}
  (( total += kb ))
  printf '  %s  %s\n' "$(tam $kb)" "${d/#$HOME/$TILDE}"
done
echo
echo "  Total: $(tam $total)"

if (( ! aplicar )); then
  echo
  echo "Esto fue solo una revisión, no se movió nada."
  echo "Para liberar espacio: zsh limpia-cache.sh --aplicar"
  exit 0
fi

CUARENTENA="$HOME/Cuarentena-Mac/limpia-cache-$(date +%Y-%m-%d_%H%M%S)"
mkdir -p "$CUARENTENA" || { echo "No pude crear $CUARENTENA"; exit 1; }
reg="$CUARENTENA/registro.tsv"; : > "$reg"
echo
echo "Cierra las apps cuya caché vayas a mover."
movido=0; n=0
for linea in $lista; do
  kb=${linea%%$'\t'*}; d=${linea#*$'\t'}
  if (( ! todas )); then
    read "r?¿Mover ${d/#$HOME/$TILDE} ($(tam $kb | tr -s ' '))? [s/N] " </dev/tty || r=n
    [[ $r == [sSyY]* ]] || continue
  fi
  (( n++ ))
  destino="$CUARENTENA/$n-${d:t}"
  if mv "$d" "$destino" 2>/dev/null; then
    printf '%s\t%s\n' "$d" "$destino" >> "$reg"
    (( movido += kb ))
    echo "  ✓ ${d:t}"
  else
    echo "  ✗ macOS no dejó mover ${d:t} (está protegida o en uso); se queda donde está."
  fi
done

echo
if (( movido == 0 )); then
  rm -f "$reg"; rmdir "$CUARENTENA" 2>/dev/null
  echo "No se movió nada."
  exit 0
fi
echo "Listo: $(tam $movido | tr -s ' ') movidos a:"
echo "  ${CUARENTENA/#$HOME/$TILDE}"
echo
echo "• Usa tu Mac normal unos días. Si todo va bien, arrastra esa carpeta a la Papelera y vacíala:"
echo "  ahí se libera el espacio."
echo "• Si algo falla, regrésalo todo: zsh deshacer.sh \"$CUARENTENA\""
