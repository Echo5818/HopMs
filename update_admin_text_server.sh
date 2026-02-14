#!/bin/bash
# Script à exécuter DIRECTEMENT sur le serveur après connexion SSH

echo "=========================================="
echo "Mise à jour du texte d'administration"
echo "=========================================="

# Chemins
SETTINGS_FILE="/home/bitnami/htdocs/hopms5_backend/Api/Api/settings.py"
BACKUP_FILE="${SETTINGS_FILE}.backup.$(date +%Y%m%d_%H%M%S)"

# Créer un backup
echo "Creation du backup..."
cp "$SETTINGS_FILE" "$BACKUP_FILE"
echo "Backup cree: $BACKUP_FILE"

# Effectuer le remplacement
echo "Modification du texte..."
sed -i 's/Bienvenue sur Bentiga Admin/Bienvenue sur la page d'\''administration de HOPMS5/g' "$SETTINGS_FILE"

# Vérifier la modification
echo "Verification..."
if grep -q "Bienvenue sur la page d'administration de HOPMS5" "$SETTINGS_FILE"; then
    echo "✓ Modification reussie!"
else
    echo "✗ Erreur: Modification non trouvee"
    echo "Restauration du backup..."
    cp "$BACKUP_FILE" "$SETTINGS_FILE"
    exit 1
fi

# Redémarrer l'application
echo "Redemarrage de l'application..."
sudo systemctl restart gunicorn || sudo supervisorctl restart hopms5

echo ""
echo "=========================================="
echo "Mise à jour terminee avec succes!"
echo "=========================================="
echo ""
echo "Verifiez sur: https://hopms5.online/admin/login/"
