# 🔧 Guide de Correction - Erreur 500 Inscription Patient

## 📋 Résumé du Problème

**Erreur:** HTTP 500 lors de l'inscription d'un patient via `/api/users/register/`

**Symptôme:** Le serveur retourne une page d'erreur HTML générique au lieu d'une réponse JSON détaillée.

**Cause probable:** 
- Le mode DEBUG est désactivé en production (normal)
- Une erreur serveur non visible côté client
- Possible problème de base de données, migration, ou import

---

## ✅ Tests Locaux (Windows)

J'ai testé le code localement et **l'inscription fonctionne correctement** :
```
✅ Utilisateur créé
✅ UserProfile créé
✅ Patient créé  
✅ Wallet créé
```

Le code Django est donc fonctionnel. Le problème vient de la configuration du serveur de production.

---

## 🔍 ÉTAPE 1: Diagnostic sur le Serveur

### Option A: Voir les logs existants

Connectez-vous en SSH à votre serveur et exécutez :

```bash
# Copier les scripts de diagnostic
cd /root

# Voir les dernières erreurs
tail -n 50 /var/log/gunicorn/error.log

# OU suivre les logs en temps réel
tail -f /var/log/gunicorn/error.log
```

### Option B: Utiliser le script de diagnostic complet

```bash
# Transférer et exécuter le script
cd /root
chmod +x tmp_rovodev_fix_server_registration.sh
./tmp_rovodev_fix_server_registration.sh
```

Ce script va :
1. ✅ Vérifier les logs Gunicorn
2. ✅ Tester l'inscription en ligne de commande
3. ✅ Vérifier les migrations
4. ✅ Vérifier le mode DEBUG
5. ✅ Tester la connexion à la base de données
6. ✅ Proposer de redémarrer les services

---

## 🔧 ÉTAPE 2: Activer DEBUG Temporairement (Si nécessaire)

Si les logs ne montrent pas assez de détails, activez DEBUG temporairement :

```bash
cd /root
chmod +x tmp_rovodev_enable_debug.sh
./tmp_rovodev_enable_debug.sh
```

**⚠️ IMPORTANT:** N'oubliez pas de désactiver DEBUG après le diagnostic !

```bash
# Pour désactiver DEBUG après diagnostic
sed -i 's/^DEBUG = True/DEBUG = False/g' /root/hopms5_backend/Api/Api/settings.py
systemctl restart gunicorn
```

---

## 🎯 ÉTAPE 3: Solutions Courantes

### Solution 1: Migrations manquantes

```bash
cd /root/hopms5_backend/Api
source /root/hopms5_backend/env/bin/activate
python manage.py showmigrations
python manage.py migrate
systemctl restart gunicorn
```

### Solution 2: Problème de permissions base de données

```bash
# Vérifier les permissions
ls -la /root/hopms5_backend/Api/db.sqlite3

# Si nécessaire, ajuster les permissions
chmod 664 /root/hopms5_backend/Api/db.sqlite3
chown www-data:www-data /root/hopms5_backend/Api/db.sqlite3
```

### Solution 3: Problème d'import ou de dépendances

```bash
cd /root/hopms5_backend/Api
source /root/hopms5_backend/env/bin/activate

# Tester les imports
python -c "from users.serializers import UserRegistrationSerializer; print('OK')"
python -c "from patients.models import Patient; print('OK')"
python -c "from wallets.models import Wallet; print('OK')"
```

### Solution 4: Vérifier la configuration PostgreSQL (si utilisée)

Si vous utilisez PostgreSQL au lieu de SQLite :

```bash
# Vérifier la connexion
sudo -u postgres psql -c "\l"

# Vérifier les permissions
sudo -u postgres psql -c "\du"
```

### Solution 5: Redémarrer tous les services

```bash
systemctl restart gunicorn
systemctl restart nginx
systemctl restart daphne
systemctl restart celery
```

---

## 📊 ÉTAPE 4: Test après Correction

