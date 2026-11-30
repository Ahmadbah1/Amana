#!/bin/bash
# 🔍 SCRIPT DE VÉRIFICATION RAPIDE — AMANA
# À exécuter avant de pousser sur GitHub / Vercel

cd /home/user/amana

echo "========================================"
echo "  VÉRIFICATION DU PROJET AMANA"
echo "========================================"
echo ""

# 1. Vérifier que index.html existe
if [ -f "index.html" ]; then
    echo "✅ index.html présent"
else
    echo "❌ index.html MANQUANT"
fi

# 2. Vérifier qu'aucune fonction JS n'est hors des balises <script>
if grep -q "async function receiptChoice" index.html && ! grep -A1 "async function receiptChoice" index.html | grep -q "<script>"; then
    # Vérifier si la fonction est bien DANS un bloc script
    SCRIPT_START=$(grep -n "<script>" index.html | tail -1 | cut -d: -f1)
    RECEIPT_LINE=$(grep -n "async function receiptChoice" index.html | cut -d: -f1)
    if [ "$RECEIPT_LINE" -gt "$SCRIPT_START" ]; then
        echo "✅ receiptChoice() est dans le <script>"
    else
        echo "❌ receiptChoice() est HORS du <script> (problème !)"
    fi
else
    echo "⚠️  Impossible de vérifier la position de receiptChoice()"
fi

if grep -q "function confirm2" index.html; then
    SCRIPT_START=$(grep -n "<script>" index.html | tail -1 | cut -d: -f1)
    CONFIRM_LINE=$(grep -n "function confirm2" index.html | cut -d: -f1)
    if [ "$CONFIRM_LINE" -gt "$SCRIPT_START" ]; then
        echo "✅ confirm2() est dans le <script>"
    else
        echo "❌ confirm2() est HORS du <script> (problème !)"
    fi
fi

# 3. Vérifier que <nav> est à l'intérieur de #app
NAV_LINE=$(grep -n "<nav class=\"tabs\"" index.html | cut -d: -f1)
APP_CLOSE_LINE=$(grep -n "</div>" index.html | head -1 | cut -d: -f1)
if [ -n "$NAV_LINE" ] && [ -n "$APP_CLOSE_LINE" ] && [ "$NAV_LINE" -lt "$APP_CLOSE_LINE" ]; then
    echo "✅ <nav> est à l'intérieur de #app"
else
    echo "❌ <nav> pourrait être hors de #app (problème d'affichage)"
fi

# 4. Vérifier que waClient existe
if grep -q "function waClient" index.html; then
    echo "✅ Fonction waClient() présente"
else
    echo "❌ Fonction waClient() manquante"
fi

# 5. Vérifier les tests
echo ""
echo "--- Lancement des tests automatisés ---"
npm test 2>&1 | tail -5

echo ""
echo "========================================"
echo "  VÉRIFICATION TERMINÉE"
echo "========================================"
