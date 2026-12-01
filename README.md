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
| `manifestes/ui-deployment-service.yaml` | <span class="tp3-travail tp3-travail-modifier">**À modifier** — Configurer les ressources CPU selon les pourcentages demandés.</span> |
| `manifestes/checkout-deployment-service.yaml` | <span class="tp3-travail tp3-travail-fourni">**Fourni** — Lire le fichier et vérifier le lien avec son ConfigMap.</span> |
| `manifestes/ui-ingress.yaml` | <span class="tp3-travail tp3-travail-ecrire">**À écrire** — Rédiger l’Ingress selon les exigences de l’étape 2.</span> |
| `configuration-replicas.sh` | <span class="tp3-travail tp3-travail-modifier">**À modifier** — Compléter les commandes du point 4.</span> |
| `manifestes/ui-hpa.yaml` | <span class="tp3-travail tp3-travail-ecrire">**À écrire** — Rédiger le HPA selon les exigences de l’étape 5.</span> |
| `charge/test.js`, `charge/charge-ui-job.yaml` | <span class="tp3-travail tp3-travail-fourni">**Fourni** — Utiliser la même charge dans les deux essais.</span> |

<!-- Fichier de l’étape 6 suspendue, non exigé pour la remise actuelle.
| `manifestes/incident-corrige-service.yaml` | <span class="tp3-travail tp3-travail-modifier">**À modifier à l’étape 6** — Reprendre le manifeste d’incident fourni et enregistrer sa correction.</span> |
-->

### Méthode à suivre

Suivez les cinq étapes dans l’ordre :

1. **Déployer** la base de données, le backend et l’interface.
2. **Publier** la boutique avec un Ingress et vérifier les accès réseau.
3. **Modifier** la configuration et observer le remplacement des Pods.
4. **Vérifier** qu’une commande reste enregistrée après le remplacement de PostgreSQL.
5. **Comparer** le comportement de l’interface sous charge, sans puis avec un **HPA (Horizontal Pod Autoscaler)**, qui ajuste automatiquement le nombre de Pods.
<!-- Étapes suspendues.
6. **Diagnostiquer et corriger** un incident fourni par l’enseignant.
7. **Rejouer** votre script de déploiement et confirmer que les données sont conservées.
-->

## Travail à réaliser

**Pour les points 1 à 3, inscrivez les commandes dans `deployer.sh`, aux emplacements commentés portant les mêmes numéros que le TP.**

Chaque commentaire indique l’action à réaliser. Remplacez chaque repère `#kubectl ...` par la commande demandée, sans le `#` initial. Lorsqu’un emplacement est vide, écrivez votre commande sous la consigne. Conservez les commandes déjà fournies.

### 1. Déployer les composants et le stockage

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

Gardez ce Secret pendant les essais. Sa création se fait manuellement, en dehors de `deployer.sh`. La commande fournie dans ce script vérifie seulement que le Secret est présent.

#### 1.3. Compléter et déployer PostgreSQL

Ouvrez `manifestes/postgresql-pvc-service-statefulset.yaml`. Lisez les commentaires et remplacez les cinq `A_COMPLETER` :

- `storageClassName` : classe **`local-path`**;
- `accessModes` : mode adapté au volume local;
- `requests.storage` : capacité de stockage de **2 gibioctets**;
- `mountPath` : montage cohérent avec `PGDATA`;
- `claimName` : nom du PVC défini dans ce fichier.

Enregistrez le fichier. Dans le bloc 1.3 de `deployer.sh`, les commandes de **dry-run**, d’**apply** et de **vérification du PVC** sont à compléter; la commande pour attendre que PostgreSQL soit prêt est fournie.

Procédez dans cet ordre :

1. Validez le manifeste avec un **dry-run serveur** pour repérer les erreurs sans modifier le cluster.
2. Si la validation réussit, appliquez le manifeste.
3. Attendez que le Pod PostgreSQL soit prêt.
4. Vérifiez que le PVC affiche **`Bound`** avant de poursuivre.

