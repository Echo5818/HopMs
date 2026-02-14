#!/bin/bash
# =============================================================================
# SCRIPT DE DÉPLOIEMENT HOPMS5 sur hopms5.online
# Serveur: 72.62.17.83
# =============================================================================

set -e

echo "=========================================="
echo "  DÉPLOIEMENT HOPMS5 - hopms5.online"
echo "=========================================="

# Variables
DOMAIN="hopms5.online"
BACKEND_DIR="/var/www/hopms5/backend"
FRONTEND_DIR="/var/www/hopms5/frontend"
VENV_DIR="/var/www/hopms5/venv"

# =============================================================================
# ÉTAPE 1: Mise à jour du système et installation des dépendances
# =============================================================================
echo ""
echo "[1/8] Installation des dépendances système..."
apt-get update
apt-get install -y python3 python3-pip python3-venv nginx certbot python3-certbot-nginx redis-server postgresql postgresql-contrib libpq-dev python3-dev unzip curl

# Démarrer Redis
systemctl enable redis-server
systemctl start redis-server

# =============================================================================
# ÉTAPE 2: Configuration de PostgreSQL
# =============================================================================
echo ""
echo "[2/8] Configuration de PostgreSQL..."

# Démarrer PostgreSQL
systemctl enable postgresql
systemctl start postgresql

# Variables pour PostgreSQL
DB_NAME="hopms5_db"
DB_USER="hopms5_user"
DB_PASSWORD="Hopms5Secure@2025#"

# Créer la base de données et l'utilisateur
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
PG_VERSION=\$(psql --version | grep -oP '\d+' | head -1)
PG_HBA_CONF="/etc/postgresql/\$PG_VERSION/main/pg_hba.conf"

if ! grep -q "host $DB_NAME $DB_USER 127.0.0.1/32 md5" \$PG_HBA_CONF; then
    echo "# Configuration pour HOPMS5" >> \$PG_HBA_CONF
    echo "host    $DB_NAME    $DB_USER    127.0.0.1/32    md5" >> \$PG_HBA_CONF
    echo "host    $DB_NAME    $DB_USER    ::1/128         md5" >> \$PG_HBA_CONF
fi

systemctl restart postgresql

echo "✓ PostgreSQL configuré - Base de données: $DB_NAME"

# =============================================================================
# ÉTAPE 3: Création des répertoires
# =============================================================================
echo ""
echo "[3/8] Création des répertoires..."
mkdir -p $BACKEND_DIR
mkdir -p $FRONTEND_DIR
mkdir -p /var/log/hopms5

# =============================================================================
# ÉTAPE 4: Extraction du Backend
# =============================================================================
echo ""
echo "[4/8] Configuration du Backend Django..."

