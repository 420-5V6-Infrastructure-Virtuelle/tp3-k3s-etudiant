# TP3 - Mettre en service la boutique du cégep

## Votre mandat

**La boutique du cégep prépare le Black Friday.** Elle attend beaucoup plus de visiteurs que d’habitude. Votre mandat est de déployer l’application sur K3s, de conserver ses commandes et de vérifier que l’interface peut ajouter des Pods lorsque la charge augmente.

**Valeur : 20 % de la note finale.** Vous disposez de deux séances de trois heures et pouvez travailler à l’extérieur.

Utilisez votre cluster existant et les images fournies. Aucun développement de l’application ni construction d’image n’est demandé.

## Travail personnel et utilisation de l’IA

**L’utilisation d’une intelligence artificielle est interdite pour ce TP**, y compris pour générer, compléter, corriger ou expliquer les manifestes, le script et les autres fichiers du projet. Désactivez les assistants IA dans votre éditeur, comme Copilot. Le site du cours, les labs, la documentation et les fonctions classiques de VS Code restent permis.

## Préparation

Clonez le projet sur votre VM de travail.

```bash
git clone https://github.com/420-5V6-Infrastructure-Virtuelle/tp3-k3s-etudiant.git
```

Ouvrez son dossier.

```bash
cd tp3-k3s-etudiant
```

**VS Code est fortement recommandé**, avec les extensions **YAML** (validation et autocomplétion), **Kubernetes** (ressources du cluster) et **Remote – SSH** (accès à la VM).

```bash
code .
```

