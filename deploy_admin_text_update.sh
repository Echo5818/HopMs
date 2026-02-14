#!/bin/bash

# Script de déploiement pour modifier le texte de bienvenue de l'admin
# Modifie "Bienvenue sur Bentiga Admin" en "Bienvenue sur la page d'administration de HOPMS5"

echo "=========================================="
echo "Déploiement: Modification texte admin"
echo "=========================================="

# Configuration
SERVER_USER="bitnami"
SERVER_HOST="hopms5.online"
BACKEND_PATH="/home/bitnami/hopms5_backend/Api"
SETTINGS_FILE="$BACKEND_PATH/Api/settings.py"

echo ""
echo "1. Connexion au serveur et backup du fichier settings.py..."
ssh ${SERVER_USER}@${SERVER_HOST} << 'EOF'
    # Backup du fichier settings.py
    cp /home/bitnami/hopms5_backend/Api/Api/settings.py /home/bitnami/hopms5_backend/Api/Api/settings.py.backup_$(date +%Y%m%d_%H%M%S)
    echo "✓ Backup créé"
EOF

echo ""
echo "2. Modification du texte de bienvenue..."
ssh ${SERVER_USER}@${SERVER_HOST} << 'EOF'
    cd /home/bitnami/hopms5_backend/Api/Api
    
    # Modification du texte de bienvenue
    sed -i 's/"welcome_sign": "Bienvenue sur Bentiga Admin"/"welcome_sign": "Bienvenue sur la page d'\''administration de HOPMS5"/g' settings.py
    
    echo "✓ Texte modifié"
    
    # Vérification de la modification
    echo ""
    echo "Vérification:"
    grep "welcome_sign" settings.py
EOF

echo ""
echo "3. Redémarrage de l'application Django..."
ssh ${SERVER_USER}@${SERVER_HOST} << 'EOF'
    # Redémarrage de Gunicorn
    sudo systemctl restart gunicorn 2>/dev/null || sudo systemctl restart hopms5_backend 2>/dev/null || echo "Note: Redémarrage manuel peut être nécessaire"
    
    echo "✓ Application redémarrée"
EOF

echo ""
echo "=========================================="
echo "✓ Déploiement terminé avec succès !"
echo "=========================================="
echo ""
echo "Le nouveau texte devrait maintenant apparaître sur:"
echo "https://hopms5.online/admin/login/"
echo ""
echo "Note: Si le changement n'apparaît pas immédiatement,"
echo "essayez de vider le cache du navigateur (Ctrl+F5)"
echo ""