Après avoir appliqué une correction, testez l'inscription depuis le frontend Angular :

1. Ouvrez la console du navigateur (F12)
2. Allez sur la page d'inscription patient
3. Remplissez le formulaire
4. Soumettez et observez les logs

**Attendu:** 
- Réponse HTTP 201 Created
- Objet JSON avec les données de l'utilisateur
- Redirection vers le dashboard patient

---

## 🐛 Erreurs Connues et Solutions

### Erreur: "Wallet matching query does not exist"

**Solution:** Le signal de création de wallet ne s'est pas déclenché

```bash
cd /root/hopms5_backend/Api
source /root/hopms5_backend/env/bin/activate
python manage.py shell

# Dans le shell Python
from django.contrib.auth.models import User
from wallets.models import Wallet

# Créer les wallets manquants
for user in User.objects.all():
    if not hasattr(user, 'wallet'):
        Wallet.objects.create(user=user, solde=0, devise='XAF')
        print(f"Wallet créé pour {user.username}")
```

### Erreur: "Patient matching query does not exist"

**Solution:** Le patient n'a pas été créé lors de l'inscription

```bash
# Vérifier le code du serializer
cd /root/hopms5_backend/Api
grep -A 20 "if role == 'PATIENT':" users/serializers.py
```

### Erreur: "UNIQUE constraint failed"

**Solution:** L'email ou le username existe déjà

```bash
cd /root/hopms5_backend/Api
source /root/hopms5_backend/env/bin/activate
python manage.py shell

# Vérifier si l'utilisateur existe
from django.contrib.auth.models import User
User.objects.filter(email='magrigah@gmail.com').exists()

# Si oui, le supprimer (DEV SEULEMENT)
User.objects.filter(email='magrigah@gmail.com').delete()
```

---

## 📝 Commandes Utiles

### Voir les logs en temps réel

```bash
# Logs Gunicorn
tail -f /var/log/gunicorn/error.log

# Logs Nginx
tail -f /var/log/nginx/error.log

# Logs système
journalctl -u gunicorn -f
```

### Redémarrer les services

```bash
systemctl restart gunicorn
systemctl restart nginx
systemctl status gunicorn --no-pager
systemctl status nginx --no-pager
```

### Tester l'API en ligne de commande

```bash
curl -X POST https://hopms5.online/api/users/register/ \
  -H "Content-Type: application/json" \
  -d '{
    "username": "test@example.com",
    "email": "test@example.com",
    "password": "Test123",
    "password_confirm": "Test123",
    "first_name": "Test",
    "last_name": "User",
    "telephone": "123456789",
    "role": "PATIENT"
  }' \
  -v
```

---

## 🎯 Checklist de Vérification

- [ ] Les logs Gunicorn ont été consultés
- [ ] Le test en ligne de commande a été exécuté
- [ ] Toutes les migrations sont appliquées
- [ ] La base de données est accessible
- [ ] Les permissions de fichiers sont correctes
- [ ] Les services sont redémarrés
- [ ] L'inscription fonctionne depuis le frontend

---

## 📞 Prochaines Étapes

1. **Connectez-vous à votre serveur en SSH**
2. **Exécutez le script de diagnostic** : `./tmp_rovodev_fix_server_registration.sh`
3. **Lisez attentivement les logs d'erreur**
4. **Partagez-moi les logs** pour que je puisse vous aider davantage

---

## 🚀 Scripts Disponibles

Les scripts suivants ont été créés pour vous aider :

1. **tmp_rovodev_fix_server_registration.sh** - Diagnostic complet
2. **tmp_rovodev_enable_debug.sh** - Activer DEBUG temporairement
3. **tmp_rovodev_simple_diagnostic.sh** - Voir les logs en temps réel

**Pour les utiliser :**
```bash
cd /root
chmod +x tmp_rovodev_*.sh
./tmp_rovodev_fix_server_registration.sh
```

---

**Note:** Le code fonctionne localement, donc le problème est lié à la configuration du serveur ou de la base de données en production.
