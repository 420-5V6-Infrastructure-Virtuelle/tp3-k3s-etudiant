# TP3 - Mettre en service la boutique du cégep

## Votre mandat

**La boutique du cégep prépare le Black Friday.** Elle attend beaucoup plus de visiteurs que d’habitude. Votre mandat est de déployer l’application sur K3s, de conserver ses commandes et de vérifier que l’interface peut ajouter des Pods lorsque la charge augmente.

**Valeur : 20 % de la note finale.** Vous avez deux séances de trois heures et pouvez travailler à l’extérieur. Les parties ne sont pas réparties par séance.

Utilisez votre cluster existant et les images fournies. Aucun développement de l’application ni construction d’image n’est demandé.

## Travail personnel et utilisation de l’IA

**L’utilisation d’une intelligence artificielle est interdite pour ce TP**, y compris pour générer, compléter, corriger ou expliquer les manifestes, le script et les autres fichiers du projet. Désactivez les assistants IA dans votre éditeur, comme Copilot. Le site du cours, les labs, la documentation et les fonctions classiques de VS Code restent permis.

Vous devez comprendre les fichiers et les commandes de votre projet.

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

Exécutez ces commandes avant de commencer le déploiement. Lisez le résultat de chacune avant de poursuivre.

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

Vérifiez que la StorageClass `local-path` est présente. Elle servira à créer le volume de PostgreSQL.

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

Travaillez dans **`tp3-boutique`**. Conservez son PVC et son Secret pendant les essais. Ne modifiez pas les ressources des labs précédents; en cas de manque de capacité, relevez les événements et consultez l’enseignant.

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

Le catalogue, le panier et l’état de la caisse fonctionnent en mémoire. **Le test de persistance porte sur une commande enregistrée par `orders` dans PostgreSQL.** Il y aura des tests de mise à l’échelle (autoscaling) seulement sur le composant **`ui`**.

## Fichiers à utiliser

**Vert : fourni. Jaune : à modifier. Rouge : à écrire.** Lisez les commentaires des YAML avant de travailler.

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

Les fichiers Ingress, HPA et de correction contiennent seulement des consignes : leur contenu reste à écrire.

### Méthode à suivre

Vous allez mettre la boutique en service, vérifier son fonctionnement, puis tester sa réaction à une hausse de fréquentation. Suivez les sept étapes dans l’ordre :

1. **Déployer** la base de données, le backend et l’interface.
2. **Publier** la boutique avec un Ingress et vérifier les accès réseau.
3. **Modifier** la configuration et observer le remplacement des Pods.
4. **Vérifier** qu’une commande reste enregistrée après le remplacement de PostgreSQL.
5. **Comparer** le comportement de l’interface sous charge, sans puis avec HPA.
6. **Diagnostiquer et corriger** un incident fourni par l’enseignant.
7. **Rejouer** votre script de déploiement et confirmer que les données sont conservées.

La remise porte sur **le projet complété** : manifestes, script de déploiement, journaux k6 et instructions de reproduction. Aucun rapport distinct ni réponse à des questions de théorie n’est demandé.

## Travail à réaliser

### 1. Déployer les composants et le stockage

Lisez les commentaires et remplacez les `A_COMPLETER` par les valeurs demandées. Pour chaque fichier, faites un dry-run serveur, appliquez-le et vérifiez le résultat. Attendez le `rollout status` des Deployments et du StatefulSet avant de poursuivre.

**Namespace et identifiants**

Créez le namespace avec `namespace.yaml`, puis le Secret attendu par PostgreSQL et `orders`. Gardez ce Secret et ses valeurs pendant tous les essais; ne les mettez pas dans les fichiers à remettre.

**Stockage PostgreSQL**

Complétez `manifestes/postgresql-pvc-service-statefulset.yaml` : **1 Gi**, classe **`local-path`**, mode d’accès adapté au volume local et montage cohérent avec `PGDATA`. Gardez un seul réplica de PostgreSQL. Le PVC doit être `Bound` et le Pod prêt avant de déployer le backend.

**Backend**

Déployez dans cet ordre : **`catalog`, `carts`, `orders`, `checkout`**. Pour chaque composant, appliquez d’abord son ConfigMap, puis son fichier Deployment/Service. Les ConfigMaps indiquent leur namespace; appliquez les autres fichiers avec **`-n tp3-boutique`**.

Complétez les références au Secret dans `orders` et l’adresse du Service des commandes dans le ConfigMap `checkout`.

**Interface**

Pour `ui`, choisissez une **request CPU de 100m à 250m** et une **limit de 300m à 500m**. Gardez la mémoire, le thème initial et les sondes fournis. Déployez son ConfigMap puis son Deployment/Service avec un seul réplica.

**Résultat attendu :** les six composants sont prêts sur les workers et PostgreSQL utilise le volume persistant.

Complétez progressivement **uniquement les tâches commentées dans [deployer.sh](deployer.sh)** avec vos commandes de déploiement validées. Le Secret, les tests fonctionnels, la charge et le HPA restent hors du script. Ne lancez le script complet qu’à la fin de l’étape 2.

### 2. Écrire l’Ingress et vérifier le réseau

Rédigez `manifestes/ui-ingress.yaml` :

- Nom de l’objet (`metadata.name`) : **`boutique`**.
- Classe **`traefik`**, nom du site (`spec.rules.host`) : **`boutique.blackfriday.test`**.
- Chemin **`/`** et ses sous-chemins.
- Destination : Service **`ui`**, port **`8081`**.

Testez votre manifeste Ingress avec un dry-run serveur, puis appliquez-le avant les vérifications suivantes.

Le navigateur joint Traefik sur **80**; le conteneur `ui` écoute sur **8080**. Les autres Services restent internes.

