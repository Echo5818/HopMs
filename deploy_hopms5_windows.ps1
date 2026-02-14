# =============================================================================
# SCRIPT DE DÉPLOIEMENT HOPMS5 - Windows PowerShell
# =============================================================================
# Ce script transfère les fichiers et exécute le déploiement sur le serveur
# 
# UTILISATION:
# 1. Ouvrez PowerShell en tant qu'Administrateur
# 2. Exécutez: Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process
# 3. Exécutez: .\deploy_hopms5_windows.ps1
# =============================================================================

$ErrorActionPreference = "Continue"

# Configuration
$SERVER_IP = "72.62.17.83"
$SERVER_USER = "root"
$SERVER_PASSWORD = "Lhosto@2025#"
$PROJECT_PATH = "F:\projet\hops5\zip-hopms5"
$WORKSPACE_PATH = $PSScriptRoot

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "  DÉPLOIEMENT HOPMS5 - hopms5.online" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

# =============================================================================
# ÉTAPE 1: Vérification des fichiers
# =============================================================================
Write-Host "[1/4] Vérification des fichiers..." -ForegroundColor Yellow

$backendZip = "$PROJECT_PATH\hopms5_backend.zip"
$frontendZip = "$PROJECT_PATH\hopms5_frontend.zip"
$deployScript = "$WORKSPACE_PATH\deploy_hopms5.sh"

if (-not (Test-Path $backendZip)) {
    Write-Host "ERREUR: $backendZip introuvable!" -ForegroundColor Red
    exit 1
}
if (-not (Test-Path $frontendZip)) {
    Write-Host "ERREUR: $frontendZip introuvable!" -ForegroundColor Red
    exit 1
}
if (-not (Test-Path $deployScript)) {
    Write-Host "ERREUR: $deployScript introuvable!" -ForegroundColor Red
    exit 1
}

Write-Host "  ✓ Tous les fichiers trouvés" -ForegroundColor Green

# =============================================================================
# ÉTAPE 2: Instructions pour le transfert manuel
# =============================================================================
Write-Host ""
Write-Host "[2/4] Transfert des fichiers vers le serveur..." -ForegroundColor Yellow
Write-Host ""
Write-Host "Veuillez exécuter ces commandes dans un NOUVEAU terminal PowerShell:" -ForegroundColor Magenta
Write-Host ""
Write-Host '# Transférer le backend (~100 MB)' -ForegroundColor White
Write-Host "scp `"$backendZip`" ${SERVER_USER}@${SERVER_IP}:/tmp/" -ForegroundColor Cyan
Write-Host ""
Write-Host '# Transférer le frontend (~80 MB)' -ForegroundColor White
Write-Host "scp `"$frontendZip`" ${SERVER_USER}@${SERVER_IP}:/tmp/" -ForegroundColor Cyan
Write-Host ""
Write-Host '# Transférer le script de déploiement' -ForegroundColor White
Write-Host "scp `"$deployScript`" ${SERVER_USER}@${SERVER_IP}:/tmp/" -ForegroundColor Cyan
Write-Host ""
Write-Host "Mot de passe: $SERVER_PASSWORD" -ForegroundColor Yellow
Write-Host ""

Read-Host "Appuyez sur Entrée une fois les transferts terminés..."

# =============================================================================
# ÉTAPE 3: Instructions pour l'exécution du script
# =============================================================================
Write-Host ""
Write-Host "[3/4] Exécution du script de déploiement..." -ForegroundColor Yellow
Write-Host ""
Write-Host "Connectez-vous au serveur et exécutez:" -ForegroundColor Magenta
Write-Host ""
Write-Host "ssh ${SERVER_USER}@${SERVER_IP}" -ForegroundColor Cyan
Write-Host ""
Write-Host "# Une fois connecté, exécutez:" -ForegroundColor White
Write-Host "chmod +x /tmp/deploy_hopms5.sh && bash /tmp/deploy_hopms5.sh" -ForegroundColor Cyan
Write-Host ""

Read-Host "Appuyez sur Entrée une fois le déploiement terminé..."

# =============================================================================
# ÉTAPE 4: Configuration SSL
# =============================================================================
Write-Host ""
Write-Host "[4/4] Configuration SSL..." -ForegroundColor Yellow
Write-Host ""
Write-Host "Sur le serveur, exécutez:" -ForegroundColor Magenta
Write-Host ""
Write-Host "certbot --nginx -d hopms5.online -d www.hopms5.online" -ForegroundColor Cyan
Write-Host ""

Write-Host "==========================================" -ForegroundColor Green
Write-Host "  DÉPLOIEMENT TERMINÉ!" -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Green
Write-Host ""
Write-Host "URLs disponibles:" -ForegroundColor White
Write-Host "  - Frontend: https://hopms5.online" -ForegroundColor Cyan
Write-Host "  - API: https://hopms5.online/api/" -ForegroundColor Cyan
Write-Host "  - Admin: https://hopms5.online/admin/" -ForegroundColor Cyan
Write-Host "  - Swagger: https://hopms5.online/swagger/" -ForegroundColor Cyan
Write-Host ""
