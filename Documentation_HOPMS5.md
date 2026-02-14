# 📚 DOCUMENTATION COMPLÈTE - HOPMS5 (Hospital Management System)

## 📋 Table des Matières

1. [Présentation du Projet](#présentation-du-projet)
2. [Architecture Technique](#architecture-technique)
3. [Accès et Authentification](#accès-et-authentification)
4. [Base de Données](#base-de-données)
5. [Rôles et Permissions](#rôles-et-permissions)
6. [Fonctionnalités par Module](#fonctionnalités-par-module)
7. [API Documentation](#api-documentation)
8. [Déploiement](#déploiement)
9. [Maintenance](#maintenance)

---

## 🏥 Présentation du Projet

**HOPMS5** est un système de gestion hospitalière moderne permettant la gestion complète des consultations médicales, téléconsultations, rendez-vous, prescriptions et paiements.

### Informations Générales

- **Nom du Projet**: HOPMS5 (Hospital Management System 5)
- **Organisation**: Bentiga Healthcare
- **URL Production**: https://hopms5.online
- **URL Admin**: https://hopms5.online/admin/
- **Documentation API**: https://hopms5.online/swagger/

### Technologies Utilisées

#### Backend
- **Framework**: Django 5.1.4
- **API**: Django REST Framework 3.16.1
- **Base de données**: SQLite (développement) / PostgreSQL (production recommandé)
- **Serveur ASGI**: Daphne 4.1.2 (pour WebSocket)
- **Authentification**: JWT (djangorestframework_simplejwt 5.5.1)
- **Documentation API**: drf-yasg (Swagger/OpenAPI)
- **Tâches asynchrones**: Celery 5.4.0 + Redis
- **Websockets**: Channels 4.2.0
- **Paiements**: Freemopay (Mobile Money Cameroun)

#### Frontend
- **Framework**: Angular (dernière version)
- **UI**: Tailwind CSS + SCSS
- **État**: Services Angular

#### Infrastructure
- **Serveur**: srv1173329 (Linux)
- **Chemin Application**: `/var/www/hopms5/`
- **Service**: hopms5-daphne.service
- **Reverse Proxy**: Nginx
- **Environnement virtuel**: `/var/www/hopms5/venv/`

---

## 🏗️ Architecture Technique

### Structure du Projet

```
hopms5_backend/
├── Api/
│   ├── Api/                    # Configuration principale Django
│   │   ├── settings.py         # Configuration globale
│   │   ├── urls.py             # Routage principal
│   │   ├── celery.py           # Configuration Celery
│   │   ├── routing.py          # Routing WebSocket
│   │   └── middleware.py       # Middlewares personnalisés
│   │
│   ├── users/                  # Gestion des utilisateurs
│   ├── patients/               # Gestion des patients
│   ├── medecins/               # Gestion des médecins
│   ├── consultations/          # Consultations médicales
│   ├── rendez_vous/            # Système de rendez-vous
│   ├── prescriptions/          # Ordonnances médicales
│   ├── videoconferences/       # Téléconsultations
│   ├── file_attente/           # File d'attente présentiel
│   ├── file_attente_teleconsultation/  # File d'attente téléconsultation
│   ├── wallets/                # Portefeuilles électroniques
│   ├── transactions/           # Transactions financières
│   ├── notifications/          # Système de notifications
│   ├── parametres_vitaux/      # Paramètres vitaux
│   ├── examens_preconsultation/  # Examens pré-consultation
│   ├── crenaux_consultation/   # Créneaux de consultation
│   ├── disponibilites/         # Disponibilités médecins
│   ├── types_consultation/     # Types de consultations
│   ├── recommendations_medecins/  # Recommandations
│   └── historique_actions/     # Historique des actions
│
├── db.sqlite3                  # Base de données SQLite
├── manage.py                   # Utilitaire Django
└── requirements.txt            # Dépendances Python

hopms5_frontend/
├── src/
│   ├── app/
│   │   ├── pages/              # Pages de l'application
│   │   ├── services/           # Services Angular
│   │   ├── guards/             # Guards de routage
│   │   ├── interceptors/       # Intercepteurs HTTP
│   │   └── models/             # Modèles TypeScript
│   └── assets/                 # Ressources statiques
└── package.json                # Dépendances Node.js
```

### Serveur de Production

- **Chemin**: `/var/www/hopms5/`
- **Backend**: `/var/www/hopms5/backend/`
- **Settings**: `/var/www/hopms5/backend/Api/settings.py`
- **Service systemd**: `hopms5-daphne.service`

---

## 🔐 Accès et Authentification

### 1. Administration Django

**URL**: https://hopms5.online/admin/login/

**Message d'accueil**: "Bienvenue sur la page d'administration de HOPMS5"

#### Superadministrateur
- **Rôle**: Accès complet au système
- **Permissions**: 
  - Créer/Modifier/Supprimer tous les utilisateurs
  - Gérer tous les modèles de données
  - Accès aux statistiques globales
  - Configuration système

#### Comment créer un superutilisateur

```bash
# Se connecter au serveur
ssh root@hopms5.online

# Aller dans le répertoire du projet
cd /var/www/hopms5/backend

# Activer l'environnement virtuel
source /var/www/hopms5/venv/bin/activate

# Créer le superutilisateur
python manage.py createsuperuser

# Suivre les instructions (username, email, password)
```

### 2. API REST

**URL de base**: https://hopms5.online/api/

#### Authentification JWT

**Endpoint de connexion**: `POST /api/login/`

**Corps de la requête**:
```json
{
  "username": "votre_username",
  "password": "votre_mot_de_passe"
}
```

**Réponse**:
```json
{
  "refresh": "eyJ0eXAiOiJKV1QiLCJhbGc...",
  "access": "eyJ0eXAiOiJKV1QiLCJhbGc...",
  "user": {
    "id": 1,
    "username": "john_doe",
    "email": "john@example.com",
    "first_name": "John",
    "last_name": "Doe",
    "role": "PATIENT"
  }
}
```

**Utilisation du token**:
```
Authorization: Bearer <access_token>
```

### 3. Documentation Swagger

**URL**: https://hopms5.online/swagger/
**URL ReDoc**: https://hopms5.online/redoc/

Documentation interactive complète de l'API avec possibilité de tester les endpoints directement.

---

## 🗄️ Base de Données

### Configuration Actuelle

**Type**: SQLite (développement)
**Fichier**: `/var/www/hopms5/backend/db.sqlite3`

### Configuration PostgreSQL (Production recommandée)

Pour migrer vers PostgreSQL, modifier dans `settings.py`:

```python
DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.postgresql',
        'NAME': 'hopms5_db',
        'USER': 'hopms5_user',
        'PASSWORD': 'votre_mot_de_passe_securise',
        'HOST': 'localhost',
        'PORT': '5432',
    }
}
```

### Accès à la Base de Données

#### Via Django Admin
- URL: https://hopms5.online/admin/
- Accès complet à tous les modèles

#### Via Django Shell

```bash
cd /var/www/hopms5/backend
source /var/www/hopms5/venv/bin/activate
python manage.py shell
```

```python
# Exemples de requêtes
from patients.models import Patient
from medecins.models import Medecin
from consultations.models import Consultation

# Lister tous les patients
patients = Patient.objects.all()

# Rechercher un patient par code
patient = Patient.objects.get(code_unique='PAT001')

# Compter les consultations
total_consultations = Consultation.objects.count()
```

#### Via SQLite (développement)

```bash
cd /var/www/hopms5/backend
sqlite3 db.sqlite3

# Commandes SQLite
.tables                    # Lister les tables
.schema patients           # Voir la structure d'une table
SELECT * FROM patients;    # Requête SQL
.quit                      # Quitter
```

### Migrations

```bash
# Créer des migrations après modification des modèles
python manage.py makemigrations

# Appliquer les migrations
python manage.py migrate

# Voir l'état des migrations
python manage.py showmigrations

# Revenir à une migration spécifique
python manage.py migrate app_name migration_name
```

---

## 👥 Rôles et Permissions

### Types d'Utilisateurs

#### 1. PATIENT
**Modèle**: `patients.Patient`
**Profil lié**: `users.UserProfile` (role='PATIENT')

**Accès**:
- ✅ Prise de rendez-vous
- ✅ Consultation de son dossier médical
- ✅ Téléconsultations (si patient stable)
- ✅ Visualisation des prescriptions
- ✅ Gestion du portefeuille
- ✅ Historique des consultations
- ❌ Accès à l'administration Django

**Activation de compte**:
- Paiement initial de 1000 FCFA requis
- Champ `compte_active` doit être True

**Mot de passe par défaut**:
Format: `{2 premières lettres prénom}{2 premières lettres nom}{4 derniers chiffres téléphone}{2 caractères spéciaux}`
Exemple: `JoDu6789#@`

#### 2. MEDECIN
**Modèle**: `medecins.Medecin`
**Profil lié**: `users.UserProfile` (role='MEDECIN')

**Spécialités disponibles**:
- Médecin Généraliste
- Cardiologue
- Dermatologue
- Pédiatre
- Gynécologue
- Neurologue
- Ophtalmologue
- ORL
- Psychiatre
- Autre

**Accès**:
- ✅ Gestion des consultations
- ✅ File d'attente patients
- ✅ Création de prescriptions
- ✅ Téléconsultations
- ✅ Planning et disponibilités
- ✅ Visualisation des patients
- ✅ Statistiques personnelles
- ❌ Création de patients
- ❌ Gestion des transactions (sauf visualisation)

**Champs obligatoires**:
- `numero_ordre`: Numéro d'ordre professionnel (unique)
- `specialite`: Spécialité médicale
- `telephone`: Numéro de contact

#### 3. PERSONNEL_ACCUEIL
**Modèle**: `users.UserProfile`
**Role**: 'PERSONNEL_ACCUEIL'

**Accès**:
- ✅ Création de patients
- ✅ Enregistrement à l'arrivée
- ✅ Saisie des paramètres vitaux
- ✅ Gestion de la file d'attente
- ✅ Attribution des consultations
- ✅ Visualisation des rendez-vous
- ❌ Accès aux dossiers médicaux complets
- ❌ Création de prescriptions

**Fonctionnalités spécifiques**:
- Génération automatique de mots de passe pour les patients
- Récupération du mot de passe temporaire
- Activation des comptes patients

#### 4. SUPERADMIN (Django Admin)
**Type**: Django Superuser
**Accès**: Complet sur tout le système

**Permissions**:
- ✅ Accès total à l'administration Django
- ✅ Gestion de tous les utilisateurs
- ✅ Configuration système
- ✅ Gestion des permissions
- ✅ Accès à tous les modules
- ✅ Consultation des logs

---

## 🧩 Fonctionnalités par Module

### Module Patients

**Application**: `patients/`
**Modèle principal**: `Patient`

#### Fonctionnalités

1. **Création de patient** (par Personnel d'accueil)
   - Endpoint: `POST /api/patients/create/`
   - Génération automatique d'un code unique
   - Génération d'un mot de passe temporaire
   - Création automatique d'un wallet

2. **Activation de compte**
   - Paiement de 1000 FCFA requis
   - Endpoint: `POST /api/patients/{id}/activate/`
   - Active le champ `compte_active`

3. **Gestion du profil**
   - Modification des informations personnelles
   - Changement de mot de passe
   - Upload de photo de profil

4. **Niveaux d'urgence**
   - ROUTINE: Consultation de routine
   - NORMAL: Consultation normale
   - URGENT: Cas urgent
   - TRES_URGENT: Très urgent
   - CRITIQUE: Cas critique

#### Champs du modèle Patient

```python
- user (OneToOne avec User Django)
- code_unique (CharField, unique)
- telephone (CharField)
- adresse (TextField, optionnel)
- ville (CharField, optionnel)
- date_naissance (DateField, optionnel)
- groupe_sanguin (CharField, optionnel)
- allergies (TextField, optionnel)
- antecedents_medicaux (TextField, optionnel)
- est_stable (Boolean) - éligibilité téléconsultation
- niveau_urgence (CharField avec choices)
- photo (ImageField, optionnel)
- mot_de_passe_defaut (CharField, temporaire)
- cree_par (ForeignKey User - personnel accueil)
- mot_de_passe_modifie (Boolean)
- compte_active (Boolean)
- date_activation (DateTime, optionnel)
```

### Module Médecins

**Application**: `medecins/`
**Modèle principal**: `Medecin`

#### Fonctionnalités

1. **Inscription médecin**
   - Endpoint: `POST /api/users/medecin-register/`
   - Validation du numéro d'ordre professionnel
   - Création automatique du profil

2. **Gestion des disponibilités**
   - Définition des créneaux de consultation
   - Activation/Désactivation de la disponibilité
   - Acceptation des téléconsultations

3. **Gestion des consultations**
   - Vue de la file d'attente
   - Appel du prochain patient
   - Saisie du diagnostic et notes
   - Création de prescriptions

#### Champs du modèle Medecin

```python
- user (OneToOne avec User Django)
- specialite (CharField avec choices)
- numero_ordre (CharField, unique)
- telephone (CharField)
- adresse_cabinet (TextField, optionnel)
- accepte_teleconsultation (Boolean)
- est_disponible (Boolean)
- photo (ImageField, optionnel)
- biographie (TextField, optionnel)
```

### Module Consultations

**Application**: `consultations/`
**Modèle principal**: `Consultation`

#### Statuts possibles
- PROGRAMMEE: Consultation programmée
- EN_ATTENTE: Patient en attente
- EN_COURS: Consultation en cours
- TERMINEE: Consultation terminée
- ANNULEE: Consultation annulée
- NON_PRESENTEE: Patient non présenté

#### Workflow

1. **Création**
   - Par rendez-vous confirmé
   - Par enregistrement direct (walk-in)

2. **Déroulement**
   ```
   PROGRAMMEE → EN_ATTENTE → EN_COURS → TERMINEE
   ```

3. **Actions possibles**
   - Saisie des paramètres vitaux (personnel accueil)
   - Saisie du diagnostic (médecin)
   - Création de prescription (médecin)
   - Enregistrement de la durée réelle

#### Champs du modèle Consultation

```python
- patient (ForeignKey Patient)
- medecin (ForeignKey Medecin)
- type_consultation (ForeignKey TypeConsultation)
- personnel_accueil (ForeignKey UserProfile)
- date_consultation (DateTime)
- statut (CharField avec choices)
- motif (TextField)
- diagnostic (TextField, optionnel)
- notes_medecin (TextField, optionnel)
- duree_reelle (Integer, optionnel)
- est_suivi_patient_stable (Boolean)
```

### Module Rendez-vous

**Application**: `rendez_vous/`
**Modèle principal**: `RendezVous`

#### Fonctionnalités

1. **Prise de rendez-vous**
   - Endpoint: `POST /api/rendez-vous/`
   - Vérification de la disponibilité du médecin
   - Vérification du créneau disponible
   - Envoi de notification de confirmation

2. **Gestion des rendez-vous**
   - Confirmation
   - Annulation
   - Report
   - Rappels automatiques (24h avant)

#### Statuts
- CONFIRME: Rendez-vous confirmé
- EN_ATTENTE: En attente de confirmation
- ANNULE: Annulé
- REPORTE: Reporté
- TERMINE: Rendez-vous terminé

### Module Prescriptions

**Application**: `prescriptions/`
**Modèle principal**: `Prescription`

#### Fonctionnalités

1. **Création de prescription**
   - Uniquement par le médecin
   - Liée à une consultation
   - Génération optionnelle de PDF

2. **Contenu**
   - Liste des médicaments
   - Posologie détaillée
   - Durée du traitement
   - Examens complémentaires
   - Recommandations

#### Champs du modèle Prescription

```python
- consultation (ForeignKey Consultation)
- patient (ForeignKey Patient)
- medecin (ForeignKey Medecin)
- date_prescription (DateField)
- date_fin (DateField, optionnel)
- medicaments (TextField)
- posologie (TextField)
- duree_traitement (CharField, optionnel)
- examens_complementaires (TextField, optionnel)
- recommandations (TextField, optionnel)
- statut (ACTIVE, TERMINEE, ANNULEE)
- document_pdf (FileField, optionnel)
```

### Module Vidéoconférences

**Application**: `videoconferences/`
**Modèle principal**: `Videoconference`

#### Fonctionnalités

1. **Création de session**
   - Générée automatiquement pour les téléconsultations
   - Génération d'un room_id unique
   - Génération de tokens pour patient et médecin

2. **Gestion de la session**
   - WebRTC pour la communication vidéo
   - Channels/WebSocket pour la signalisation
   - Enregistrement de la qualité de connexion

3. **Workflow**
   ```
   PROGRAMMEE → EN_COURS → TERMINEE
                    ↓
              ECHEC_CONNEXION
   ```

#### Technologies utilisées
- **WebRTC**: Communication peer-to-peer
- **Django Channels**: WebSocket pour signalisation
- **Redis**: Message broker pour Channels

### Module File d'Attente

**Application**: `file_attente/`
**Modèle principal**: `FileAttente`

#### Fonctionnalités

1. **Enregistrement à l'arrivée**
   - Attribution automatique d'un numéro d'ordre
   - Saisie des paramètres vitaux
   - Ajout à la file d'attente du médecin

2. **Gestion par le médecin**
   - Vue de la file d'attente
   - Appel du prochain patient (notification)
   - Début de consultation

3. **Workflow**
   ```
   EN_ATTENTE → APPELE → EN_CONSULTATION → TERMINE
                  ↓
               ABSENT
   ```

#### Statistiques
- Temps d'attente moyen
- Nombre de patients en attente
- Taux de présence

### Module Portefeuilles (Wallets)

**Application**: `wallets/`
**Modèle principal**: `Wallet`

#### Fonctionnalités

1. **Création automatique**
   - Créé automatiquement à l'inscription
   - Solde initial: 0.00 FCFA
   - Devise: XAF (Franc CFA)

2. **Opérations**
   - Crédit: Recharge du portefeuille
   - Débit: Paiement de consultations
   - Vérification du solde avant débit

3. **Méthodes principales**
   ```python
   wallet.crediter(montant)  # Ajoute au solde
   wallet.debiter(montant)   # Retire du solde (si suffisant)
   ```

### Module Transactions

**Application**: `transactions/`
**Modèles**: `Transaction`, `FreemopayTransaction`

#### Types de transactions
- PAIEMENT_CONSULTATION: Paiement d'une consultation
- REMBOURSEMENT: Remboursement au patient
- RECHARGE: Recharge de portefeuille
- RETRAIT: Retrait de fonds

#### Moyens de paiement
- WALLET: Portefeuille interne
- MOBILE_MONEY: Mobile Money générique
- ORANGE_MONEY: Orange Money
- CARTE_BANCAIRE: Carte bancaire

#### Intégration Freemopay

**Freemopay** est le service de paiement Mobile Money utilisé pour le Cameroun.

**Workflow de paiement**:
1. Création d'une transaction Freemopay
2. Envoi de la demande à l'API Freemopay
3. Réception du webhook de confirmation
4. Mise à jour du statut
5. Crédit du wallet si succès

**Statuts Freemopay**:
- CREATED: Transaction créée
- PENDING: En attente de paiement
- SUCCESS: Paiement réussi
- FAILED: Paiement échoué
- EXPIRED: Transaction expirée

**Configuration** (dans `settings.py`):
```python
FREEMOPAY_API_KEY = "votre_api_key"
FREEMOPAY_API_URL = "https://api.freemopay.com/"
FREEMOPAY_WEBHOOK_URL = "https://hopms5.online/api/freemopay/webhook/"
```

### Module Notifications

**Application**: `notifications/`
**Modèle principal**: `Notification`

#### Types de notifications
- APPEL_MEDECIN: Appel du médecin (file d'attente)
- RAPPEL_RDV: Rappel de rendez-vous (24h avant)
- CONFIRMATION_RDV: Confirmation de rendez-vous
- ANNULATION_RDV: Annulation de rendez-vous
- PAIEMENT_VALIDE: Paiement validé
- PAIEMENT_ECHOUE: Paiement échoué
- RESULTAT_DISPONIBLE: Résultat d'examen disponible
- RECOMMANDATION_MEDECIN: Recommandation de médecin

#### Canaux de diffusion
- PUSH: Notification push (dans l'application)
- SMS: Envoi de SMS
- EMAIL: Envoi d'email
- TOUS: Tous les canaux

#### Tâches Celery
Les notifications sont envoyées de manière asynchrone via Celery:
```python
from notifications.tasks import envoyer_notification
envoyer_notification.delay(notification_id)
```

### Module Paramètres Vitaux

**Application**: `parametres_vitaux/`
**Modèle principal**: `ParametreVital`

#### Paramètres mesurés
- Température (°C)
- Tension artérielle (systolique/diastolique en mmHg)
- Fréquence cardiaque (bpm)
- Fréquence respiratoire (rpm)
- Saturation en oxygène (SpO2 en %)
- Poids (kg)
- Taille (cm)
- Glycémie (g/L)

#### Workflow
1. Saisie à l'arrivée du patient (personnel accueil)
2. Liaison avec la consultation
3. Consultation par le médecin
4. Historique disponible pour suivi

---

## 📡 API Documentation

### Endpoints Principaux

#### Authentification

```
POST /api/register/           # Inscription patient
POST /api/login/              # Connexion
POST /api/users/me/           # Profil utilisateur actuel
POST /api/set-password/       # Changer mot de passe
POST /api/medecin-register/   # Inscription médecin
POST /api/accueil-register/   # Inscription personnel accueil
```

#### Patients

```
GET    /api/patients/                    # Liste des patients
POST   /api/patients/create/             # Créer un patient
GET    /api/patients/{id}/               # Détails d'un patient
PUT    /api/patients/{id}/               # Modifier un patient
DELETE /api/patients/{id}/               # Supprimer un patient
POST   /api/patients/{id}/activate/      # Activer le compte
GET    /api/patients/mes-patients-crees/ # Patients créés (personnel accueil)
```

#### Médecins

```
GET    /api/medecins/                    # Liste des médecins
GET    /api/medecins/{id}/               # Détails d'un médecin
GET    /api/medecins/disponibles/        # Médecins disponibles
GET    /api/medecins/specialite/{spec}/  # Médecins par spécialité
```

#### Consultations

```
GET    /api/consultations/               # Liste des consultations
POST   /api/consultations/               # Créer une consultation
GET    /api/consultations/{id}/          # Détails d'une consultation
PUT    /api/consultations/{id}/          # Modifier une consultation
GET    /api/consultations/mes-consultations/  # Mes consultations
POST   /api/consultations/{id}/terminer/ # Terminer une consultation
```

#### Rendez-vous

```
GET    /api/rendez-vous/                 # Liste des rendez-vous
POST   /api/rendez-vous/                 # Créer un rendez-vous
GET    /api/rendez-vous/{id}/            # Détails d'un rendez-vous
PUT    /api/rendez-vous/{id}/            # Modifier un rendez-vous
DELETE /api/rendez-vous/{id}/            # Annuler un rendez-vous
GET    /api/rendez-vous/mes-rdv/         # Mes rendez-vous
```

#### Prescriptions

```
GET    /api/prescriptions/               # Liste des prescriptions
POST   /api/prescriptions/               # Créer une prescription
GET    /api/prescriptions/{id}/          # Détails d'une prescription
GET    /api/prescriptions/patient/{id}/  # Prescriptions d'un patient
GET    /api/prescriptions/mes-prescriptions/  # Mes prescriptions
```

#### Portefeuilles

```
GET    /api/wallets/mon-wallet/          # Mon portefeuille
POST   /api/wallets/recharger/           # Recharger le portefeuille
GET    /api/wallets/solde/               # Consulter le solde
```

#### Transactions

```
GET    /api/transactions/                # Liste des transactions
POST   /api/transactions/                # Créer une transaction
GET    /api/transactions/{id}/           # Détails d'une transaction
GET    /api/transactions/mes-transactions/  # Mes transactions
POST   /api/freemopay/initiate/          # Initier un paiement Freemopay
POST   /api/freemopay/webhook/           # Webhook Freemopay
```

#### File d'attente

```
GET    /api/file-attente/                # File d'attente
POST   /api/file-attente/ajouter/        # Ajouter à la file
POST   /api/file-attente/{id}/appeler/   # Appeler un patient
GET    /api/file-attente/medecin/{id}/   # File d'attente d'un médecin
```

#### Notifications

```
GET    /api/notifications/               # Mes notifications
POST   /api/notifications/{id}/marquer-lu/  # Marquer comme lu
GET    /api/notifications/non-lues/      # Notifications non lues
```

### Format des Réponses

#### Succès (200, 201)
```json
{
  "status": "success",
  "data": { ... },
  "message": "Opération réussie"
}
```

#### Erreur (400, 404, 500)
```json
{
  "status": "error",
  "message": "Description de l'erreur",
  "errors": {
    "field_name": ["Erreur de validation"]
  }
}
```

---

## 🚀 Déploiement

### Architecture de Production

```
Internet
    ↓
Nginx (Port 80/443)
    ↓
Daphne (Port 8001) - ASGI Server
    ↓
Django Application
    ↓
SQLite Database
```

### Serveur de Production

**Localisation**: `/var/www/hopms5/`

**Structure**:
```
/var/www/hopms5/
├── venv/                    # Environnement virtuel Python
├── backend/                 # Code backend Django
│   ├── Api/
│   ├── db.sqlite3
│   └── manage.py
└── frontend/                # Code frontend Angular (si déployé)
```

### Service systemd

**Nom**: `hopms5-daphne.service`

**Commandes de gestion**:
```bash
# Démarrer le service
sudo systemctl start hopms5-daphne

# Arrêter le service
sudo systemctl stop hopms5-daphne

# Redémarrer le service
sudo systemctl restart hopms5-daphne

# Voir le statut
sudo systemctl status hopms5-daphne

# Voir les logs
sudo journalctl -u hopms5-daphne -f
```

### Nginx Configuration

**Configuration**: `/etc/nginx/sites-available/hopms5`

**Commandes**:
```bash
# Tester la configuration
sudo nginx -t

# Recharger Nginx
sudo systemctl reload nginx

# Redémarrer Nginx
sudo systemctl restart nginx

# Voir les logs
sudo tail -f /var/log/nginx/error.log
sudo tail -f /var/log/nginx/access.log
```

### Déploiement d'une mise à jour

#### Méthode 1: Mise à jour de fichiers spécifiques

```bash
# 1. Se connecter au serveur
ssh root@hopms5.online

# 2. Aller dans le répertoire
cd /var/www/hopms5/backend

# 3. Faire un backup
cp -r Api Api.backup.$(date +%Y%m%d_%H%M%S)

# 4. Modifier les fichiers nécessaires (via scp, git, ou éditeur)

# 5. Redémarrer le service
sudo systemctl restart hopms5-daphne
```

#### Méthode 2: Déploiement complet

```bash
# 1. Sur votre machine locale, préparer les fichiers

# 2. Transférer via SCP
scp -r hopms5_backend/ root@hopms5.online:/tmp/

# 3. Sur le serveur
ssh root@hopms5.online
cd /var/www/hopms5/

# Backup
mv backend backend.backup.$(date +%Y%m%d_%H%M%S)

# Copier les nouveaux fichiers
cp -r /tmp/hopms5_backend backend

# Appliquer les migrations si nécessaire
cd backend
source ../venv/bin/activate
python manage.py migrate

# Collecter les fichiers statiques
python manage.py collectstatic --noinput

# Redémarrer
sudo systemctl restart hopms5-daphne
sudo systemctl reload nginx
```

### Variables d'Environnement

Pour la production, créer un fichier `.env`:

```bash
# /var/www/hopms5/backend/.env

DEBUG=False
SECRET_KEY=votre_secret_key_super_securise
ALLOWED_HOSTS=hopms5.online,www.hopms5.online

# Base de données
DB_ENGINE=django.db.backends.postgresql
DB_NAME=hopms5_db
DB_USER=hopms5_user
DB_PASSWORD=mot_de_passe_securise
DB_HOST=localhost
DB_PORT=5432

# Freemopay
FREEMOPAY_API_KEY=votre_api_key
FREEMOPAY_API_SECRET=votre_secret

# Celery/Redis
CELERY_BROKER_URL=redis://localhost:6379/0
CELERY_RESULT_BACKEND=redis://localhost:6379/0

# Email
EMAIL_HOST=smtp.gmail.com
EMAIL_PORT=587
EMAIL_HOST_USER=votre_email@gmail.com
EMAIL_HOST_PASSWORD=votre_mot_de_passe
```

---

## 🔧 Maintenance

### Sauvegardes

#### Base de données SQLite

```bash
# Backup manuel
cd /var/www/hopms5/backend
cp db.sqlite3 backups/db.sqlite3.$(date +%Y%m%d_%H%M%S)

# Script de backup automatique (cron)
# Ajouter dans crontab: crontab -e
0 2 * * * cd /var/www/hopms5/backend && cp db.sqlite3 backups/db.sqlite3.$(date +\%Y\%m\%d)
```

#### Base de données PostgreSQL

```bash
# Backup
pg_dump -U hopms5_user hopms5_db > backup_$(date +%Y%m%d).sql

# Restauration
psql -U hopms5_user hopms5_db < backup_20260214.sql
```

### Logs

#### Logs Django

```bash
# Si configuré dans settings.py
tail -f /var/www/hopms5/backend/logs/django.log
```

#### Logs Daphne

```bash
sudo journalctl -u hopms5-daphne -f
```

#### Logs Nginx

```bash
# Erreurs
sudo tail -f /var/log/nginx/error.log

# Accès
sudo tail -f /var/log/nginx/access.log
```

### Monitoring

#### Vérifier l'état des services

```bash
# Daphne
sudo systemctl status hopms5-daphne

# Nginx
sudo systemctl status nginx

# Redis (si utilisé)
sudo systemctl status redis

# Celery (si configuré)
sudo systemctl status celery
```

#### Vérifier les processus

```bash
# Processus Python/Daphne
ps aux | grep daphne

# Utilisation de la mémoire
free -h

# Utilisation du disque
df -h
```

### Tâches de maintenance courantes

#### Nettoyer les sessions expirées

```bash
cd /var/www/hopms5/backend
source ../venv/bin/activate
python manage.py clearsessions
```

#### Collecter les fichiers statiques

```bash
python manage.py collectstatic --noinput
```

#### Créer un superutilisateur

```bash
python manage.py createsuperuser
```

#### Exécuter les migrations

```bash
python manage.py migrate
```

---

## 📊 Statistiques et Rapports

### Requêtes utiles

#### Via Django Shell

```python
# Se connecter
cd /var/www/hopms5/backend
source ../venv/bin/activate
python manage.py shell

# Statistiques patients
from patients.models import Patient
total_patients = Patient.objects.count()
patients_actifs = Patient.objects.filter(compte_active=True).count()
patients_stables = Patient.objects.filter(est_stable=True).count()

# Statistiques consultations
from consultations.models import Consultation
from django.utils import timezone
from datetime import timedelta

today = timezone.now().date()
consultations_aujourd_hui = Consultation.objects.filter(
    date_consultation__date=today
).count()

# Consultations par statut
from django.db.models import Count
stats_statut = Consultation.objects.values('statut').annotate(
    count=Count('id')
)

# Médecins les plus consultés
top_medecins = Consultation.objects.values(
    'medecin__user__first_name',
    'medecin__user__last_name'
).annotate(
    total=Count('id')
).order_by('-total')[:10]

# Revenus par jour
from transactions.models import Transaction
from django.db.models import Sum
revenus_aujourd_hui = Transaction.objects.filter(
    date_transaction__date=today,
    statut='VALIDE'
).aggregate(total=Sum('montant'))
```

---

## 🔒 Sécurité

### Bonnes pratiques implémentées

1. **Authentification JWT**
   - Tokens avec expiration
   - Refresh tokens pour renouvellement

2. **CORS**
   - Origins autorisées définies
   - Credentials supportés

3. **Permissions**
   - Vérification des rôles
   - Accès restreint par endpoint

4. **Mots de passe**
   - Hash avec algorithme Django (PBKDF2)
   - Validation de complexité

### Points d'attention

1. **Secret Key**
   - ⚠️ À changer en production
   - Ne jamais commiter dans Git

2. **Debug Mode**
   - ⚠️ DEBUG=True actuellement
   - Doit être False en production

3. **HTTPS**
   - ✅ Activé via Nginx
   - Certificat SSL valide

4. **Base de données**
   - ⚠️ SQLite en production
   - Recommandation: Migrer vers PostgreSQL

---

## 📞 Support et Contact

### Informations de support

- **Organisation**: Bentiga Healthcare
- **URL**: https://hopms5.online
- **Email support**: contact@bentiga.com (à configurer)

### Ressources

- **Documentation API**: https://hopms5.online/swagger/
- **ReDoc**: https://hopms5.online/redoc/
- **Admin Django**: https://hopms5.online/admin/

---

## 📝 Notes Importantes

### Limitations actuelles

1. **Base de données**: SQLite (limité en concurrence)
2. **Stockage fichiers**: Local (recommandé: S3 ou similaire)
3. **Email**: Non configuré (à configurer pour prod)
4. **SMS**: Non implémenté (à intégrer)

### Améliorations recommandées

1. **Migration PostgreSQL**
   - Meilleure performance
   - Support de la concurrence
   - Fonctionnalités avancées

2. **Stockage distant**
   - Amazon S3 ou équivalent
   - Pour les photos, PDF, etc.

3. **Monitoring**
   - Sentry pour les erreurs
   - Prometheus + Grafana pour les métriques

4. **Cache**
   - Redis pour les sessions
   - Cache des requêtes fréquentes

5. **Tests**
   - Tests unitaires
   - Tests d'intégration
   - CI/CD

---

**Version de la documentation**: 1.0
**Date de création**: 14 février 2026
**Dernière mise à jour**: 14 février 2026

---

© 2026 Bentiga Healthcare - HOPMS5 - Tous droits réservés