#### 1.4. Compléter et déployer le backend

**Cinq champs `A_COMPLETER` sont à remplir dans deux fichiers :**

- `manifestes/orders-deployment-service.yaml` : quatre champs pour les références au Secret (noms et clés).
- `configuration/checkout-configmap.yaml` : un champ pour l’adresse du Service des commandes (`orders`).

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
2. Testez puis appliquez son ConfigMap.
3. Testez puis appliquez son fichier Deployment/Service.
4. Vérifiez que les Pods du Deployment du composant sont prêts avant de passer au suivant.

Dans `orders`, complétez les références au Secret créé en 1.2. Dans le ConfigMap `checkout`, complétez l’adresse du Service qui enregistre les commandes.

#### 1.5. Compléter et déployer l’interface

**Deux champs `A_COMPLETER` sont à remplir dans `manifestes/ui-deployment-service.yaml` : la demande CPU (`requests.cpu`) et la limite CPU (`limits.cpu`).**

Ouvrez `manifestes/ui-deployment-service.yaml`. Remplacez les deux `A_COMPLETER` CPU :

- demande de **15 % d’un cœur CPU**;
- limite de **40 % d’un cœur CPU**.

Traduisez ces pourcentages en valeurs CPU valides pour Kubernetes.

Dans le bloc 1.5 de `deployer.sh`, complétez les cinq emplacements :

1. Testez `configuration/ui-configmap.yaml` avec un **dry-run serveur**.
2. Appliquez ce ConfigMap.
3. Testez `manifestes/ui-deployment-service.yaml` avec un **dry-run serveur**.
4. Appliquez ce manifeste.
5. Vérifiez que les Pods du Deployment `ui` sont prêts.

#### 1.6. Vérifier l’ensemble et compléter le script

Les six composants doivent être prêts sur les workers.

```bash
# Afficher les composants et le stockage du TP.
kubectl get deployments,statefulsets,pods,pvc -n tp3-boutique -o wide
```

Ajoutez vos commandes de déploiement validées aux emplacements `TODO` de `deployer.sh` portant les mêmes numéros que les sous-étapes du TP. Ajoutez les vérifications demandées dans les emplacements du script, notamment l’état du PVC en 1.3. Ne recopiez pas la création du Secret ni les autres commandes de diagnostic.

**Ne lancez pas encore le script complet** : les blocs des points 2 et 3 restent à compléter.

### 2. Écrire l’Ingress et vérifier le réseau

#### 2.1. Rédiger le manifeste Ingress

Ouvrez `manifestes/ui-ingress.yaml` et écrivez le manifeste selon les exigences suivantes :

- nom de l’objet : **`boutique`**;
- classe Ingress : **`traefik`**;
- nom du site : **`boutique.blackfriday.test`**;
- chemin : **`/` et ses sous-chemins**;
- destination : Service **`ui`**, port **`8081`**.

#### 2.2. Valider et appliquer l’Ingress

1. Testez le manifeste avec un **dry-run serveur** pour repérer les erreurs.
2. Si la validation réussit, appliquez-le dans **`tp3-boutique`**.
3. Vérifiez que l’Ingress créé indique le nom du site et le Service attendus.

#### 2.3. Accéder à la boutique

1. Dans le fichier `hosts` du poste où vous utilisez le navigateur, associez **`boutique.blackfriday.test`** à une IP de nœud permettant de joindre Traefik.
2. Ouvrez **`http://boutique.blackfriday.test`** et vérifiez que le catalogue s’affiche.
3. Passez une commande et **conservez son Order ID pour l’étape 4**.

#### 2.4. Compléter le script

1. Complétez les blocs **2.2** (test, application et vérification de l’Ingress) et **2.4** (bilan des ressources) dans `deployer.sh`.
2. Poursuivez au point 3 avant de lancer le script complet.

### 3. Modifier la configuration et les réplicas

Les Pods de l’interface portent le label `app: ui`.

