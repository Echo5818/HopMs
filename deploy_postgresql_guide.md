# 🚀 Guide de Déploiement HOPMS5 avec PostgreSQL

## 📋 Problème Résolu

Votre frontend ne communiquait pas avec la base de données car :
1. ❌ Django utilisait **SQLite** au lieu de **PostgreSQL**
2. ❌ Le driver PostgreSQL (`psycopg2`) n'était pas installé
3. ❌ La configuration `settings_prod.py` n'avait pas la connexion PostgreSQL

## ✅ Solution Mise en Place

J'ai créé une configuration complète qui :
- ✅ Installe et configure PostgreSQL automatiquement
- ✅ Crée la base de données `hopms5_db` et l'utilisateur `hopms5_user`
- ✅ Configure Django pour utiliser PostgreSQL en production
- ✅ Installe le driver `psycopg2-binary`
- ✅ Configure les migrations et permissions

---

## 🔧 Instructions de Déploiement

### Option 1 : Déploiement Complet (RECOMMANDÉ)

Cette option installe tout automatiquement (PostgreSQL + Application).

#### Sur Windows (PowerShell) :

```powershell
# 1. Transférer les fichiers
scp "F:\projet\hops5\zip-hopms5\hopms5_backend.zip" root@72.62.17.83:/tmp/
scp "F:\projet\hops5\zip-hopms5\hopms5_frontend.zip" root@72.62.17.83:/tmp/
scp "deploy_hopms5.sh" root@72.62.17.83:/tmp/
```

```powershell
# 2. Se connecter au serveur
ssh root@72.62.17.83
```

```bash
# 3. Sur le serveur, exécuter le déploiement
chmod +x /tmp/deploy_hopms5.sh
bash /tmp/deploy_hopms5.sh
```

Le script va maintenant :
1. ✅ Installer PostgreSQL + dépendances
2. ✅ Créer la base de données et l'utilisateur
3. ✅ Configurer Django avec PostgreSQL
4. ✅ Exécuter les migrations
5. ✅ Déployer le frontend et backend
6. ✅ Configurer Nginx

---

### Option 2 : Configuration PostgreSQL Séparée

Si PostgreSQL est déjà installé mais mal configuré, utilisez le script dédié :

```bash
# Sur le serveur
chmod +x /tmp/configure_postgresql.sh
bash /tmp/configure_postgresql.sh
```

---

## 🔐 Informations de Connexion PostgreSQL

```
Database:  hopms5_db
User:      hopms5_user
Password:  Hopms5Secure@2025#
Host:      localhost
Port:      5432
```

**⚠️ SÉCURITÉ : Sauvegardez ces informations dans un endroit sécurisé !**

---

## 🧪 Vérification Après Déploiement

### 1. Vérifier PostgreSQL

```bash
# Vérifier que PostgreSQL fonctionne
sudo systemctl status postgresql

# Tester la connexion
sudo -u postgres psql -d hopms5_db -c "\dt"
```

### 2. Vérifier Django

```bash
# Activer l'environnement virtuel
source /var/www/hopms5/venv/bin/activate

# Tester la connexion à la base de données
cd /var/www/hopms5/backend
python manage.py dbshell --settings=Api.settings_prod
# Tapez \q pour quitter
```

### 3. Vérifier les Services

```bash
# Vérifier Daphne (Backend Django)
sudo systemctl status hopms5-daphne

# Vérifier Nginx
sudo systemctl status nginx

# Voir les logs en cas de problème
sudo journalctl -u hopms5-daphne -n 50
sudo tail -f /var/log/hopms5/django_errors.log
```

### 4. Tester l'API

```bash
# Depuis votre machine locale
curl https://hopms5.online/api/

# Depuis le serveur
curl http://localhost:8001/api/
```

---

## 🔧 Commandes de Maintenance

### Créer un Superutilisateur

```bash
source /var/www/hopms5/venv/bin/activate
cd /var/www/hopms5/backend
python manage.py createsuperuser --settings=Api.settings_prod
```

### Effectuer des Migrations

```bash
source /var/www/hopms5/venv/bin/activate
cd /var/www/hopms5/backend
python manage.py makemigrations --settings=Api.settings_prod
python manage.py migrate --settings=Api.settings_prod
```

### Redémarrer les Services

```bash
# Redémarrer le backend Django
sudo systemctl restart hopms5-daphne

# Redémarrer Nginx
sudo systemctl restart nginx

# Redémarrer PostgreSQL
sudo systemctl restart postgresql
```

### Voir les Logs

```bash
# Logs Django
sudo tail -f /var/log/hopms5/django_errors.log

# Logs Daphne
sudo journalctl -u hopms5-daphne -f

# Logs Nginx
sudo tail -f /var/nginx/error.log
```

---

## 🐛 Dépannage

### Problème : "FATAL: password authentication failed"

```bash
# Vérifier pg_hba.conf
PG_VERSION=$(psql --version | grep -oP '\d+' | head -1)
sudo nano /etc/postgresql/$PG_VERSION/main/pg_hba.conf

# Ajouter si manquant :
# host    hopms5_db    hopms5_user    127.0.0.1/32    md5

# Redémarrer PostgreSQL
sudo systemctl restart postgresql
```

