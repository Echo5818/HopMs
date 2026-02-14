#!/bin/bash
# Script pour diagnostiquer les problèmes d'inscription en production

echo "=========================================="
echo "DIAGNOSTIC DE PRODUCTION - INSCRIPTIONS"
echo "=========================================="

cd /var/www/hopms5/hopms5_backend/Api

echo ""
echo "1. Vérification des logs Daphne..."
if [ -f "/var/log/daphne.log" ]; then
    echo "Dernières 30 lignes des logs:"
    tail -n 30 /var/log/daphne.log
else
    echo "❌ Fichier /var/log/daphne.log non trouvé"
fi

echo ""
echo "2. Vérification des logs d'erreur..."
if [ -f "/var/log/daphne_error.log" ]; then
    echo "Dernières 30 lignes des erreurs:"
    tail -n 30 /var/log/daphne_error.log
else
    echo "❌ Fichier /var/log/daphne_error.log non trouvé"
fi

echo ""
echo "3. Test d'import des models..."
python manage.py shell << 'PYEOF'
import traceback
try:
    from users.models import UserProfile
    print("✅ UserProfile OK")
    from medecins.models import Medecin
    print("✅ Medecin OK")
    from patients.models import Patient
    print("✅ Patient OK")
    from wallets.models import Wallet
    print("✅ Wallet OK")
except Exception as e:
    print(f"❌ Erreur: {e}")
    traceback.print_exc()
PYEOF

echo ""
echo "4. Vérification des signaux..."
python manage.py shell << 'PYEOF'
import traceback
try:
    import users.signals
    print("✅ users.signals importé")
    import wallets.signals
    print("✅ wallets.signals importé")
    
    from django.db.models import signals
    from django.contrib.auth.models import User
    
    # Lister les receivers pour User
    receivers = signals.post_save._live_receivers(User)
    print(f"\n📡 Signaux post_save pour User: {len(list(receivers))} receivers")
    
except Exception as e:
    print(f"❌ Erreur: {e}")
    traceback.print_exc()
PYEOF

echo ""
echo "5. Test de création d'utilisateur simple..."
python manage.py shell << 'PYEOF'
from django.contrib.auth.models import User
import traceback

# Nettoyer
User.objects.filter(username='test_diagnostic_12345').delete()

try:
    print("Création d'un utilisateur de test...")
    user = User.objects.create_user(
        username='test_diagnostic_12345',
        email='test_diagnostic@example.com',
        password='testpass123'
    )
    print(f"✅ User créé: {user.id}")
    
    if hasattr(user, 'profile'):
        print(f"✅ Profile existe: {user.profile.role}")
    else:
        print("❌ Profile n'existe pas!")
    
    if hasattr(user, 'wallet'):
        print(f"✅ Wallet existe: {user.wallet.solde}")
    else:
        print("❌ Wallet n'existe pas!")
    
    # Nettoyer
    user.delete()
    print("✅ Nettoyage effectué")
    
except Exception as e:
    print(f"❌ Erreur: {e}")
    traceback.print_exc()
PYEOF

echo ""
echo "6. Vérification du DEBUG mode..."
python manage.py shell << 'PYEOF'
from django.conf import settings
print(f"DEBUG = {settings.DEBUG}")
print(f"ALLOWED_HOSTS = {settings.ALLOWED_HOSTS}")
PYEOF

echo ""
echo "=========================================="
echo "FIN DU DIAGNOSTIC"
echo "=========================================="