Complétez les emplacements des blocs **3.1 à 3.5** de `deployer.sh`. Les `rollout status` du point 3 et les pauses sont fournis : conservez-les. Ajoutez les commandes demandées sous chaque commentaire.

#### 3.1. Modifier le thème dans le ConfigMap

1. Ouvrez `configuration/ui-configmap.yaml` et repérez le paramètre du thème.
2. Choisissez un thème différent parmi `green` et `orange`.
3. Validez le fichier avec un **dry-run serveur**, puis appliquez-le.

#### 3.2. Vérifier la prise en compte du thème

1. Actualisez la boutique et observez si le thème a changé.
2. Demandez au Deployment `ui` de remplacer ses Pods, sans modifier l’image.
3. Attendez la fin du `rollout status`, puis actualisez la boutique.
4. Vérifiez que le nouveau thème s’affiche. Gardez cette valeur dans le ConfigMap final.

#### 3.3. Passer à deux réplicas

1. Avec une commande impérative, demandez **deux réplicas** pour le Deployment `ui`.
2. Vérifiez que les deux Pods sont prêts et repérez leurs adresses IP.
3. Comparez ces adresses aux destinations du Service `ui` dans ses EndpointSlices.

#### 3.4. Vérifier le remplacement d’un Pod

1. Affichez les Pods `ui` du namespace `tp3-boutique`.
2. Supprimez un seul des Pods `ui`, en utilisant directement son nom et le namespace, sans variable.
3. Attendez que le Pod de remplacement soit prêt avec le `rollout status` fourni.
4. Vérifiez qu’il y a de nouveau deux Pods prêts et que les EndpointSlices reflètent leurs adresses IP, sans modifier le Service.

Inscrivez ces commandes dans le bloc 3.4 de `deployer.sh`. **Avant de réexécuter ce bloc, actualisez le nom dans la commande de suppression** : le Pod remplacé porte un nouveau nom.

#### 3.5. Revenir à un réplica

Ramenez le Deployment `ui` à **un seul réplica prêt** avant de passer aux essais suivants.

Une fois les points 1 à 3 terminés et tous les `TODO` complétés, supprimez les lignes `echo "Squelette à compléter avant utilisation."` et `exit 1` de `deployer.sh`, puis exécutez-le pour vérifier l’enchaînement de vos commandes.

### 4. Vérifier la persistance

Réalisez les étapes ci-dessous **manuellement dans le terminal**. Ajoutez dans `configuration-replicas.sh` **uniquement les commandes demandées aux repères `#kubectl ...`**. Les lectures `curl` sont déjà fournies : ne les recopiez pas.

1. Dans un autre terminal sur la même machine, lancez la commande suivante :

   ```bash
   # Ouvrir l’accès au Service orders pendant le test.
   kubectl port-forward -n tp3-boutique service/orders 18081:80
   ```

2. Gardez ce terminal ouvert. Réalisez la suite dans le terminal du projet, **sans lancer le script pour le moment**.
3. Consultez les commandes enregistrées :

   ```bash
   # Consulter les commandes enregistrées avant le remplacement du Pod.
   curl -fsS http://127.0.0.1:18081/orders
   ```

   Retrouvez l’**Order ID** conservé à l’étape 2. Vous pouvez aussi consulter `http://127.0.0.1:18081/orders` dans un navigateur Web ouvert sur la même machine que le port-forward.

4. Supprimez **uniquement le Pod PostgreSQL nommé `orders-postgresql-0`**, sans toucher au PVC. Inscrivez votre commande dans le bloc **4.4** du script.
5. Attendez que le Pod `orders-postgresql-0` soit recréé, puis vérifiez qu’il est prêt. Inscrivez ces **deux commandes** dans le bloc **4.5**. Relancez ensuite la requête ci-dessous et vérifiez que le **même Order ID** est toujours présent :

   ```bash
   # Vérifier que la commande a été conservée après le remplacement du Pod.
   curl -fsS http://127.0.0.1:18081/orders
   ```

