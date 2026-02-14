#!/bin/bash
# Script de déploiement de la correction des inscriptions

echo "=========================================="
echo "DÉPLOIEMENT - CORRECTION INSCRIPTIONS"
echo "=========================================="

# Couleurs pour l'affichage
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 1. Navigation vers le projet
echo ""
echo -e "${YELLOW}1. Navigation vers le projet...${NC}"
cd /var/www/hopms5/hopms5_backend/Api || {
    echo -e "${RED}❌ Erreur: Impossible d'accéder au répertoire${NC}"
    exit 1
}
echo -e "${GREEN}✅ OK${NC}"

# 2. Créer le fichier de log Django
echo ""
echo -e "${YELLOW}2. Configuration des fichiers de log...${NC}"
sudo touch /var/log/django_debug.log
sudo chmod 666 /var/log/django_debug.log
if [ -f "/var/log/django_debug.log" ]; then
    echo -e "${GREEN}✅ Fichier de log créé${NC}"
else
    echo -e "${RED}⚠️  Attention: Fichier de log non créé${NC}"
fi

# 3. Vérifier les migrations
echo ""
echo -e "${YELLOW}3. Vérification des migrations...${NC}"
python manage.py migrate --check
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ Migrations OK${NC}"
else
    echo -e "${RED}⚠️  Des migrations sont en attente${NC}"
    read -p "Voulez-vous les appliquer? (y/N) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        python manage.py migrate
    fi
fi

# 4. Test d'import des models
echo ""
echo -e "${YELLOW}4. Test d'import des models...${NC}"
python manage.py shell << 'PYEOF'
try:
    from users.models import UserProfile
    from medecins.models import Medecin
    from patients.models import Patient
    from wallets.models import Wallet
    print("✅ Tous les models importés avec succès")
except Exception as e:
    print(f"❌ Erreur d'import: {e}")
    import traceback
    traceback.print_exc()
PYEOF

# 5. Test des signaux
echo ""
echo -e "${YELLOW}5. Vérification des signaux...${NC}"
python manage.py shell << 'PYEOF'
try:
    import users.signals
    import wallets.signals
    from django.db.models import signals
    from django.contrib.auth.models import User
    receivers = list(signals.post_save._live_receivers(User))
    print(f"✅ Signaux chargés: {len(receivers)} receivers pour User.post_save")
except Exception as e:
    print(f"❌ Erreur signaux: {e}")
PYEOF

# 6. Collecte des fichiers statiques
echo ""
echo -e "${YELLOW}6. Collecte des fichiers statiques...${NC}"
python manage.py collectstatic --noinput
echo -e "${GREEN}✅ OK${NC}"

# 7. Redémarrage de Daphne
echo ""
echo -e "${YELLOW}7. Redémarrage du service Daphne...${NC}"
sudo systemctl restart daphne
sleep 2

# Vérifier le statut
if sudo systemctl is-active --quiet daphne; then
    echo -e "${GREEN}✅ Daphne redémarré avec succès${NC}"
else
    echo -e "${RED}❌ Erreur: Daphne n'a pas redémarré correctement${NC}"
    echo ""
    echo "Statut de Daphne:"
    sudo systemctl status daphne --no-pager -l
    exit 1
fi

# 8. Afficher les dernières lignes des logs
echo ""
echo -e "${YELLOW}8. Dernières lignes des logs Daphne:${NC}"
if [ -f "/var/log/daphne.log" ]; then
    tail -n 10 /var/log/daphne.log
else
    echo "Pas de logs disponibles"
fi

# Résumé final
echo ""
echo "=========================================="
echo -e "${GREEN}✅ DÉPLOIEMENT TERMINÉ${NC}"
echo "=========================================="
echo ""
echo "Prochaines étapes:"
echo "1. Testez l'inscription d'un médecin ou patient depuis le frontend"
echo "2. En cas d'erreur, consultez les logs:"
echo "   - sudo tail -f /var/log/daphne.log"
echo "   - sudo tail -f /var/log/daphne_error.log"
echo "   - sudo tail -f /var/log/django_debug.log"
echo ""
echo "3. Pour un diagnostic complet, exécutez:"
echo "   sudo bash /var/www/hopms5/tmp_rovodev_check_production.sh"
echo ""
