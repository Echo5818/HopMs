#!/bin/bash
# =============================================================================
# SCRIPT DE CONFIGURATION POSTGRESQL POUR HOPMS5
# Ce script installe et configure PostgreSQL pour l'application hopms5.online
# =============================================================================

set -e

echo "=========================================="
echo "  CONFIGURATION POSTGRESQL - HOPMS5"
echo "=========================================="

# Variables de configuration
DB_NAME="hopms5_db"
DB_USER="hopms5_user"
DB_PASSWORD="Hopms5Secure@2025#"
DB_HOST="localhost"
DB_PORT="5432"

# =============================================================================
# ÉTAPE 1: Installation de PostgreSQL
# =============================================================================
echo ""
echo "[1/5] Installation de PostgreSQL..."

# Installer PostgreSQL et contrib
apt-get update
apt-get install -y postgresql postgresql-contrib

# Démarrer et activer PostgreSQL
systemctl enable postgresql
systemctl start postgresql

echo "✓ PostgreSQL installé et démarré"

# =============================================================================
# ÉTAPE 2: Création de la base de données et de l'utilisateur
# =============================================================================
echo ""
echo "[2/5] Création de la base de données et de l'utilisateur..."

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

-- Se connecter à la base de données et configurer les permissions
\c $DB_NAME

-- Donner les permissions sur le schéma public
GRANT ALL ON SCHEMA public TO $DB_USER;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO $DB_USER;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO $DB_USER;

-- Configurer les permissions par défaut pour les futurs objets
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO $DB_USER;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO $DB_USER;

EOF

echo "✓ Base de données '$DB_NAME' et utilisateur '$DB_USER' créés"

# =============================================================================
# ÉTAPE 3: Configuration de PostgreSQL pour accepter les connexions
# =============================================================================
echo ""
echo "[3/5] Configuration de PostgreSQL..."

# Trouver le fichier pg_hba.conf
PG_VERSION=$(psql --version | grep -oP '\d+' | head -1)
PG_HBA_CONF="/etc/postgresql/$PG_VERSION/main/pg_hba.conf"

# Sauvegarder le fichier original
cp $PG_HBA_CONF ${PG_HBA_CONF}.backup

# Ajouter la configuration pour l'authentification md5
if ! grep -q "host $DB_NAME $DB_USER 127.0.0.1/32 md5" $PG_HBA_CONF; then
    echo "# Configuration pour HOPMS5" >> $PG_HBA_CONF
    echo "host    $DB_NAME    $DB_USER    127.0.0.1/32    md5" >> $PG_HBA_CONF
    echo "host    $DB_NAME    $DB_USER    ::1/128         md5" >> $PG_HBA_CONF
fi

# Redémarrer PostgreSQL pour appliquer les changements
systemctl restart postgresql

echo "✓ PostgreSQL configuré"

# =============================================================================
# ÉTAPE 4: Installation du driver Python PostgreSQL
# =============================================================================
echo ""
echo "[4/5] Installation du driver Python psycopg2..."

# Activer l'environnement virtuel
source /var/www/hopms5/venv/bin/activate

# Installer les dépendances système nécessaires pour psycopg2
apt-get install -y libpq-dev python3-dev

# Installer psycopg2-binary
pip install psycopg2-binary

echo "✓ psycopg2-binary installé"

# =============================================================================
# ÉTAPE 5: Migration de SQLite vers PostgreSQL (optionnel)
# =============================================================================
echo ""
echo "[5/5] Migration des données..."

cd /var/www/hopms5/backend

# Vérifier si la base SQLite existe avec des données
if [ -f "db.sqlite3" ]; then
    # Sauvegarder les données de SQLite
    echo "Sauvegarde des données SQLite..."
    python manage.py dumpdata --natural-foreign --natural-primary \
        --exclude contenttypes --exclude auth.permission \
        --exclude admin.logentry --exclude sessions.session \
        --settings=Api.settings > /tmp/sqlite_data.json
    
    echo "✓ Données SQLite sauvegardées dans /tmp/sqlite_data.json"
    echo ""
    echo "Pour importer les données dans PostgreSQL après avoir configuré settings_prod.py:"
    echo "  python manage.py loaddata /tmp/sqlite_data.json --settings=Api.settings_prod"
else
    echo "Aucune base SQLite trouvée. Migration ignorée."
fi

# =============================================================================
# RÉSUMÉ DE LA CONFIGURATION
# =============================================================================
echo ""
echo "=========================================="
echo "  CONFIGURATION TERMINÉE!"
echo "=========================================="
echo ""
echo "📋 INFORMATIONS DE CONNEXION POSTGRESQL:"
echo "  Database:  $DB_NAME"
echo "  User:      $DB_USER"
echo "  Password:  $DB_PASSWORD"
echo "  Host:      $DB_HOST"
echo "  Port:      $DB_PORT"
echo ""
echo "⚠️  PROCHAINES ÉTAPES:"
echo "  1. Le script de déploiement va créer settings_prod.py avec PostgreSQL"
echo "  2. Exécutez: python manage.py migrate --settings=Api.settings_prod"
echo "  3. Créez un superutilisateur: python manage.py createsuperuser --settings=Api.settings_prod"
echo "  4. (Optionnel) Importez les données: python manage.py loaddata /tmp/sqlite_data.json --settings=Api.settings_prod"
echo ""
echo "🔒 SÉCURITÉ:"
echo "  - Sauvegardez ces informations dans un endroit sécurisé"
echo "  - Ne les partagez jamais publiquement"
echo ""
