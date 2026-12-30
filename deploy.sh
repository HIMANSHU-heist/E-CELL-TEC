#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"
echo "== 1/4 GitHub push"
git add -A
git diff --cached --quiet || git commit -m "E-Cell website"
git push -u origin HEAD
echo "== 2/4 Firebase tools install"
command -v firebase >/dev/null || npm install -g firebase-tools
echo "== 3/4 Firebase login"
firebase login --no-localhost
echo "== 4/4 Deploy"
firebase deploy --only hosting,firestore:rules --project e-cell-tec
echo "Zala! https://e-cell-tec.web.app"
