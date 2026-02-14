# Script PowerShell de deploiement pour modifier le texte de bienvenue de l'admin
# Modifie "Bienvenue sur Bentiga Admin" en "Bienvenue sur la page d'administration de HOPMS5"

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "Deploiement: Modification texte admin" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

# Configuration
$SERVER_USER = "bitnami"
$SERVER_HOST = "hopms5.online"
$BACKEND_PATH = "/home/bitnami/hopms5_backend/Api"
$SETTINGS_FILE = "$BACKEND_PATH/Api/settings.py"

Write-Host ""
Write-Host "1. Connexion au serveur et backup du fichier settings.py..." -ForegroundColor Yellow

# Commande 1: Backup
$backupCommand = @"
cp /home/bitnami/hopms5_backend/Api/Api/settings.py /home/bitnami/hopms5_backend/Api/Api/settings.py.backup_`$(date +%Y%m%d_%H%M%S)
echo 'Backup cree avec succes'
"@

ssh "${SERVER_USER}@${SERVER_HOST}" $backupCommand

Write-Host ""
Write-Host "2. Modification du texte de bienvenue..." -ForegroundColor Yellow

# Commande 2: Modification
$modifyCommand = @"
cd /home/bitnami/hopms5_backend/Api/Api
sed -i 's/\"welcome_sign\": \"Bienvenue sur Bentiga Admin\"/\"welcome_sign\": \"Bienvenue sur la page d'\''administration de HOPMS5\"/g' settings.py
echo 'Texte modifie avec succes'
echo ''
echo 'Verification:'
grep 'welcome_sign' settings.py
"@

ssh "${SERVER_USER}@${SERVER_HOST}" $modifyCommand

Write-Host ""
Write-Host "3. Redemarrage de l'application Django..." -ForegroundColor Yellow

# Commande 3: Redemarrage
$restartCommand = @"
sudo systemctl restart gunicorn 2>/dev/null || sudo systemctl restart hopms5_backend 2>/dev/null || echo 'Note: Redemarrage manuel peut etre necessaire'
echo 'Application redemarree'
"@

ssh "${SERVER_USER}@${SERVER_HOST}" $restartCommand

Write-Host ""
Write-Host "==========================================" -ForegroundColor Green
Write-Host "Deploiement termine avec succes !" -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Le nouveau texte devrait maintenant apparaitre sur:" -ForegroundColor Cyan
Write-Host "https://hopms5.online/admin/login/" -ForegroundColor White
Write-Host ""
Write-Host "Note: Si le changement ne s'affiche pas immediatement," -ForegroundColor Yellow
Write-Host "essayez de vider le cache du navigateur (Ctrl+F5)" -ForegroundColor Yellow
Write-Host ""
