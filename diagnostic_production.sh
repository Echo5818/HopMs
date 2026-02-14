#!/bin/bash
# Script de diagnostic pour identifier l'erreur 500

echo "=========================================="
echo "DIAGNOSTIC - ERREUR INSCRIPTION 500"
echo "=========================================="

cd /var/www/hopms5/hopms5_backend/Api

echo ""
echo "1. Test de création d'utilisateur:"
echo "-----------------------------------"
python manage.py shell << 'PYEOF'
from django.contrib.auth.models import User
import traceback

User.objects.filter(username='test_diag').delete()

try:
    user = User.objects.create_user(
        username='test_diag',
        email='test@example.com',
        password='test123'
    )
    print(f"✅ User créé (ID: {user.id})")
    
    if hasattr(user, 'profile'):
        print(f"✅ UserProfile OK (role: {user.profile.role})")
    else:
        print("❌ UserProfile MANQUANT")
    
    if hasattr(user, 'wallet'):
        print(f"✅ Wallet OK (solde: {user.wallet.solde})")
    else:
        print("❌ Wallet MANQUANT")
    
    user.delete()
    
except Exception as e:
    print(f"❌ ERREUR: {e}")
    traceback.print_exc()
PYEOF

echo ""
echo "2. Test inscription médecin:"
echo "-----------------------------"
python manage.py shell << 'PYEOF'
from users.serializers import MedecinRegistrationSerializer
from django.contrib.auth.models import User
import traceback

# Nettoyer
User.objects.filter(email='test_med@example.com').delete()

data = {
    'email': 'test_med@example.com',
    'password': 'Test123!',
    'password_confirm': 'Test123!',
    'first_name': 'Dr',
    'last_name': 'Test',
    'specialite': 'GENERALISTE',
    'numero_ordre': 'DIAG12345',
    'telephone': '237699999999',
    'accepte_teleconsultation': True
}

serializer = MedecinRegistrationSerializer(data=data)
if serializer.is_valid():
    try:
        user = serializer.save()
        print(f"✅ Médecin créé (ID: {user.id})")
        
        if hasattr(user, 'medecin_profile'):
            print(f"✅ Profil médecin OK")
        else:
            print("❌ Profil médecin MANQUANT")
        
        user.delete()
        print("✅ Test réussi")
        
    except Exception as e:
        print(f"❌ Erreur: {e}")
        traceback.print_exc()
else:
    print(f"❌ Validation échouée: {serializer.errors}")
PYEOF

echo ""
echo "3. Dernières erreurs dans les logs:"
echo "------------------------------------"
if [ -f "/var/log/django_debug.log" ]; then
    echo "Logs Django:"
    tail -n 20 /var/log/django_debug.log
fi

if [ -f "/var/log/daphne_error.log" ]; then
    echo ""
    echo "Logs Daphne:"
    tail -n 20 /var/log/daphne_error.log | grep -A 5 "Exception\|Error" || echo "Aucune erreur récente"
fi

echo ""
echo "=========================================="
echo "FIN DU DIAGNOSTIC"
echo "=========================================="
