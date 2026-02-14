# Script de déploiement de la correction du formulaire médecin
# Exécuter ce script pour déployer la correction

Write-Host "🚀 Déploiement de la correction du formulaire médecin..." -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Cyan

# Variables - MODIFIEZ L'ADRESSE SI NÉCESSAIRE
$REMOTE_USER = "root"
$REMOTE_HOST = "hopms5.com"  # Ou utilisez l'adresse IP si le DNS ne fonctionne pas
$REMOTE_FRONTEND_PATH = "/var/www/hopms5_frontend"

Write-Host "`n📤 Étape 1/2 : Copie du fichier corrigé vers le serveur..." -ForegroundColor Blue
$sourceFile = "hopms5_frontend/src/app/pages/register-professionnel/register-professionnel.ts"
$destination = "${REMOTE_USER}@${REMOTE_HOST}:${REMOTE_FRONTEND_PATH}/src/app/pages/register-professionnel/"

scp $sourceFile $destination

if ($LASTEXITCODE -ne 0) {
    Write-Host "`n❌ Erreur lors de la copie du fichier" -ForegroundColor Red
    Write-Host "Vérifiez que :" -ForegroundColor Yellow
    Write-Host "  - Le serveur $REMOTE_HOST est accessible" -ForegroundColor Yellow
    Write-Host "  - Vous avez les droits SSH" -ForegroundColor Yellow
    Write-Host "  - Le chemin distant existe" -ForegroundColor Yellow
    exit 1
}

Write-Host "✅ Fichier copié avec succès" -ForegroundColor Green

Write-Host "`n🔨 Étape 2/2 : Rebuild du frontend sur le serveur..." -ForegroundColor Blue
$buildCommand = @"
cd $REMOTE_FRONTEND_PATH && 
echo '🔨 Build du frontend en mode production...' && 
npm run build -- --configuration production && 
echo '♻️ Rechargement de Nginx...' && 
systemctl reload nginx && 
echo '✅ Déploiement terminé avec succès !'
"@

ssh "${REMOTE_USER}@${REMOTE_HOST}" $buildCommand

if ($LASTEXITCODE -eq 0) {
    Write-Host "`n==========================================" -ForegroundColor Green
    Write-Host "✅ DÉPLOIEMENT RÉUSSI !" -ForegroundColor Green
    Write-Host "==========================================" -ForegroundColor Green
    Write-Host "`n📋 Résumé des corrections :" -ForegroundColor Cyan
    Write-Host "  ✓ Suppression de la validation des tarifs (non utilisés par le backend)" -ForegroundColor White
    Write-Host "  ✓ Le formulaire médecin ne bloque plus sur les champs tarifs" -ForegroundColor White
    Write-Host "  ✓ Alignement frontend/backend pour l'enregistrement médecin" -ForegroundColor White
    Write-Host "`n🔗 Testez maintenant : https://$REMOTE_HOST" -ForegroundColor Yellow
    Write-Host "`n💡 Conseil : Videz le cache du navigateur (Ctrl+Shift+R)" -ForegroundColor Yellow
} else {
    Write-Host "`n❌ Erreur lors du build sur le serveur" -ForegroundColor Red
    Write-Host "Connectez-vous au serveur pour voir les logs détaillés" -ForegroundColor Yellow
    exit 1
}
