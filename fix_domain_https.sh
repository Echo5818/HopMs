#!/bin/bash

# =============================================================================
# Script pour corriger le domaine et activer HTTPS
# =============================================================================

echo "=========================================="
echo "  CONFIGURATION DOMAINE ET HTTPS"
echo "=========================================="
echo ""

# Arrêter si erreur
set -e

# =============================================================================
# ÉTAPE 1: Configuration Nginx pour bloquer l'accès par IP
# =============================================================================
echo "[1/4] Configuration Nginx pour forcer l'utilisation du domaine..."

cat > /etc/nginx/sites-available/hopms5 << 'NGINX_EOF'
# Bloquer l'accès direct par IP
server {
    listen 80 default_server;
    listen [::]:80 default_server;
    server_name _;
    return 444;
}

# Configuration HTTP pour hopms5.online
server {
    listen 80;
    listen [::]:80;
    server_name hopms5.online www.hopms5.online;
    
    location /.well-known/acme-challenge/ {
        root /var/www/html;
    }
    
    location / {
        root /var/www/hopms5/frontend;
        index index.html;
        try_files $uri $uri/ /index.html;
    }
    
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
    
    location /admin/ {
        proxy_pass http://127.0.0.1:8001;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
    
    location /static/ {
        alias /var/www/hopms5/backend/staticfiles_collected/;
    }
    
    location /media/ {
        alias /var/www/hopms5/backend/media/;
    }
    
    location /ws/ {
        proxy_pass http://127.0.0.1:8001;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_read_timeout 86400;
    }
    
    location /swagger/ {
        proxy_pass http://127.0.0.1:8001;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
NGINX_EOF

echo "✓ Configuration Nginx mise à jour"

# =============================================================================
# ÉTAPE 2: Tester et recharger Nginx
# =============================================================================
echo ""
echo "[2/4] Test de la configuration Nginx..."

if nginx -t; then
    echo "✓ Configuration Nginx valide"
    systemctl reload nginx
    echo "✓ Nginx rechargé"
else
    echo "✗ Erreur dans la configuration Nginx"
    exit 1
fi

# =============================================================================
# ÉTAPE 3: Vérifier que Certbot est installé
# =============================================================================
echo ""
echo "[3/4] Vérification de Certbot..."

if ! command -v certbot &> /dev/null; then
    echo "Installation de Certbot..."
    apt-get update
    apt-get install -y certbot python3-certbot-nginx
    echo "✓ Certbot installé"
else
    echo "✓ Certbot déjà installé"
fi

# =============================================================================
# ÉTAPE 4: Configurer SSL avec Let's Encrypt
# =============================================================================
echo ""
echo "[4/4] Configuration SSL avec Let's Encrypt..."
echo ""
echo "IMPORTANT: Assurez-vous que:"
echo "  - Le domaine hopms5.online pointe vers ce serveur"
echo "  - Le port 80 est ouvert"
echo "  - Le port 443 est ouvert"
echo ""
read -p "Continuer avec la configuration SSL? (o/n) " -n 1 -r
echo ""

if [[ $REPLY =~ ^[Oo]$ ]]; then
    certbot --nginx -d hopms5.online -d www.hopms5.online --non-interactive --agree-tos --register-unsafely-without-email --redirect
    
    if [ $? -eq 0 ]; then
        echo ""
        echo "=========================================="
        echo "  ✓ SSL CONFIGURÉ AVEC SUCCÈS!"
        echo "=========================================="
        echo ""
        echo "Votre site est maintenant accessible en HTTPS:"
        echo "  - Frontend: https://hopms5.online"
        echo "  - API: https://hopms5.online/api/"
        echo "  - Admin: https://hopms5.online/admin/"
        echo "  - Swagger: https://hopms5.online/swagger/"
        echo ""
    else
        echo ""
        echo "✗ La configuration SSL a échoué"
        echo "Réessayez avec: certbot --nginx -d hopms5.online -d www.hopms5.online"
        echo ""
    fi
else
    echo "Configuration SSL annulée."
    echo "Pour configurer SSL plus tard:"
    echo "  certbot --nginx -d hopms5.online -d www.hopms5.online"
fi

# =============================================================================
# ÉTAPE 5: Mettre à jour Django pour HTTPS
# =============================================================================
echo ""
echo "[5/5] Mise à jour des paramètres Django pour HTTPS..."

SETTINGS_FILE="/var/www/hopms5/backend/Api/settings.py"

if [ -f "$SETTINGS_FILE" ]; then
    if ! grep -q "SECURE_SSL_REDIRECT" "$SETTINGS_FILE"; then
        cat >> "$SETTINGS_FILE" << 'DJANGO_SETTINGS'

# Configuration HTTPS
SECURE_SSL_REDIRECT = True
SECURE_PROXY_SSL_HEADER = ('HTTP_X_FORWARDED_PROTO', 'https')
SESSION_COOKIE_SECURE = True
CSRF_COOKIE_SECURE = True
SECURE_BROWSER_XSS_FILTER = True
SECURE_CONTENT_TYPE_NOSNIFF = True
X_FRAME_OPTIONS = 'DENY'
DJANGO_SETTINGS

        echo "✓ Paramètres HTTPS ajoutés à Django"
        systemctl restart hopms5-daphne
        echo "✓ Service Daphne redémarré"
    else
        echo "✓ Paramètres HTTPS déjà configurés"
    fi
else
    echo "⚠ Fichier settings.py non trouvé"
fi

echo ""
echo "=========================================="
echo "  CONFIGURATION TERMINÉE!"
echo "=========================================="
echo ""
