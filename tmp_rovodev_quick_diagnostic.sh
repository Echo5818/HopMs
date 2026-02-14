#!/bin/bash
# Script de diagnostic rapide pour identifier l'erreur 500

echo "=========================================="
echo "DIAGNOSTIC RAPIDE - ERREUR 500"
echo "=========================================="

cd /var/www/hopms5/hopms5_backend/Api

echo ""
echo "1. Dernières erreurs dans les logs Daphne:"
echo "-------------------------------------------"
if [ -f "/var/log/daphne_error.log" ]; then
    echo "Erreurs récentes:"
    tail -n 50 /var/log/daphne_error.log | grep -A 10 "Traceback\|Exception\|Error" || echo "Aucune erreur récente trouvée"
else
    echo "Fichier d'erreur non trouvé"
fi

echo ""
echo "2. Test de création d'utilisateur avec signaux:"
echo "------------------------------------------------"
python manage.py shell << 'PYEOF'
from django.contrib.auth.models import User
import traceback

# Nettoyer
User.objects.filter(username='diagnostic_test').delete()

try:
    print("Création d'un utilisateur test...")
    user = User.objects.create_user(
        username='diagnostic_test',
        email='diagnostic@test.com',
        password='test123',
        first_name='Test',
        last_name='User'
    )
    print(f"✅ User créé (ID: {user.id})")
    
    # Vérifications
    checks = []
    
    if hasattr(user, 'profile'):
        checks.append(f"✅ UserProfile créé (role: {user.profile.role})")
    else:
        checks.append("❌ UserProfile MANQUANT")
    
    if hasattr(user, 'wallet'):
        checks.append(f"✅ Wallet créé (solde: {user.wallet.solde})")
    else:
        checks.append("❌ Wallet MANQUANT")
    
    for check in checks:
        print(check)
    
    # Test de création d'un médecin
    print("\nTest création Medecin...")
    from users.serializers import MedecinRegistrationSerializer
    
    data = {
        'email': 'test_medecin_prod@example.com',
        'password': 'Test123!',
        'password_confirm': 'Test123!',
        'first_name': 'Dr',
        'last_name': 'Test',
        'specialite': 'GENERALISTE',
        'numero_ordre': 'TEST99999',
        'telephone': '237699999999',
        'accepte_teleconsultation': True
    }
    
    # Nettoyer si existe
    User.objects.filter(email=data['email']).delete()
    
    serializer = MedecinRegistrationSerializer(data=data)
    if serializer.is_valid():
        try:
            med_user = serializer.save()
            print(f"✅ Médecin créé avec succès (ID: {med_user.id})")
            
            if hasattr(med_user, 'medecin_profile'):
                print(f"✅ Profil médecin OK (specialite: {med_user.medecin_profile.specialite})")
            else:
                print("❌ Profil médecin MANQUANT")
            
            # Nettoyer
            med_user.delete()
        except Exception as e:
            print(f"❌ Erreur création médecin: {e}")
            traceback.print_exc()
    else:
        print(f"❌ Validation échouée: {serializer.errors}")
    
    # Nettoyer le user de test
    user.delete()
    print("\n✅ Nettoyage effectué")

except Exception as e:
    print(f"❌ ERREUR: {e}")
    print("\nTraceback complet:")
    traceback.print_exc()
PYEOF

echo ""
echo "3. Vérification des applications installées:"
echo "---------------------------------------------"
python manage.py shell << 'PYEOF'
from django.conf import settings
apps = [app for app in settings.INSTALLED_APPS if not app.startswith('django.')]
print("Applications installées:")
for app in apps:
    print(f"  - {app}")
PYEOF

echo ""
echo "=========================================="
echo "FIN DU DIAGNOSTIC"
echo "=========================================="
echo ""
echo "Si des erreurs sont apparues ci-dessus, partagez-les pour diagnostic."
