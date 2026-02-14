#!/bin/bash
# =============================================================================
# SCRIPT DE CORRECTION - CONNEXION POSTGRESQL POUR HOPMS5
# Ce script configure PostgreSQL sur un déploiement existant
# =============================================================================

set -e

echo "=========================================="
echo "  FIX POSTGRESQL - HOPMS5"
echo "=========================================="

# Variables
DB_NAME="hopms5_db"
DB_USER="hopms5_user"
DB_PASSWORD="Hopms5Secure@2025#"
BACKEND_DIR="/var/www/hopms5/backend"
VENV_DIR="/var/www/hopms5/venv"

# =============================================================================
# ÉTAPE 1: Vérifier PostgreSQL
# =============================================================================
echo ""
echo "[1/6] Vérification de PostgreSQL..."

if ! systemctl is-active --quiet postgresql; then
    echo "PostgreSQL n'est pas démarré. Démarrage..."
    systemctl start postgresql
    systemctl enable postgresql
fi

echo "✓ PostgreSQL actif"

# =============================================================================
# ÉTAPE 2: Créer la base de données et l'utilisateur
# =============================================================================
echo ""
echo "[2/6] Configuration de la base de données..."

# Créer l'utilisateur et la base de données
sudo -u postgres psql << EOF
-- Créer l'utilisateur s'il n'existe pas
DO \$\$
BEGIN
    IF NOT EXISTS (SELECT FROM pg_catalog.pg_user WHERE usename = '$DB_USER') THEN
        CREATE USER $DB_USER WITH PASSWORD '$DB_PASSWORD';
    END IF;
END
\$\$;

-- Créer la base de données si elle n'existe pas
SELECT 'CREATE DATABASE $DB_NAME OWNER $DB_USER'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = '$DB_NAME')\gexec

-- Accorder tous les privilèges
GRANT ALL PRIVILEGES ON DATABASE $DB_NAME TO $DB_USER;
EOF

# Configuration pg_hba.conf
PG_VERSION=$(psql --version | grep -oP '\d+' | head -1)
PG_HBA_CONF="/etc/postgresql/$PG_VERSION/main/pg_hba.conf"

if ! grep -q "host $DB_NAME $DB_USER 127.0.0.1/32 md5" $PG_HBA_CONF; then
    echo "# Configuration pour HOPMS5" >> $PG_HBA_CONF
    echo "host    $DB_NAME    $DB_USER    127.0.0.1/32    md5" >> $PG_HBA_CONF
    echo "host    $DB_NAME    $DB_USER    ::1/128         md5" >> $PG_HBA_CONF
    systemctl restart postgresql
fi

echo "✓ Base de données configurée: $DB_NAME"

# =============================================================================
# ÉTAPE 3: Installer psycopg2
# =============================================================================
echo ""
echo "[3/6] Installation du driver PostgreSQL..."

# Installer libpq-dev si nécessaire
apt-get install -y libpq-dev python3-dev

# Activer l'environnement virtuel et installer psycopg2
source $VENV_DIR/bin/activate
pip install psycopg2-binary

echo "✓ psycopg2-binary installé"

# =============================================================================
# ÉTAPE 4: Mettre à jour settings_prod.py
# =============================================================================
echo ""
echo "[4/6] Mise à jour de settings_prod.py..."

# Créer ou mettre à jour settings_prod.py
cat > $BACKEND_DIR/Api/settings_prod.py << 'SETTINGS_EOF'
from .settings import *
import os

DEBUG = False
ALLOWED_HOSTS = ['hopms5.online', 'www.hopms5.online', '72.62.17.83', 'localhost']

# =============================================================================
# CONFIGURATION POSTGRESQL POUR PRODUCTION
# =============================================================================
DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.postgresql',
        'NAME': 'hopms5_db',
        'USER': 'hopms5_user',
        'PASSWORD': 'Hopms5Secure@2025#',
        'HOST': 'localhost',
        'PORT': '5432',
        'CONN_MAX_AGE': 600,
        'OPTIONS': {
            'connect_timeout': 10,
        },
    }
}

# Sécurité
SECURE_BROWSER_XSS_FILTER = True
SECURE_CONTENT_TYPE_NOSNIFF = True
X_FRAME_OPTIONS = 'DENY'

# CORS pour le frontend
CORS_ALLOWED_ORIGINS = [
    "https://hopms5.online",
    "https://www.hopms5.online",
    "http://hopms5.online",
    "http://www.hopms5.online",
]