# Extraire le backend (supposé déjà uploadé dans /tmp)
cd /tmp
if [ -f "hopms5_backend.zip" ]; then
    unzip -o hopms5_backend.zip -d /tmp/
    cp -r /tmp/hopms5_backend/Api/* $BACKEND_DIR/
fi

# Créer l'environnement virtuel
python3 -m venv $VENV_DIR
source $VENV_DIR/bin/activate

# Installer les dépendances
cd $BACKEND_DIR
pip install --upgrade pip
pip install -r requirements.txt
pip install gunicorn psycopg2-binary

# =============================================================================
# ÉTAPE 5: Configuration Django pour production
# =============================================================================
echo ""
echo "[5/8] Configuration Django pour production..."

# Modifier settings.py pour la production avec PostgreSQL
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
        'NAME': os.getenv('DB_NAME', 'hopms5_db'),
        'USER': os.getenv('DB_USER', 'hopms5_user'),
        'PASSWORD': os.getenv('DB_PASSWORD', 'Hopms5Secure@2025#'),
        'HOST': os.getenv('DB_HOST', 'localhost'),
        'PORT': os.getenv('DB_PORT', '5432'),
        'CONN_MAX_AGE': 600,  # Connexions persistantes pendant 10 minutes
        'OPTIONS': {
            'connect_timeout': 10,
        },
    }
}

# Sécurité
SECURE_BROWSER_XSS_FILTER = True
SECURE_CONTENT_TYPE_NOSNIFF = True
X_FRAME_OPTIONS = 'DENY'

# HTTPS en production (décommenter après configuration SSL)
# SECURE_SSL_REDIRECT = True
# SESSION_COOKIE_SECURE = True
# CSRF_COOKIE_SECURE = True
# SECURE_HSTS_SECONDS = 31536000
# SECURE_HSTS_INCLUDE_SUBDOMAINS = True
# SECURE_HSTS_PRELOAD = True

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

# Logging pour production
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
        'console': {
            'level': 'INFO',
            'class': 'logging.StreamHandler',
            'formatter': 'verbose',
        },
    },
    'root': {
        'handlers': ['file', 'console'],
        'level': 'INFO',
    },
    'loggers': {
        'django': {
            'handlers': ['file', 'console'],
            'level': 'INFO',
            'propagate': False,
        },
    },
}
SETTINGS_EOF

# Collecter les fichiers statiques
export DJANGO_SETTINGS_MODULE=Api.settings_prod
python manage.py collectstatic --noinput
python manage.py migrate --noinput

# =============================================================================
# ÉTAPE 6: Extraction du Frontend
# =============================================================================
echo ""
echo "[6/8] Configuration du Frontend Angular..."

cd /tmp
if [ -f "hopms5_frontend.zip" ]; then
    unzip -o hopms5_frontend.zip -d /tmp/
    cp -r /tmp/hopms5_frontend/dist/hopms5/browser/* $FRONTEND_DIR/
fi

# =============================================================================
# ÉTAPE 7: Configuration des services systemd
# =============================================================================
echo ""
echo "[7/8] Configuration des services systemd..."

# Service Daphne (ASGI)
cat > /etc/systemd/system/hopms5-daphne.service << 'SERVICE_EOF'
[Unit]
Description=HOPMS5 Daphne ASGI Server
After=network.target redis-server.service

[Service]
Type=simple
User=www-data
Group=www-data
WorkingDirectory=/var/www/hopms5/backend
Environment="DJANGO_SETTINGS_MODULE=Api.settings_prod"
ExecStart=/var/www/hopms5/venv/bin/daphne -b 127.0.0.1 -p 8001 Api.asgi:application
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
SERVICE_EOF

# Service Celery Worker
cat > /etc/systemd/system/hopms5-celery.service << 'SERVICE_EOF'
[Unit]
Description=HOPMS5 Celery Worker
After=network.target redis-server.service

[Service]
Type=forking
User=www-data
Group=www-data
WorkingDirectory=/var/www/hopms5/backend
Environment="DJANGO_SETTINGS_MODULE=Api.settings_prod"
ExecStart=/var/www/hopms5/venv/bin/celery -A Api multi start worker --pidfile=/var/run/celery/%n.pid --logfile=/var/log/hopms5/celery-%n.log --loglevel=info
ExecStop=/var/www/hopms5/venv/bin/celery -A Api multi stopwait worker --pidfile=/var/run/celery/%n.pid
ExecReload=/var/www/hopms5/venv/bin/celery -A Api multi restart worker --pidfile=/var/run/celery/%n.pid --logfile=/var/log/hopms5/celery-%n.log --loglevel=info
Restart=always

[Install]
WantedBy=multi-user.target
SERVICE_EOF

# Service Celery Beat
cat > /etc/systemd/system/hopms5-celerybeat.service << 'SERVICE_EOF'
[Unit]
Description=HOPMS5 Celery Beat Scheduler
After=network.target redis-server.service

[Service]
Type=simple
User=www-data
Group=www-data
WorkingDirectory=/var/www/hopms5/backend
Environment="DJANGO_SETTINGS_MODULE=Api.settings_prod"
ExecStart=/var/www/hopms5/venv/bin/celery -A Api beat --loglevel=info --logfile=/var/log/hopms5/celerybeat.log
Restart=always

[Install]
WantedBy=multi-user.target
SERVICE_EOF

# Créer le répertoire pour les PID Celery
mkdir -p /var/run/celery
chown www-data:www-data /var/run/celery

# Permissions
chown -R www-data:www-data /var/www/hopms5
chown -R www-data:www-data /var/log/hopms5

# Activer et démarrer les services
systemctl daemon-reload
systemctl enable hopms5-daphne hopms5-celery hopms5-celerybeat
systemctl start hopms5-daphne
# systemctl start hopms5-celery hopms5-celerybeat  # Décommenter si Celery est nécessaire

# =============================================================================
# ÉTAPE 8: Configuration Nginx
# =============================================================================
echo ""
echo "[8/8] Configuration Nginx..."

cat > /etc/nginx/sites-available/hopms5 << 'NGINX_EOF'
# Bloquer l'accès direct par IP - Rediriger vers le domaine
server {
    listen 80 default_server;
    listen [::]:80 default_server;
    server_name _;
    return 444;  # Fermer la connexion sans réponse
}

# Configuration pour hopms5.online
server {
    listen 80;
    listen [::]:80;
    server_name hopms5.online www.hopms5.online;
    
    # Pour Certbot
    location /.well-known/acme-challenge/ {
        root /var/www/html;
    }
    
    # Frontend Angular
    location / {
        root /var/www/hopms5/frontend;
        index index.html;
        try_files $uri $uri/ /index.html;
    }
    
    # API Backend
    location /api/ {
        proxy_pass http://127.0.0.1:8001;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_read_timeout 86400;
    }
    
    # Django Admin
    location /admin/ {
        proxy_pass http://127.0.0.1:8001;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
    
    # Static files Django
    location /static/ {
        alias /var/www/hopms5/backend/staticfiles_collected/;
    }
    
    # Media files
    location /media/ {
        alias /var/www/hopms5/backend/media/;
    }
    
    # WebSocket pour vidéoconférences
    location /ws/ {
        proxy_pass http://127.0.0.1:8001;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_read_timeout 86400;
    }
    
    # Swagger API Documentation
    location /swagger/ {
        proxy_pass http://127.0.0.1:8001;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
NGINX_EOF

# Activer le site
ln -sf /etc/nginx/sites-available/hopms5 /etc/nginx/sites-enabled/
rm -f /etc/nginx/sites-enabled/default

# Tester et recharger Nginx
nginx -t && systemctl reload nginx

echo ""
echo "=========================================="
echo "  DÉPLOIEMENT INITIAL TERMINÉ!"
echo "=========================================="
echo ""
echo "Prochaines étapes:"
echo "1. Vérifier que le DNS de hopms5.online pointe vers 72.62.17.83"
echo "2. Exécuter: certbot --nginx -d hopms5.online -d www.hopms5.online"
echo "3. Tester: https://hopms5.online"
echo ""
echo "Services:"
echo "  - Frontend: http://hopms5.online"
echo "  - API: http://hopms5.online/api/"
echo "  - Admin: http://hopms5.online/admin/"
echo "  - Swagger: http://hopms5.online/swagger/"
echo ""
