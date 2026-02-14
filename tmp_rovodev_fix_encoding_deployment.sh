#!/bin/bash

# Script de correction des problèmes d'encodage pour le déploiement
# Ce script corrige les accents dans les messages d'erreur

echo "================================================"
echo "  CORRECTION ENCODAGE - DÉPLOIEMENT HOPMS5"
echo "================================================"
echo ""

# Chemin vers le backend sur le serveur
BACKEND_PATH="/var/www/hopms5/backend"

# Vérifier que le chemin existe
if [ ! -d "$BACKEND_PATH" ]; then
    echo "❌ ERREUR: Le répertoire $BACKEND_PATH n'existe pas!"
    echo "Êtes-vous bien sur le serveur de production?"
    exit 1
fi

cd "$BACKEND_PATH"

echo "📍 Répertoire de travail: $(pwd)"
echo ""

# Sauvegarder le fichier original
echo "📦 Sauvegarde du fichier original..."
cp users/serializers.py users/serializers.py.backup.$(date +%Y%m%d_%H%M%S)

# Afficher le contenu actuel (ligne 284)
echo "📄 Contenu actuel (ligne 284):"
sed -n '284p' users/serializers.py
echo ""

# Corriger la ligne 284 en remplaçant les accents
echo "🔧 Correction de la ligne 284..."
sed -i '284c\            raise serializers.ValidationError("Mot de passe incorrect. Si vous l'\''avez oublie, utilisez '\''Mot de passe oublie'\''.")' users/serializers.py

# Vérifier la correction
echo "✅ Nouveau contenu (ligne 284):"
sed -n '284p' users/serializers.py
echo ""

# Afficher le contexte complet
echo "📋 Contexte complet (lignes 280-290):"
sed -n '280,290p' users/serializers.py
echo ""

# Redémarrer le service Django
echo "🔄 Redémarrage du service hopms5-daphne..."
systemctl restart hopms5-daphne

# Attendre un peu
sleep 2

# Vérifier le statut
echo ""
echo "📊 Statut du service:"
systemctl status hopms5-daphne --no-pager | head -15
echo ""

echo "================================================"
echo "  ✅ CORRECTION TERMINÉE"
echo "================================================"
echo ""
echo "📝 Notes:"
echo "  - Fichier sauvegardé dans: users/serializers.py.backup.*"
echo "  - Service redémarré: hopms5-daphne"
echo ""
echo "🧪 Pour tester:"
echo "  curl -X POST https://hopms5.online/api/users/login/ \\"
echo "       -H 'Content-Type: application/json' \\"
echo "       -d '{\"email\":\"test@test.com\",\"password\":\"wrongpass\"}'"
echo ""