# Static files
STATIC_ROOT = '/var/www/hopms5/backend/staticfiles_collected/'

# Media files  
MEDIA_ROOT = '/var/www/hopms5/backend/media/'
MEDIA_URL = '/media/'

# Freemopay callback URL
FREEMOPAY_CALLBACK_URL = 'https://hopms5.online/api/transactions/webhook/freemopay/'

# Logging
LOGGING = {
    'version': 1,
    'disable_existing_loggers': False,
    'formatters': {
        'verbose': {
            'format': '{levelname} {asctime} {module} {message}',
            'style': '{',
        },
    },
    'handlers': {
        'file': {
            'level': 'ERROR',
            'class': 'logging.FileHandler',
            'filename': '/var/log/hopms5/django_errors.log',
            'formatter': 'verbose',
        },
    },
    'root': {
        'handlers': ['file'],
        'level': 'INFO',
    },
}
SETTINGS_EOF

echo "✓ settings_prod.py créé avec PostgreSQL"

# =============================================================================
# ÉTAPE 5: Exécuter les migrations
# =============================================================================
echo ""
echo "[5/6] Exécution des migrations Django..."

cd $BACKEND_DIR
export DJANGO_SETTINGS_MODULE=Api.settings_prod
source $VENV_DIR/bin/activate

python manage.py migrate --noinput

echo "✓ Migrations exécutées"

# =============================================================================
# ÉTAPE 6: Redémarrer les services
# =============================================================================
echo ""
echo "[6/6] Redémarrage des services..."

# Redémarrer Daphne
systemctl restart hopms5-daphne

# Redémarrer Nginx
systemctl restart nginx

echo "✓ Services redémarrés"

# =============================================================================
# VÉRIFICATION
# =============================================================================
echo ""
echo "=========================================="
echo "  VÉRIFICATION"
echo "=========================================="

# Vérifier que Daphne fonctionne
if systemctl is-active --quiet hopms5-daphne; then
    echo "✓ hopms5-daphne: ACTIF"
else
    echo "✗ hopms5-daphne: ERREUR"
fi

# Vérifier que PostgreSQL fonctionne
if systemctl is-active --quiet postgresql; then
    echo "✓ PostgreSQL: ACTIF"
else
    echo "✗ PostgreSQL: ERREUR"
fi

# Vérifier que Nginx fonctionne
if systemctl is-active --quiet nginx; then
    echo "✓ Nginx: ACTIF"
else
    echo "✗ Nginx: ERREUR"
fi

# Test de connexion à la base de données
echo ""
echo "Test de connexion à PostgreSQL..."
if sudo -u postgres psql -d $DB_NAME -c "SELECT 1;" > /dev/null 2>&1; then
    echo "✓ Connexion PostgreSQL: OK"
else
    echo "✗ Connexion PostgreSQL: ERREUR"
fi

# Test de l'API
echo ""
echo "Test de l'API Django..."
if curl -s http://localhost:8001/api/ > /dev/null 2>&1; then
    echo "✓ API Django: OK"
else
    echo "✗ API Django: ERREUR (voir les logs)"
fi

echo ""
echo "=========================================="
echo "  CONFIGURATION TERMINÉE!"
echo "=========================================="
echo ""
echo "📋 INFORMATIONS:"
echo "  Database:  $DB_NAME"
echo "  User:      $DB_USER"
echo "  Host:      localhost"
echo "  Port:      5432"
echo ""
echo "🔍 COMMANDES DE VÉRIFICATION:"
echo ""
echo "  # Voir les logs Django:"
echo "  sudo journalctl -u hopms5-daphne -n 50"
echo ""
echo "  # Voir les logs d'erreur:"
echo "  sudo tail -f /var/log/hopms5/django_errors.log"
echo ""
echo "  # Tester l'API:"
echo "  curl http://localhost:8001/api/"
echo ""
echo "  # Créer un superutilisateur:"
echo "  source $VENV_DIR/bin/activate"
echo "  cd $BACKEND_DIR"
echo "  python manage.py createsuperuser --settings=Api.settings_prod"
echo ""
echo "🌐 URLs:"
echo "  Frontend: https://hopms5.online"
echo "  API:      https://hopms5.online/api/"
echo "  Admin:    https://hopms5.online/admin/"
echo ""
