# Instructions de Déploiement HOPMS5

## Informations Serveur
- **IP**: 72.62.17.83
- **User**: root
- **Password**: Lhosto@2025#
- **Domaine**: hopms5.online

## Étape 1: Transférer les fichiers vers le serveur

Ouvrez PowerShell et exécutez:

```powershell
# Transférer les fichiers ZIP
pscp -pw "Lhosto@2025#" "F:\projet\hops5\zip-hopms5\hopms5_backend.zip" root@72.62.17.83:/tmp/
pscp -pw "Lhosto@2025#" "F:\projet\hops5\zip-hopms5\hopms5_frontend.zip" root@72.62.17.83:/tmp/
pscp -pw "Lhosto@2025#" "C:\Users\Emson\deploy_hopms5.sh" root@72.62.17.83:/tmp/
```

## Étape 2: Se connecter au serveur

```powershell
# Connexion SSH
ssh root@72.62.17.83
# Mot de passe: Lhosto@2025#
```

Ou avec PuTTY:
```
Host: 72.62.17.83
Port: 22
Username: root
Password: Lhosto@2025#
```

## Étape 3: Exécuter le script de déploiement

Une fois connecté au serveur:

```bash
# Rendre le script exécutable
chmod +x /tmp/deploy_hopms5.sh

# Exécuter le script
bash /tmp/deploy_hopms5.sh
```

## Étape 4: Configurer SSL (HTTPS)

Après le déploiement initial:

```bash
# Installer le certificat SSL
certbot --nginx -d hopms5.online -d www.hopms5.online

# Suivre les instructions à l'écran
# Choisir de rediriger HTTP vers HTTPS
```

## Étape 5: Vérification

Tester les URLs:
- Frontend: https://hopms5.online
- API: https://hopms5.online/api/
- Admin Django: https://hopms5.online/admin/
- Documentation API: https://hopms5.online/swagger/

## Commandes utiles

```bash
# Voir les logs Daphne
journalctl -u hopms5-daphne -f

# Redémarrer les services
systemctl restart hopms5-daphne

# Voir le status
systemctl status hopms5-daphne

# Tester Nginx
nginx -t

# Recharger Nginx
systemctl reload nginx
```

## Configuration DNS

Assurez-vous que votre domaine hopms5.online pointe vers l'IP du serveur:

| Type | Nom | Valeur |
|------|-----|--------|
| A | @ | 72.62.17.83 |
| A | www | 72.62.17.83 |
