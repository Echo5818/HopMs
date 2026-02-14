#!/bin/bash
# Script de déploiement de la correction des inscriptions
# À exécuter sur le serveur de production

echo "=========================================="
echo "CORRECTION - ERREUR INSCRIPTION 500"
echo "=========================================="

# Couleurs
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo ""
echo -e "${YELLOW}Étape 1: Navigation vers le projet${NC}"
cd /var/www/hopms5/hopms5_backend/Api || {
    echo -e "${RED}❌ Erreur: Impossible d'accéder au répertoire${NC}"
    exit 1
}
echo -e "${GREEN}✅ OK${NC}"

echo ""
echo -e "${YELLOW}Étape 2: Création du fichier de log${NC}"
sudo touch /var/log/django_debug.log
sudo chmod 666 /var/log/django_debug.log
echo -e "${GREEN}✅ Fichier de log créé: /var/log/django_debug.log${NC}"

echo ""
echo -e "${YELLOW}Étape 3: Mise à jour du fichier settings.py${NC}"
# Vérifier si la configuration LOGGING existe déjà
if grep -q "LOGGING = {" Api/settings.py; then
    echo -e "${GREEN}✅ Configuration LOGGING déjà présente${NC}"
else
    echo "Ajout de la configuration LOGGING..."
    cat >> Api/settings.py << 'EOF'

# ============================================================================
# LOGGING CONFIGURATION
# ============================================================================
LOGGING = {
    'version': 1,
    'disable_existing_loggers': False,
    'formatters': {
        'verbose': {
            'format': '{levelname} {asctime} {module} {process:d} {thread:d} {message}',
            'style': '{',
        },
    },
    'handlers': {
        'console': {
            'level': 'DEBUG',
            'class': 'logging.StreamHandler',
            'formatter': 'verbose',
        },
        'file': {
            'level': 'DEBUG',
            'class': 'logging.handlers.RotatingFileHandler',
            'filename': '/var/log/django_debug.log',
            'maxBytes': 1024 * 1024 * 10,
            'backupCount': 5,
            'formatter': 'verbose',
        },
    },
    'loggers': {
        'django': {
            'handlers': ['console', 'file'],
            'level': 'INFO',
            'propagate': False,
        },
        'django.request': {
            'handlers': ['console', 'file'],
            'level': 'ERROR',
            'propagate': False,
        },
        'users': {
            'handlers': ['console', 'file'],
            'level': 'DEBUG',
            'propagate': False,
        },
        'patients': {
            'handlers': ['console', 'file'],
            'level': 'DEBUG',
            'propagate': False,
        },
        'medecins': {
            'handlers': ['console', 'file'],
            'level': 'DEBUG',
            'propagate': False,
        },
        'wallets': {
            'handlers': ['console', 'file'],
            'level': 'DEBUG',
            'propagate': False,
        },
    },
    'root': {
        'handlers': ['console', 'file'],
        'level': 'INFO',
    },
}
EOF
    echo -e "${GREEN}✅ Configuration LOGGING ajoutée${NC}"
fi

echo ""
echo -e "${YELLOW}Étape 4: Test rapide des imports${NC}"
python manage.py shell << 'PYEOF'
try:
    from users.models import UserProfile
    from medecins.models import Medecin
    from patients.models import Patient
    from wallets.models import Wallet
    print("✅ Tous les models OK")
except Exception as e:
    print(f"❌ Erreur: {e}")
PYEOF

echo ""
echo -e "${YELLOW}Étape 5: Vérification des signaux${NC}"
python manage.py shell << 'PYEOF'
try:
    import users.signals
    import wallets.signals
    from django.db.models import signals
    from django.contrib.auth.models import User
    receivers = list(signals.post_save._live_receivers(User))
    print(f"✅ {len(receivers)} signaux actifs pour User.post_save")
except Exception as e:
    print(f"❌ Erreur: {e}")
PYEOF

echo ""
echo -e "${YELLOW}Étape 6: Collecte des fichiers statiques${NC}"
python manage.py collectstatic --noinput > /dev/null 2>&1
echo -e "${GREEN}✅ OK${NC}"

echo ""
echo -e "${YELLOW}Étape 7: Redémarrage de Daphne${NC}"
sudo systemctl restart daphne
sleep 3

if sudo systemctl is-active --quiet daphne; then
    echo -e "${GREEN}✅ Daphne redémarré avec succès${NC}"
else
    echo -e "${RED}❌ Erreur: Daphne n'a pas redémarré${NC}"
    sudo systemctl status daphne --no-pager -l
    exit 1
fi

echo ""
echo "=========================================="
echo -e "${GREEN}✅ DÉPLOIEMENT TERMINÉ${NC}"
echo "=========================================="
echo ""
echo "Prochaines étapes:"
echo "1. Testez une inscription depuis le frontend"
echo "2. Si erreur, consultez les logs:"
echo "   sudo tail -f /var/log/django_debug.log"
echo ""