[Revoir l’installation et les extensions au Lab1](https://420-5v6.org/02-kubernetes/exercices/lab01_installation_k3s/).

### Vérifier l’environnement

Vérifiez que le contexte correspond à votre cluster K3s.

```bash
# Afficher le contexte Kubernetes utilisé par les prochaines commandes.
kubectl config current-context
```

Vérifiez que le control plane et les deux workers affichent `Ready`.

```bash
# Afficher les nœuds et leurs adresses IP.
kubectl get nodes -o wide
```

Vérifiez que la StorageClass `local-path` est présente.

```bash
# Vérifier la classe de stockage utilisée dans le TP.
kubectl get storageclass local-path
```

Vérifiez que la classe Ingress `traefik` est présente.

```bash
# Vérifier la classe utilisée pour publier la boutique.
kubectl get ingressclass traefik
```

Vérifiez que le Deployment Traefik affiche `1/1` dans la colonne `READY`.

```bash
# Vérifier que le contrôleur Ingress est prêt.
kubectl get deployment traefik -n kube-system
```

Vérifiez que les valeurs CPU et mémoire s’affichent pour les trois nœuds. Ces métriques seront nécessaires pour les essais de charge et le HPA.

```bash
# Vérifier que le cluster fournit des mesures CPU et mémoire.
kubectl top nodes
```

Si une commande affiche une erreur ou si un composant n’est pas prêt, réglez le problème avant de déployer la boutique. Les Pods applicatifs doivent s’exécuter sur les **workers**.

Travaillez dans **`tp3-boutique`**, sans modifier les ressources des labs précédents.

## Architecture de la boutique

Trois tiers : **présentation**, **traitement** et **données**. Le backend regroupe plusieurs services.

```mermaid
flowchart TD
    N["Navigateur"] --> T["Traefik"]
    T -->|"Règle Ingress"| U["Frontend : interface Web"]
    U --> B["Backend : catalogue, panier, caisse et commandes"]
    B --> D["Données : PostgreSQL"]

```

Ce schéma donne une vue générale des composants de la boutique.

| Tiers | Composant | Service Kubernetes | Port du Service | Port du conteneur | Rôle |
|---|---|---|---:|---:|---|
| Présentation (Frontend) | Interface Web | `ui` | 8081 | 8080 | Sert les pages et appelle le backend. |
| Traitement (Backend) | Catalogue | `catalog` | 80 | 8080 | Fournit les articles. |
| Traitement (Backend) | Panier | `carts` | 80 | 8080 | Conserve le contenu des paniers en mémoire. |
| Traitement (Backend) | Caisse | `checkout` | 80 | 8080 | Prépare l’achat et demande son enregistrement à `orders`. |
| Traitement (Backend) | Commandes | `orders` | 80 | 8080 | Enregistre et relit les commandes dans PostgreSQL. |
| Données (Database) | PostgreSQL | `orders-postgresql` | 5432 | 5432 | Conserve les commandes sur le volume associé au PVC `orders-data`. |

**Seules les commandes enregistrées dans PostgreSQL sont persistantes.** Les tests d’autoscaling portent uniquement sur **`ui`**.

## Fichiers à utiliser

**Vert : fourni. Jaune : à modifier. Rouge : à écrire.** Modifiez seulement les éléments demandés.

| Fichiers | Travail attendu |
|---|---|
| `namespace.yaml`, ConfigMaps `catalog`, `carts` et `orders`, Deployments et Services `catalog` et `carts` | <span class="tp3-travail tp3-travail-fourni">**Fourni** — Lire et appliquer ces fichiers.</span> |
| `configuration/checkout-configmap.yaml` | <span class="tp3-travail tp3-travail-modifier">**À modifier** — Compléter l’adresse du Service des commandes.</span> |
| `configuration/ui-configmap.yaml` | <span class="tp3-travail tp3-travail-modifier">**À modifier** — Changer le thème à l’étape 3.</span> |
| `manifestes/postgresql-pvc-service-statefulset.yaml` | <span class="tp3-travail tp3-travail-modifier">**À modifier** — Compléter la demande de stockage et son montage.</span> |
| `manifestes/orders-deployment-service.yaml` | <span class="tp3-travail tp3-travail-modifier">**À modifier** — Compléter les références au Secret.</span> |
| `manifestes/ui-deployment-service.yaml` | <span class="tp3-travail tp3-travail-modifier">**À modifier** — Choisir les ressources CPU dans les bornes demandées.</span> |
| `manifestes/checkout-deployment-service.yaml` | <span class="tp3-travail tp3-travail-fourni">**Fourni** — Lire le fichier et vérifier le lien avec son ConfigMap.</span> |
| `manifestes/ui-ingress.yaml` | <span class="tp3-travail tp3-travail-ecrire">**À écrire** — Rédiger l’Ingress selon les exigences de l’étape 2.</span> |
| `manifestes/ui-hpa.yaml` | <span class="tp3-travail tp3-travail-ecrire">**À écrire** — Rédiger le HPA selon les exigences de l’étape 5.</span> |
| `charge/test.js`, `charge/charge-ui-job.yaml` | <span class="tp3-travail tp3-travail-fourni">**Fourni** — Utiliser la même charge dans les deux essais.</span> |
| `manifestes/incident-corrige-service.yaml` | <span class="tp3-travail tp3-travail-modifier">**À modifier à l’étape 6** — Reprendre le manifeste d’incident fourni et enregistrer sa correction.</span> |

### Méthode à suivre

Suivez les sept étapes dans l’ordre :

1. **Déployer** la base de données, le backend et l’interface.
2. **Publier** la boutique avec un Ingress et vérifier les accès réseau.
3. **Modifier** la configuration et observer le remplacement des Pods.
4. **Vérifier** qu’une commande reste enregistrée après le remplacement de PostgreSQL.
5. **Comparer** le comportement de l’interface sous charge, sans puis avec HPA.
6. **Diagnostiquer et corriger** un incident fourni par l’enseignant.
7. **Rejouer** votre script de déploiement et confirmer que les données sont conservées.

## Travail à réaliser

### 1. Déployer les composants et le stockage

Lisez les commentaires et remplacez les `A_COMPLETER` par les valeurs demandées. Pour chaque fichier, faites un dry-run serveur, appliquez-le et vérifiez le résultat. Attendez le `rollout status` des Deployments et du StatefulSet avant de poursuivre.

**Namespace et identifiants**

Créez le namespace avec `namespace.yaml`, puis le Secret attendu par PostgreSQL et `orders`. Gardez ce Secret et ses valeurs pendant tous les essais; ne les mettez pas dans les fichiers à remettre.

**Stockage PostgreSQL**

Complétez `manifestes/postgresql-pvc-service-statefulset.yaml` : **1 Gi**, classe **`local-path`**, mode d’accès adapté au volume local et montage cohérent avec `PGDATA`. Le PVC doit être `Bound` et le Pod prêt avant de déployer le backend.

**Backend**

Déployez dans cet ordre : **`catalog`, `carts`, `orders`, `checkout`**. Pour chaque composant, appliquez d’abord son ConfigMap, puis son fichier Deployment/Service. Les ConfigMaps indiquent leur namespace; appliquez les autres fichiers avec **`-n tp3-boutique`**.

Complétez les références au Secret dans `orders` et l’adresse du Service des commandes dans le ConfigMap `checkout`.

**Interface**

Pour chaque Pod `ui`, choisissez une **demande CPU (`requests`) entre 10 et 25 % d’un cœur CPU**, avec une **limite (`limits`) entre 30 et 50 % d’un cœur CPU**. Traduisez ces pourcentages en valeurs CPU valides pour Kubernetes.

**Résultat attendu :** les six composants sont prêts et PostgreSQL utilise le volume persistant.

Complétez progressivement **uniquement les tâches commentées dans [deployer.sh](deployer.sh)** avec vos commandes de déploiement validées. La création du Secret, les tests fonctionnels, la charge et le HPA restent hors du script. Ne lancez le script complet qu’à la fin de l’étape 2.

### 1. Déployer les composants et le stockage — variante pas à pas

*Version à comparer au point 1 ci-dessus : il s’agit de la même étape.*

#### 1.1. Créer le namespace

Créez le namespace à partir du fichier `namespace.yaml`.

#### 1.2. Créer le Secret

PostgreSQL et le service `orders` utiliseront le même Secret, nommé `orders-db`, avec les clés `username` et `password`.

```bash
# Créer les identifiants; le mot de passe est généré aléatoirement.
kubectl create secret generic orders-db -n tp3-boutique \
  --from-literal=username=orders \
  --from-literal=password="$(openssl rand -hex 24)"
```

Gardez ce Secret pendant les essais. Sa création ne va pas dans `deployer.sh`.

#### 1.3. Compléter et déployer PostgreSQL

Ouvrez `manifestes/postgresql-pvc-service-statefulset.yaml`. Lisez les commentaires et remplacez les cinq `A_COMPLETER` :

- `storageClassName` : classe **`local-path`**;
- `accessModes` : mode adapté au volume local;
- `requests.storage` : capacité de **1 Gi**;
- `mountPath` : montage cohérent avec `PGDATA`;
- `claimName` : nom du PVC défini dans ce fichier.

Enregistrez le fichier, puis :

1. Validez le manifeste avec un **dry-run serveur** pour repérer les erreurs sans modifier le cluster.
2. Si la validation réussit, appliquez le manifeste.
3. Vérifiez que PostgreSQL est prêt.
4. Vérifiez que le PVC affiche **`Bound`** avant de poursuivre.

#### 1.4. Compléter et déployer le backend

**Cinq champs `A_COMPLETER` sont à remplir dans deux fichiers :**

- `manifestes/orders-deployment-service.yaml` : quatre champs pour les références au Secret (noms et clés).
- `configuration/checkout-configmap.yaml` : un champ pour l’adresse du Service des commandes.

Les fichiers de `catalog` et `carts` sont déjà complets.

Travaillez dans cet ordre : **`catalog`, `carts`, `orders`, `checkout`**.

| Composant | ConfigMap | Deployment et Service |
|---|---|---|
| `catalog` | `configuration/catalog-configmap.yaml` | `manifestes/catalog-deployment-service.yaml` |
| `carts` | `configuration/carts-configmap.yaml` | `manifestes/carts-deployment-service.yaml` |
| `orders` | `configuration/orders-configmap.yaml` | `manifestes/orders-deployment-service.yaml` |
| `checkout` | `configuration/checkout-configmap.yaml` | `manifestes/checkout-deployment-service.yaml` |

Pour chacun :

1. Ouvrez les deux fichiers. Complétez les `A_COMPLETER` lorsqu’il y en a.
2. Testez puis appliquez son ConfigMap **sans `-n`** : le namespace est dans le fichier.
3. Testez puis appliquez son fichier Deployment/Service avec **`-n tp3-boutique`**.
4. Attendez le `rollout status` du Deployment avant de passer au suivant.

Dans `orders`, complétez les références au Secret créé en 1.2. Dans le ConfigMap `checkout`, complétez l’adresse du Service qui enregistre les commandes.

#### 1.5. Compléter et déployer l’interface

**Deux champs `A_COMPLETER` sont à remplir dans `manifestes/ui-deployment-service.yaml` : la demande CPU (`requests.cpu`) et la limite CPU (`limits.cpu`).**

Ouvrez `manifestes/ui-deployment-service.yaml`. Remplacez les deux `A_COMPLETER` CPU :

- demande entre **10 et 25 % d’un cœur CPU**;
- limite entre **30 et 50 % d’un cœur CPU**.

Traduisez ces pourcentages en valeurs CPU valides pour Kubernetes.

Testez puis appliquez `configuration/ui-configmap.yaml`, sans `-n`. Faites ensuite de même avec `manifestes/ui-deployment-service.yaml`, avec `-n tp3-boutique`. Attendez le `rollout status` du Deployment `ui`.

#### 1.6. Vérifier l’ensemble et compléter le script

Les six composants doivent être prêts sur les workers.

```bash
# Afficher les composants et le stockage du TP.
kubectl get deployments,statefulsets,pods,pvc -n tp3-boutique -o wide
```

Ajoutez vos commandes de déploiement validées aux emplacements `TODO` correspondants dans `deployer.sh`, en suivant uniquement ses commentaires. Ne recopiez pas les commandes de diagnostic ni la création du Secret.

**Ne lancez pas encore le script complet** : sa partie Ingress sera complétée à l’étape 2.

### 2. Écrire l’Ingress et vérifier le réseau

Rédigez `manifestes/ui-ingress.yaml` :

- Nom de l’objet (`metadata.name`) : **`boutique`**.
- Classe **`traefik`**, nom du site (`spec.rules.host`) : **`boutique.blackfriday.test`**.
- Chemin **`/`** et ses sous-chemins.
- Destination : Service **`ui`**, port **`8081`**.

Associez le nom du site à l’IP d’entrée de Traefik. Ouvrez la boutique, affichez le catalogue et passez une commande. **Conservez son Order ID pour l’étape 4.**

Depuis un Pod temporaire `nicolaka/netshoot`, vérifiez la résolution DNS de `catalog` et une réponse **HTTP 200** à **`http://catalog:80/health`**. Supprimez ensuite le Pod de diagnostic.

Ajoutez la validation et l’application de l’Ingress dans `deployer.sh`. Après avoir confirmé l’accès à la boutique, retirez le bloc de protection du squelette et lancez le script complété pour la première fois.

```bash
# Vérifier le déploiement regroupé dans le script.
bash deployer.sh
```

Vérifiez que la boutique reste accessible après l’exécution du script.

### 3. Modifier la configuration et les réplicas

**Thème de la boutique**

Dans `configuration/ui-configmap.yaml`, choisissez un autre thème parmi `default`, `green`, `orange` et `teal`.

1. Appliquez le ConfigMap seul et observez la page.
2. Demandez au Deployment de remplacer ses Pods, attendez qu’ils soient prêts et vérifiez le nouveau thème.
3. Vérifiez que le nouveau thème s’affiche avec la même référence d’image. Conservez le thème choisi dans le ConfigMap final.

**Réplicas de `ui`, avant le HPA**

1. Avec une commande impérative, passez à **deux Pods prêts**.
2. Comparez leurs IP aux destinations du Service dans ses EndpointSlices.
3. Supprimez un Pod et vérifiez son remplacement : deux Pods doivent redevenir prêts, sans modifier le Service.
4. Revenez à **un seul réplica prêt** avant les essais de charge.

### 4. Vérifier la persistance

1. Retrouvez l’Order ID de l’étape 2 par **`GET /orders`**. Un port-forward vers le Service `orders` est possible.
2. Relevez le nom et l’UID du Pod PostgreSQL, ainsi que les noms du PVC et du PV.
3. Supprimez **seulement le Pod PostgreSQL**, puis attendez son remplaçant prêt.
4. Retrouvez la même commande par l’API : l’UID du Pod doit changer, mais le PVC et le PV doivent rester identiques.

### 5. Comparer sans et avec autoscaling

Pour préparer le Black Friday, comparez **un Pod fixe**, puis **le HPA**. Le script fourni sollicite le CPU de `ui` via **`ui:8081/utility/stress/{iterations}`**. Il ne teste pas toute la chaîne d’achat.

Utilisez `charge/charge-ui-job.yaml` et `charge/test.js`.

Créez le ConfigMap **`charge-ui-script`** dans `tp3-boutique`, à partir de `charge/test.js`. La clé du fichier doit être **`test.js`**. **Gardez les mêmes images, ressources par Pod, script, durée et paramètres du Job pour les deux essais.** Si vous changez un réglage, recommencez les deux essais.

**Essai 1 — Sans HPA**

Avec un seul Pod `ui` prêt et aucun HPA, relevez le CPU au repos. Lancez le Job et observez le CPU et les Pods prêts. Sauvegardez les journaux dans **`resultats/sans-hpa.txt`**, puis supprimez le Job terminé.

**HPA à écrire dans `manifestes/ui-hpa.yaml`**

- Nom du HPA (`metadata.name`) : **`ui`**.
- Deployment ciblé : **`ui`**, dans le namespace du TP.
- Minimum **1**, maximum **4** réplicas.
- Cible CPU : **60 % de la request**.
- Diminution : stabilisation de **90 secondes**, puis au plus **un Pod par période de 45 secondes**.

**Essai 2 — Avec HPA**

Appliquez le HPA. Attendez un réplica prêt, le CPU au repos et une mesure connue dans `TARGETS`. **Lancez le suivi du HPA avant le Job**, puis reprenez le même scénario. Sauvegardez les journaux dans **`resultats/avec-hpa.txt`** et supprimez le Job terminé.

Observez le nombre de Pods pendant et après la charge. **Ne forcez pas les réplicas pendant que le HPA pilote `ui`.**

Atteindre quatre Pods n’est pas une obligation. Si le Job affiche `Failed`, consultez ses journaux pour identifier la cause.

### 6. Corriger un incident

L’enseignant vous fournira un symptôme et un manifeste, accessibles aussi hors classe. Appliquez l’incident **après les essais de charge**, sur une boutique fonctionnelle.

Identifiez la cause et enregistrez la correction dans **`manifestes/incident-corrige-service.yaml`**. Reportez-la aussi dans le manifeste de référence, puis refaites le test qui échouait. Conservez le PVC, le Secret et les données.

### 7. Rejouer le déploiement

Après correction de l’incident, arrêtez la charge et attendez le retour à un Pod `ui` prêt.

Retirez temporairement le HPA avant de réappliquer le Deployment par le script.

```bash
kubectl delete hpa ui -n tp3-boutique
```

Relancez votre script sur le déploiement existant, sans supprimer le namespace, le Secret ou le PVC.

```bash
bash deployer.sh
```

Vérifiez les composants prêts, l’accès à la boutique et la présence de la commande de l’étape 4. Le PVC et le PV doivent rester identiques.

Testez le manifeste HPA pour repérer les erreurs.

```bash
kubectl apply --dry-run=server -n tp3-boutique -f manifestes/ui-hpa.yaml
```

Rétablissez ensuite le HPA.

```bash
kubectl apply -n tp3-boutique -f manifestes/ui-hpa.yaml
```

Vérifiez que sa mesure CPU réapparaît dans `TARGETS`.

```bash
kubectl get hpa ui -n tp3-boutique
```

## Remise

**14 décembre 2026 à 23 h 59 (heure de Montréal).**

**Retard : 10 % de pénalité par jour. Après cinq jours de retard, la note est de 0.**

Chaque étudiant remet **`MATRICULE.zip`**, par exemple `1234567.zip`, en conservant les zéros initiaux. Placez les fichiers suivants directement à la racine du ZIP :

```text
1234567.zip
├── deployer.sh
├── namespace.yaml
├── reproduction.md
├── configuration/
│   ├── catalog-configmap.yaml
│   ├── carts-configmap.yaml
│   ├── checkout-configmap.yaml
│   ├── orders-configmap.yaml
│   └── ui-configmap.yaml
├── manifestes/
│   ├── catalog-deployment-service.yaml
│   ├── carts-deployment-service.yaml
│   ├── checkout-deployment-service.yaml
│   ├── orders-deployment-service.yaml
│   ├── postgresql-pvc-service-statefulset.yaml
│   ├── ui-deployment-service.yaml
│   ├── ui-ingress.yaml
│   ├── ui-hpa.yaml
│   └── incident-corrige-service.yaml
├── charge/
│   ├── charge-ui-job.yaml
│   └── test.js
└── resultats/
    ├── sans-hpa.txt
    └── avec-hpa.txt
```

- **`deployer.sh`** : votre script de déploiement complété.
- **`reproduction.md`** : prérequis, lancement du script et instructions pour recréer le Secret, dans le fichier déjà fourni dans le dépôt. Indiquez son nom et ses clés, sans leurs valeurs.
- **`resultats/`** : les deux journaux complets de k6 en texte.

Avant le dépôt, ouvrez le ZIP et vérifiez son arborescence et les deux journaux k6. Excluez `.git`, sauvegardes, fichiers temporaires, autres ZIP, mots de passe, exports de Secret et kubeconfig. Les manifestes doivent rester propres, sans `status`, `uid` ou `resourceVersion`.

Indiquez les éléments incomplets dans `reproduction.md`. Conservez votre déploiement et ses données jusqu’à la correction.

## Évaluation

| Critère | Points sur 100 |
|---|---:|
| Déploiement et vérifications | 15 |
| Réseau, DNS et accès par Ingress | 15 |
| Modification de configuration et gestion des réplicas | 15 |
| Stockage et persistance | 20 |
| Ressources, HPA et charge | 20 |
| Diagnostic et correction durable | 10 |
| Organisation du projet et reproductibilité | 5 |
| **Total** | **100** |

Les critères sont évalués séparément : remettez votre projet même si une partie est incomplète.

## Provenance

Les images proviennent de [Retail Store Sample v1.6.3](https://github.com/aws-containers/retail-store-sample-app/releases/tag/v1.6.3). Elles sont déjà publiées; aucun service AWS n’est nécessaire. [Licence du projet d’origine](LICENSE-retail-store-sample).