Conservez vos commandes validées dans le script. Vous le lancerez après avoir terminé les points 4 et 5 pour vérifier leur enchaînement avant la remise.

À la fin, retournez au terminal du port-forward et arrêtez-le avec **Ctrl+C**.

### 5. Configurer et tester la mise à l’échelle horizontale

Configurez un **HPA (Horizontal Pod Autoscaler)** pour adapter le nombre de Pods du Deployment `ui` à la charge. Vous utiliserez le script fourni `charge/test.js`, exécuté avec **k6**, pour envoyer de nombreuses requêtes à l’application. Cette charge vise à augmenter l’utilisation du CPU et à déclencher la mise à l'échelle qui ajoutera des Pods lorsque la cible configurée est dépassée.

Faites les manipulations **manuellement** et ajoutez seulement les commandes demandées dans les blocs **5.2 à 5.4** de `configuration-replicas.sh`.

#### 5.1. Repérer les fichiers de charge

- `charge/test.js` : script **k6** qui envoie les requêtes.
- `charge/charge-ui-job.yaml` : Job **`charge-ui`** qui exécute la charge pendant environ **trois minutes**.

Le bloc 5.1 du script est fourni. Utilisez un terminal pour les commandes et un autre pour observer les ressources.

#### 5.2. Tester sans HPA

Créez le ConfigMap qui transmet le script k6 au Job :

```bash
# Créer le ConfigMap contenant le fichier test.js.
kubectl create configmap charge-ui-script -n tp3-boutique --from-file=test.js=charge/test.js
```

Cette création reste manuelle : ne la recopiez pas dans le script.

1. Vérifiez que le ConfigMap contient la clé `test.js`.
2. Préparez **un seul Pod `ui` prêt, sans HPA**. La commande de suppression du HPA est fournie dans le script si vous devez refaire l’essai.
3. Relevez le CPU au repos. Dans l’autre terminal, observez le CPU et le nombre de Pods pendant la charge.
4. Testez `charge/charge-ui-job.yaml` avec un **dry-run serveur**, puis appliquez-le.
5. Attendez que le Job se termine avec succès :

   ```bash
   # Attendre que le Job se termine avec succès.
   kubectl wait --for=condition=complete job/charge-ui -n tp3-boutique --timeout=300s
   ```

6. Sauvegardez ses journaux dans **`resultats/sans-hpa.txt`**.
7. Supprimez le Job terminé.

Sans HPA, le Deployment reste à un réplica pendant la charge.

#### 5.3. Écrire et déployer le HPA

