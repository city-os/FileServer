#!/usr/bin/env bash
# Tests de l'issue #14 : ligne de vérification à la fin de README.md.
# Usage : tests/readme-verification-line.test.sh [chemin/README.md]

set -u

README="${1:-$(dirname "$0")/../README.md}"
LINE='Vérifié par le smoke Bricolades 44804a3f.'
failures=0

fail() {
  echo "✗ $1"
  failures=$((failures + 1))
}

pass() {
  echo "✓ $1"
}

# CU-1 (nominal) : README.md existe et sa dernière ligne est exactement la ligne demandée.
if [ ! -f "$README" ]; then
  fail "CU-1: README.md existe à la racine du dépôt"
else
  last_line="$(tail -n 1 "$README")"
  if [ "$last_line" = "$LINE" ]; then
    pass "CU-1: la dernière ligne du fichier est exactement la ligne demandée"
  else
    fail "CU-1: la dernière ligne est « $last_line », attendu « $LINE »"
  fi
fi

# CU-2 (limite) : la ligne est sur sa propre ligne, sans fusion avec une ligne précédente.
if [ -f "$README" ]; then
  if grep -qxF "$LINE" "$README"; then
    pass "CU-2: la ligne existe en entier sur sa propre ligne"
  else
    fail "CU-2: la ligne n'existe pas en entier sur sa propre ligne"
  fi
  count="$(grep -cF "$LINE" "$README")"
  if [ "$count" = "1" ]; then
    pass "CU-2: la ligne n'apparaît qu'une seule fois (pas de doublon)"
  else
    fail "CU-2: la ligne apparaît $count fois, attendu 1"
  fi
fi

if [ "$failures" -gt 0 ]; then
  echo "$failures échec(s)"
  exit 1
fi
echo "Tous les tests passent"
