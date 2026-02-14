# 🚀 FIX RAPIDE - Communication Frontend/Backend PostgreSQL

## 📋 Situation
✅ Tout est déjà déployé sur hopms5.online  
❌ Frontend ne communique pas avec le backend  
❌ Django utilise SQLite au lieu de PostgreSQL

## 🔧 Solution Rapide (5 minutes)

### Sur Windows (PowerShell):

```powershell
# 1. Transférer le script de correction
scp "fix_postgresql_connection.sh" root@72.62.17.83:/tmp/

# 2. Se connecter au serveur
ssh root@72.62.17.83
```

### Sur le Serveur:

```bash
# 3. Exécuter le script de correction
chmod +x /tmp/fix_postgresql_connection.sh
bash /tmp/fix_postgresql_connection.sh
```

**C'est tout ! Le script va:**
1. ✅ Configurer PostgreSQL
2. ✅ Créer la base de données
3. ✅ Installer psycopg2
4. ✅ Mettre à jour settings_prod.py
5. ✅ Exécuter les migrations
6. ✅ Redémarrer les services

---

## 🔍 Vérification Après Fix

```bash
# Vérifier les services
sudo systemctl status postgresql
sudo systemctl status hopms5-daphne
sudo systemctl status nginx

# Tester l'API
curl http://localhost:8001/api/

# Voir les logs si problème
sudo journalctl -u hopms5-daphne -n 50
```

---

## 🐛 Si Problème Persiste

### 1. Vérifier les logs Django
```bash
sudo journalctl -u hopms5-daphne -n 100 --no-pager
```

### 2. Vérifier la connexion PostgreSQL
```bash
sudo -u postgres psql -d hopms5_db -c "\dt"
```

### 3. Tester manuellement
```bash
source /var/www/hopms5/venv/bin/activate
cd /var/www/hopms5/backend
python manage.py check --settings=Api.settings_prod
```

### 4. Redémarrer manuellement
```bash
sudo systemctl restart postgresql
sudo systemctl restart hopms5-daphne
sudo systemctl restart nginx
```

---

## 📞 Commandes Utiles

### Créer un superutilisateur
```bash
source /var/www/hopms5/venv/bin/activate
cd /var/www/hopms5/backend
python manage.py createsuperuser --settings=Api.settings_prod
```

### Voir les tables créées
```bash
sudo -u postgres psql -d hopms5_db -c "\dt"
```

### Tester depuis votre navigateur
- Frontend: https://hopms5.online
- API: https://hopms5.online/api/
- Admin: https://hopms5.online/admin/

---

## 🔐 Informations de Connexion PostgreSQL

```
Database:  hopms5_db
User:      hopms5_user
Password:  Hopms5Secure@2025#
Host:      localhost
Port:      5432
```

---

**⏱️ Temps estimé: 5 minutes**  
**🎯 Aucun arrêt de service prolongé**
