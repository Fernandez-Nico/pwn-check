#!/usr/bin/env bash
set -euo pipefail

API_URL="https://api.pwnedpasswords.com/range"
QUIET=0
PASSWORD=""

show_help() {
  cat <<'EOM'
Uso: ./pwn-check.sh [opciones]

Comprueba si una contraseña aparece en brechas públicas usando k-anonymity
(la contraseña completa nunca se envía por red).

Opciones:
  -q, --quiet     Salida mínima (útil para scripts)
  -h, --help      Muestra esta ayuda

Ejemplo:
  ./pwn-check.sh
EOM
}

while [ $# -gt 0 ]; do
  case "$1" in
    -q|--quiet)
      QUIET=1
      shift
      ;;
    -h|--help)
      show_help
      exit 0
      ;;
    *)
      echo "Error: opción desconocida '$1'" >&2
      show_help
      exit 1
      ;;
  esac
done

for cmd in curl awk tr; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "Error: se requiere '$cmd' instalado." >&2
    exit 1
  fi
done

if command -v sha1sum >/dev/null 2>&1; then
  SHA1_CMD=(sha1sum)
elif command -v shasum >/dev/null 2>&1; then
  SHA1_CMD=(shasum -a 1)
else
  echo "Error: se requiere 'sha1sum' o 'shasum'." >&2
  exit 1
fi

printf "Introduce la contraseña a comprobar (no se mostrará en pantalla): " >&2
read -rs PASSWORD
printf "\n" >&2

if [ -z "$PASSWORD" ]; then
  echo "Error: la contraseña no puede estar vacía." >&2
  exit 1
fi

HASH_FULL="$(printf '%s' "$PASSWORD" | "${SHA1_CMD[@]}" | awk '{print toupper($1)}')"
unset PASSWORD

PREFIX="${HASH_FULL:0:5}"
SUFFIX="${HASH_FULL:5}"

RESPONSE="$(curl -fsSL \
  -H "Add-Padding: true" \
  -H "User-Agent: pwn-check-bash-cli" \
  "${API_URL}/${PREFIX}")" || {
  echo "Error: no se pudo consultar la API de Pwned Passwords." >&2
  exit 1
}

COUNT="$(printf '%s\n' "$RESPONSE" | tr -d '\r' | awk -F':' -v sfx="$SUFFIX" '
  $1 == sfx && ($2 + 0) > 0 {
    print ($2 + 0);
    found = 1;
    exit;
  }
  END {
    if (!found) print 0;
  }
')"

if [ "$COUNT" -gt 0 ]; then
  if [ "$QUIET" -eq 1 ]; then
    printf "%s\n" "$COUNT"
  else
    printf "⚠️  Encontrada en brechas conocidas: %s veces.\n" "$COUNT"
    printf "Recomendación: no uses esta contraseña y cámbiala donde la tengas.\n"
  fi
  exit 2
else
  if [ "$QUIET" -eq 1 ]; then
    printf "0\n"
  else
    printf "✅ No se han encontrado coincidencias en brechas conocidas.\n"
  fi
  exit 0
fi