**Rédigez `manifestes/ui-hpa.yaml` en vous inspirant du manifeste HPA de la théorie**, au point 3 de la page [Mise à l’échelle manuelle et HorizontalPodAutoscaler](https://420-5v6.org/02-kubernetes/theorie/13_mise_echelle_hpa/). Le point 5 explique le bloc `behavior.scaleDown`. Les Labs 6.2, 6.3 et 7.2 vous ont permis de lire ces paramètres et d’observer leur effet.

Conservez la structure de l’exemple, mais adaptez les valeurs aux exigences suivantes :

- nom : **`ui`**;
- cible : Deployment **`ui`**, namespace **`tp3-boutique`**;
- minimum **1**, maximum **4** réplicas;
- cible CPU : **60 % de la request**;
- fenêtre de stabilisation de la diminution : **90 secondes**;
- limite de diminution : **au plus un réplica par période de 45 secondes**.

Le HPA doit être créé dans le **même namespace que le Deployment ciblé**. Les valeurs de l’exemple des labs ne correspondent pas toutes à celles du TP : vérifiez chaque exigence avant d’appliquer votre fichier.

**La stabilisation et la limite de diminution sont deux réglages distincts.** La règle ne demande pas de retirer automatiquement un Pod toutes les 45 secondes : les mesures et la stabilisation doivent aussi permettre la diminution.

Testez le manifeste avec un **dry-run serveur pour repérer les erreurs**, appliquez-le, puis vérifiez que les paramètres du HPA créé correspondent aux exigences. Inscrivez ces trois commandes dans le bloc **5.3** de `configuration-replicas.sh`.

#### 5.4. Tester avec HPA

1. Vérifiez qu’un seul Pod `ui` est prêt, que le CPU est revenu au repos et que le HPA affiche une mesure dans **`TARGETS`**, avec la cible de **60 % de la request CPU**.
2. Dans l’autre terminal, lancez le suivi du HPA **avant de démarrer la charge**.
3. Recréez le Job avec le même manifeste. Observez le CPU et le nombre de Pods pendant l’essai.
4. Attendez que le Job se termine avec succès :

   ```bash
   # Attendre que le Job se termine avec succès.
   kubectl wait --for=condition=complete job/charge-ui -n tp3-boutique --timeout=300s
   ```

5. Sauvegardez ses journaux dans **`resultats/avec-hpa.txt`**, puis supprimez le Job terminé.
6. Comparez les deux essais et gardez le suivi du HPA ouvert pour observer le retour vers le minimum après la charge. Reliez le délai et les diminutions observés aux règles de votre manifeste. Atteindre quatre Pods n’est pas obligatoire; si le nombre est resté à un réplica, aucune diminution n’est nécessaire.

Si le Job échoue, consultez ses journaux. Ne modifiez pas manuellement les réplicas pendant cet essai.

**À la fin des points 4 et 5**, retirez les lignes de protection `echo "Squelette à compléter avant utilisation."` et `exit 1`, puis lancez `bash configuration-replicas.sh` pour vérifier le script remis. Ouvrez d’abord le port-forward du point 4 et préparez le terminal de suivi aux pauses prévues. Le script répète les essais, en retirant le HPA avant le premier et en le réappliquant pour le second.

<!-- Points 6 et 7 temporairement désactivés.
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
-->

## Remise

**14 décembre 2026 à 23 h 59 (heure de Montréal).**

**Retard : 10 % de pénalité par jour. Après cinq jours de retard, la note est de 0.**

Chaque étudiant remet **`MATRICULE.zip`**, par exemple `1234567.zip`, en conservant les zéros initiaux. Placez les fichiers suivants directement à la racine du ZIP :

```text
1234567.zip
├── deployer.sh
├── configuration-replicas.sh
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
│   └── ui-hpa.yaml
├── charge/
│   ├── charge-ui-job.yaml
│   └── test.js
└── resultats/
    ├── sans-hpa.txt
    └── avec-hpa.txt
```

- **`deployer.sh`** : les commandes des points 1 à 3, aux emplacements commentés.
- **`configuration-replicas.sh`** : les commandes des points 4 et 5, aux emplacements commentés.
- **`reproduction.md`** : prérequis, lancement du script et instructions pour recréer le Secret, dans le fichier déjà fourni dans le dépôt. Indiquez son nom et ses clés, sans leurs valeurs.
- **`resultats/`** : les deux journaux complets de k6 en texte.

Avant le dépôt, ouvrez le ZIP et vérifiez son arborescence et les deux journaux k6. Excluez `.git`, sauvegardes, fichiers temporaires, autres ZIP, mots de passe, exports de Secret et kubeconfig. Les manifestes doivent rester propres, sans `status`, `uid` ou `resourceVersion`.

Indiquez les éléments incomplets dans `reproduction.md`. Conservez votre déploiement et ses données jusqu’à la correction.

## Évaluation

| Élément évalué | Points sur 100 |
|---|---:|
| 12 champs A_COMPLETER | 12 |
| Thème | 1 |
| Manifeste Ingress | 10 |
| Manifeste HPA | 15 |
| deployer.sh | 43 |
| configuration-replicas.sh et qualité des journaux | 17 |
| Présence des deux journaux | 2 |
| **Total** | **100** |

Les critères sont évalués séparément : remettez votre projet même si une partie est incomplète.