### Problème : "could not connect to server"

```bash
# Vérifier que PostgreSQL écoute
sudo netstat -tlnp | grep 5432

# Vérifier les logs PostgreSQL
sudo tail -f /var/log/postgresql/postgresql-*.log
```

### Problème : "relation does not exist"

```bash
# Exécuter les migrations
source /var/www/hopms5/venv/bin/activate
cd /var/www/hopms5/backend
python manage.py migrate --settings=Api.settings_prod
```

### Problème : Frontend ne peut pas contacter l'API

1. **Vérifier que l'API répond :**
```bash
curl http://localhost:8001/api/
```

2. **Vérifier la configuration Nginx :**
```bash
sudo nginx -t
sudo systemctl restart nginx
```

3. **Vérifier les CORS :**
```bash
# Dans settings_prod.py, vérifier que hopms5.online est dans CORS_ALLOWED_ORIGINS
```

4. **Vérifier les logs Nginx :**
```bash
sudo tail -f /var/log/nginx/error.log
```

---

## 📊 Migration des Données SQLite vers PostgreSQL

Si vous avez des données existantes dans SQLite :

```bash
# 1. Sauvegarder les données de SQLite
cd /var/www/hopms5/backend
python manage.py dumpdata --natural-foreign --natural-primary \
    --exclude contenttypes --exclude auth.permission \
    --exclude admin.logentry --exclude sessions.session \
    > /tmp/sqlite_data.json

# 2. Basculer sur PostgreSQL et créer les tables
python manage.py migrate --settings=Api.settings_prod

# 3. Importer les données
python manage.py loaddata /tmp/sqlite_data.json --settings=Api.settings_prod
```

---

## 🔒 Sécurité Post-Déploiement

### 1. Activer HTTPS

Après avoir vérifié que tout fonctionne en HTTP :

```bash
# Installer le certificat SSL
sudo certbot --nginx -d hopms5.online -d www.hopms5.online
```

### 2. Activer les paramètres HTTPS

Éditer `/var/www/hopms5/backend/Api/settings_prod.py` et décommenter :

```python
SECURE_SSL_REDIRECT = True
SESSION_COOKIE_SECURE = True
CSRF_COOKIE_SECURE = True
SECURE_HSTS_SECONDS = 31536000
SECURE_HSTS_INCLUDE_SUBDOMAINS = True
SECURE_HSTS_PRELOAD = True
```

### 3. Changer les Mots de Passe

```bash
# Changer le mot de passe PostgreSQL
sudo -u postgres psql
\password hopms5_user
\q

# Mettre à jour dans settings_prod.py ou utiliser variables d'environnement
```

### 4. Configurer les Sauvegardes

```bash
# Créer un script de sauvegarde
sudo nano /usr/local/bin/backup_hopms5.sh
```

```bash
#!/bin/bash
BACKUP_DIR="/var/backups/hopms5"
DATE=$(date +%Y%m%d_%H%M%S)

mkdir -p $BACKUP_DIR

# Sauvegarde PostgreSQL
sudo -u postgres pg_dump hopms5_db > $BACKUP_DIR/hopms5_db_$DATE.sql

# Garder seulement les 7 derniers jours
find $BACKUP_DIR -name "hopms5_db_*.sql" -mtime +7 -delete
```

```bash
# Rendre exécutable
sudo chmod +x /usr/local/bin/backup_hopms5.sh

# Ajouter au cron (sauvegarde quotidienne à 2h du matin)
sudo crontab -e
# Ajouter : 0 2 * * * /usr/local/bin/backup_hopms5.sh
```

---

## 📞 Support

Si vous rencontrez des problèmes :

1. **Vérifier les logs** (voir section Dépannage)
2. **Vérifier les services** : `sudo systemctl status postgresql nginx hopms5-daphne`
3. **Tester la connectivité** : `curl`, `ping`, `telnet`

---

## ✅ Checklist Post-Déploiement

- [ ] PostgreSQL fonctionne (`sudo systemctl status postgresql`)
- [ ] Base de données créée (`sudo -u postgres psql -l | grep hopms5_db`)
- [ ] Migrations appliquées (`python manage.py showmigrations --settings=Api.settings_prod`)
- [ ] Superutilisateur créé (`python manage.py createsuperuser --settings=Api.settings_prod`)
- [ ] Backend répond (`curl http://localhost:8001/api/`)
- [ ] Nginx fonctionne (`sudo systemctl status nginx`)
- [ ] Frontend accessible (`curl https://hopms5.online/`)
- [ ] API accessible (`curl https://hopms5.online/api/`)
- [ ] Admin accessible (`https://hopms5.online/admin/`)
- [ ] SSL configuré (`certbot --nginx`)
- [ ] Sauvegardes configurées (cron)

---

## 🎉 Félicitations !

Votre application HOPMS5 est maintenant déployée avec PostgreSQL !

**URLs :**
- 🌐 Frontend : https://hopms5.online
- 🔧 API : https://hopms5.online/api/
- 👤 Admin : https://hopms5.online/admin/
- 📖 Swagger : https://hopms5.online/swagger/