Associez le nom du site à l’IP d’entrée de Traefik. Ouvrez la boutique, affichez le catalogue et passez une commande. **Conservez son Order ID pour l’étape 4.**

Depuis un Pod temporaire `nicolaka/netshoot`, vérifiez la résolution DNS de `catalog` et une réponse **HTTP 200** à **`http://catalog:80/health`**. Supprimez ensuite le Pod de diagnostic.

Ajoutez la validation et l’application de l’Ingress dans `deployer.sh`. Après avoir confirmé l’accès à la boutique, retirez le bloc de protection du squelette et lancez le script complété pour la première fois.

```bash
# Vérifier le déploiement regroupé dans le script.
bash deployer.sh
```

Vérifiez de nouveau que les composants sont prêts et que la boutique s’affiche. Poursuivez ensuite à l’étape 3. Le test final de conservation des données aura lieu à l’étape 7.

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
4. Revenez à **un seul réplica prêt** et gardez `replicas: 1` dans le manifeste initial.

### 4. Vérifier la persistance

1. Retrouvez l’Order ID de l’étape 2 par **`GET /orders`**. Un port-forward vers le Service `orders` est possible.
2. Comparez le nom et l’UID du Pod PostgreSQL, le PVC et le PV avant et après le remplacement.
3. Supprimez **seulement le Pod PostgreSQL**, puis attendez son remplaçant prêt.
4. Retrouvez la même commande par l’API et comparez les cinq éléments.

Le test porte sur le remplacement du Pod, sans suppression du PVC. Aucune installation NFS ni sauvegarde à mettre en place n’est demandée.

### 5. Comparer sans et avec autoscaling

Pour préparer le Black Friday, comparez **un Pod fixe**, puis **le HPA**. Le script fourni sollicite le CPU de `ui` via **`ui:8081/utility/stress/{iterations}`**. Il ne teste pas toute la chaîne d’achat.

Ouvrez `charge/charge-ui-job.yaml` et `charge/test.js`. Repérez les paramètres de charge et de durée. Conservez leurs valeurs pour les deux essais.

Créez le ConfigMap **`charge-ui-script`** dans `tp3-boutique`, à partir de `charge/test.js`. La clé du fichier doit être **`test.js`**, comme attendu par le Job. **Gardez les mêmes images, ressources par Pod, script, durée et paramètres du Job pour les deux essais.** Si vous changez un réglage, recommencez les deux essais.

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

Si des Pods ont été ajoutés, observez leur diminution. Pendant que le HPA pilote `ui`, **n’utilisez pas `scale` et ne réappliquez pas son Deployment pour imposer un nombre de réplicas**.

Vérifiez les requêtes réussies, les mesures CPU et les conditions du HPA. Atteindre quatre Pods n’est pas une obligation. Si le Job affiche `Failed`, lisez ses journaux : un seuil d’erreurs k6 peut avoir été dépassé. Les deux journaux k6 en texte restent les seuls résultats de charge à remettre; aucun tableau d’analyse n’est demandé.

### 6. Corriger un incident

L’enseignant vous fournira un symptôme et un manifeste, accessibles aussi hors classe. Appliquez l’incident **après les essais de charge**, sur une boutique fonctionnelle.

Identifiez la cause et enregistrez la correction dans **`manifestes/incident-corrige-service.yaml`**. Reportez-la aussi dans le manifeste de référence, puis refaites le test qui échouait. Conservez le PVC, le Secret et les données.

### 7. Rejouer le déploiement

Après les essais de charge et la correction de l’incident, vérifiez que vos fichiers contiennent les réglages finaux. Arrêtez toute charge et attendez le retour à un Pod `ui` prêt.

Retirez temporairement le HPA : le script réapplique le Deployment avec `replicas: 1` et ne doit pas entrer en conflit avec lui. Gardez son fichier pour le rétablir ensuite.

```bash
kubectl delete hpa ui -n tp3-boutique
```

Relancez votre script sur le déploiement existant, sans supprimer le namespace, le Secret ou le PVC.

```bash
bash deployer.sh
```

Vérifiez les composants prêts, l’accès à la boutique et la présence de la commande conservée à l’étape 4. Comparez les noms du PVC et du PV avant/après. Cette vérification montre que le script peut être rejoué en conservant les données; elle ne prouve pas un déploiement sur un cluster vierge.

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

**14 décembre 2026 à 23 h 59 (heure de Montréal).** Le canal de dépôt sera précisé par l’enseignant.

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
- **`resultats/`** : les deux journaux complets de k6 en texte. Le dossier est fourni; `.gitkeep` sert seulement à le conserver dans Git et n’est pas un résultat de test.
- **Les autres dossiers** : tous les fichiers finaux, fournis ou complétés, avec leurs noms exacts.

Avant le dépôt, ouvrez le ZIP et vérifiez son arborescence et les deux journaux k6. Excluez `.git`, sauvegardes, fichiers temporaires, autres ZIP, mots de passe, exports de Secret et kubeconfig. Les manifestes doivent rester propres, sans `status`, `uid` ou `resourceVersion`.

Si une partie manque, expliquez-la dans `reproduction.md`; ne fabriquez pas de résultat. Conservez votre déploiement et ses données jusqu’à la correction.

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

Les critères sont évalués séparément. Une partie incomplète n’annule pas les autres : remettez vos fichiers et indiquez les éléments incomplets dans `reproduction.md`. Helm, le VPA et la haute disponibilité de PostgreSQL ne sont pas demandés.

## Provenance

Les images proviennent de [Retail Store Sample v1.6.3](https://github.com/aws-containers/retail-store-sample-app/releases/tag/v1.6.3). Elles sont déjà publiées; aucun service AWS n’est nécessaire. [Licence du projet d’origine](LICENSE-retail-store-sample).
