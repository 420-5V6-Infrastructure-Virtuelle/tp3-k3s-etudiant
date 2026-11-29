# TP3 - Mettre en service la boutique du cégep

## Votre mandat

**La boutique du cégep prépare le Black Friday.** Elle attend beaucoup plus de visiteurs que d’habitude. Votre mandat est de déployer l’application sur K3s, de conserver ses commandes et de vérifier que l’interface peut ajouter des Pods lorsque la charge augmente.

**Valeur : 20 % de la note finale.** Vous avez deux séances de trois heures et pouvez travailler à l’extérieur. Les parties ne sont pas réparties par séance.

Utilisez votre cluster existant et les images fournies. Aucun développement de l’application ni construction d’image n’est demandé.

## Travail personnel et utilisation de l’IA

**L’utilisation d’une intelligence artificielle est interdite pour ce TP**, y compris pour générer, compléter, corriger ou expliquer les manifestes, le script et le rapport. Désactivez les assistants IA dans votre éditeur, comme Copilot. Le site du cours, les labs, la documentation et les fonctions classiques de VS Code restent permis.

Vous devez comprendre vos fichiers et vos commandes. Ajoutez la déclaration de travail personnel prévue dans le modèle de rapport.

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

Ce schéma donne une vue générale. Votre schéma de remise devra préciser les communications réellement configurées.

| Tiers | Composant | Service Kubernetes | Port du Service | Port du conteneur | Rôle |
|---|---|---|---:|---:|---|
| Présentation (Frontend) | Interface Web | `ui` | 8081 | 8080 | Sert les pages et appelle le backend. |
| Traitement (Backend) | Catalogue | `catalog` | 80 | 8080 | Fournit les articles. |
| Traitement (Backend) | Panier | `carts` | 80 | 8080 | Conserve le contenu des paniers en mémoire. |
| Traitement (Backend) | Caisse | `checkout` | 80 | 8080 | Prépare l’achat et demande son enregistrement à `orders`. |
| Traitement (Backend) | Commandes | `orders` | 80 | 8080 | Enregistre et relit les commandes dans PostgreSQL. |
| Données (Database) | PostgreSQL | `orders-postgresql` | 5432 | 5432 | Conserve les commandes sur le volume associé au PVC `orders-data`. |

Le catalogue, le panier et l’état de la caisse fonctionnent en mémoire. **La preuve de persistance porte sur une commande enregistrée par `orders` dans PostgreSQL.** Il y aura des tests de mise à l’échelle (autoscaling) seulement sur le composant **`ui`**.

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
| `charge/ui-hpa.yaml` | <span class="tp3-travail tp3-travail-ecrire">**À écrire** — Rédiger le HPA selon les exigences de l’étape 5.</span> |
| `charge/test.js`, `charge/charge-ui-job.yaml` | <span class="tp3-travail tp3-travail-fourni">**Fourni** — Utiliser la même charge dans les deux essais.</span> |
| `manifestes/incident-corrige-service.yaml` | <span class="tp3-travail tp3-travail-modifier">**À modifier à l’étape 6** — Reprendre le manifeste d’incident fourni et enregistrer sa correction.</span> |

Les fichiers Ingress, HPA et de correction contiennent seulement des consignes : leur contenu reste à écrire.

### Méthode à suivre

1. Créez le namespace avec `namespace.yaml`; vous pouvez appliquer directement ce fichier fourni.
2. Appliquez les ConfigMaps sans `-n` : leur namespace est dans le fichier. Pour les fichiers de `manifestes/` et `charge/`, utilisez **`-n tp3-boutique`**.
3. Pour chaque autre fichier prêt, faites un **dry-run serveur** pour repérer les erreurs, puis **apply** et une **vérification du résultat**. Suivez aussi le `rollout status` des Deployments et du StatefulSet.

Appliquez un fichier à la fois. Un dry-run réussi ne remplace pas un test de fonctionnement.

**Complétez aussi [le squelette `deployer.sh`](deployer.sh) au fur et à mesure.** Ce squelette regroupe uniquement le déploiement : configurations, stockage, composants et Ingress. Gardez les tests, la charge, le HPA et le dépannage à l’extérieur du script.

Avant sa première exécution, créez le namespace puis le Secret demandé à l’étape 1. Le script conserve le Secret existant. Il crée le PVC au premier déploiement et le réutilise ensuite, sans le supprimer. `set -eu`, déjà fourni, arrête le script si une commande échoue ou si une variable non définie est utilisée. Retirez le message et `exit 1` lorsque le squelette est complété.

Lancez votre script depuis un terminal Bash :

```bash
bash deployer.sh
```

**Pendant le travail, remplissez [le modèle de rapport](remise/modele-rapport.md).** Répondez à ses questions et conservez les preuves demandées ci-dessous, sans copier chaque sortie du terminal.

## Travail à réaliser

### 1. Déployer les composants et le stockage

> **Lire le manifeste**
>
> Ouvrez `manifestes/postgresql-pvc-service-statefulset.yaml`.
>
> - Dans le PVC, quelles valeurs faut-il placer dans `storageClassName`, `accessModes` et `requests.storage` ?
> - Dans le StatefulSet, comparez les références du Secret, `PGDATA`, `mountPath` et `claimName`. Quels liens devez-vous compléter ?

Créez le Secret attendu dans `tp3-boutique`. Complétez le stockage : **1 Gi**, classe **`local-path`**, montage adapté à PostgreSQL. Gardez **un seul réplica** de la base. Vérifiez son Pod prêt et son PVC `Bound`.

> **Lire le manifeste**
>
> Ouvrez `manifestes/orders-deployment-service.yaml` et les ConfigMaps `orders` et `checkout` dans `configuration/`.
>
> - Dans `orders`, quelles références `secretKeyRef` doivent correspondre à celles de PostgreSQL ?
> - Dans les deux ConfigMaps, quels noms de Services et ports permettent de joindre la base et le service des commandes ?

Complétez les champs `A_COMPLETER`, puis déployez **catalogue, panier, commandes et caisse** avec leur configuration.

> **Lire le manifeste**
>
> Ouvrez `configuration/ui-configmap.yaml` et `manifestes/ui-deployment-service.yaml`.
>
> - Dans `envFrom`, `resources` et `readinessProbe`, où sont déclarés la configuration, les ressources et le test de disponibilité ?
> - Comparez les labels des Pods, le sélecteur du Service et les ports : quels champs doivent correspondre ?

Pour `ui`, choisissez une **request CPU de 100m à 250m** et une **limit de 300m à 500m**. Gardez la mémoire et les sondes fournies. Déployez l’interface avec un seul Pod prêt.

**Preuves :** composants prêts sur les workers, lien PVC/PV et démarche dry-run/apply/rollout pour `ui`. Expliquez le rôle du StatefulSet et la différence entre `Running` et prêt.

### 2. Écrire l’Ingress et vérifier le réseau

Rédigez `manifestes/ui-ingress.yaml` :

- Nom de l’objet (`metadata.name`) : **`boutique`**.
- Classe **`traefik`**, nom du site (`spec.rules.host`) : **`boutique.blackfriday.test`**.
- Chemin **`/`** et ses sous-chemins.
- Destination : Service **`ui`**, port **`8081`**.

Le navigateur joint Traefik sur **80**; le conteneur `ui` écoute sur **8080**. Les autres Services restent internes.

Associez le nom du site à l’IP d’entrée de Traefik. Ouvrez la boutique, affichez le catalogue et passez une commande. **Conservez son Order ID pour l’étape 4.**

Depuis un Pod temporaire `nicolaka/netshoot`, vérifiez la résolution DNS de `catalog` et une réponse **HTTP 200** à **`http://catalog:80/health`**. Supprimez ensuite le Pod de diagnostic.

**Preuves :** accès par nom, confirmation de commande, DNS et HTTP internes. Ajoutez un schéma des composants, Services et ports. Expliquez les rôles de CoreDNS, Flannel, du fichier hosts, du sélecteur et des ports du Service `ui`.

### 3. Modifier la configuration et les réplicas

**Thème de la boutique**

Dans `configuration/ui-configmap.yaml`, choisissez un autre thème parmi `default`, `green`, `orange` et `teal`.

1. Appliquez le ConfigMap seul et observez la page.
2. Demandez au Deployment de remplacer ses Pods, attendez qu’ils soient prêts et vérifiez le nouveau thème.
3. Conservez les valeurs avant/après et la même référence d’image. Expliquez quand les nouvelles variables sont reçues.

**Réplicas de `ui`, avant le HPA**

1. Avec une commande impérative, passez à **deux Pods prêts**.
2. Comparez leurs IP aux destinations du Service dans ses EndpointSlices.
3. Supprimez un Pod et vérifiez son remplacement : deux Pods doivent redevenir prêts, sans modifier le Service.
4. Revenez à **un seul réplica prêt** et gardez `replicas: 1` dans le manifeste initial.

**Preuves :** avant/après et explication du remplacement automatique. La répartition entre les workers n’a pas à être égale.

**À expliquer :** pour préparer QA, quel namespace, quelles configurations et quelles données faudrait-il prévoir ? Quels fichiers et images seraient réutilisables ? Aucun deuxième déploiement n’est demandé.

### 4. Vérifier la persistance

1. Retrouvez l’Order ID de l’étape 2 par **`GET /orders`**. Un port-forward vers le Service `orders` est possible.
2. Notez le nom et l’UID du Pod PostgreSQL, le PVC et le PV.
3. Supprimez **seulement le Pod PostgreSQL**, puis attendez son remplaçant prêt.
4. Retrouvez la même commande par l’API et comparez les cinq éléments.

**Preuve :** tableau « Avant / Après » avec les commandes et sorties utiles. Le nom du Pod peut rester identique : vérifiez son remplacement avec l’UID.

Expliquez les limites du stockage local, la différence avec une sauvegarde et ce qu’apporterait NFS. Aucune installation NFS n’est demandée.

### 5. Comparer sans et avec autoscaling

Pour préparer le Black Friday, comparez **un Pod fixe**, puis **le HPA**. Le script fourni sollicite le CPU de `ui` via **`ui:8081/utility/stress/{iterations}`**. Il ne teste pas toute la chaîne d’achat.

> **Lire le manifeste**
>
> Ouvrez `charge/charge-ui-job.yaml` et `charge/test.js`.
>
> - Comparez le ConfigMap référencé, les arguments et `mountPath` : comment le Job retrouve-t-il son script ?
> - Dans `env`, le script et `activeDeadlineSeconds`, quels paramètres fixent la charge et sa durée ?

Créez le ConfigMap **`charge-ui-script`** dans `tp3-boutique`, à partir de `charge/test.js`. La clé du fichier doit être **`test.js`**, comme attendu par le Job. **Gardez les mêmes images, ressources par Pod, script, durée et paramètres du Job pour les deux essais.** Si vous changez un réglage, recommencez les deux essais.

**Essai 1 — Sans HPA**

Avec un seul Pod `ui` prêt et aucun HPA, relevez le CPU au repos. Lancez le Job et observez le CPU et les Pods prêts. Sauvegardez les journaux dans **`resultats/sans-hpa.txt`**, puis supprimez le Job terminé.

**HPA à écrire dans `charge/ui-hpa.yaml`**

- Nom du HPA (`metadata.name`) : **`ui`**.
- Deployment ciblé : **`ui`**, dans le namespace du TP.
- Minimum **1**, maximum **4** réplicas.
- Cible CPU : **60 % de la request**; calculez aussi cette cible en `m`.
- Diminution : stabilisation de **90 secondes**, puis au plus **un Pod par période de 45 secondes**.

**Essai 2 — Avec HPA**

Appliquez le HPA. Attendez un réplica prêt, le CPU au repos et une mesure connue dans `TARGETS`. **Lancez le suivi du HPA avant le Job**, puis reprenez le même scénario. Sauvegardez les journaux dans **`resultats/avec-hpa.txt`** et supprimez le Job terminé.

Si des Pods ont été ajoutés, observez leur diminution. Pendant que le HPA pilote `ui`, **n’utilisez pas `scale` et ne réappliquez pas son Deployment pour imposer un nombre de réplicas**.

**Preuves :** deux rapports et tableau comparant requêtes, débit, `p(95)`, échecs, HTTP 200, CPU et maximum de Pods prêts. Ajoutez l’évolution de `TARGETS` et des réplicas pendant et après la charge.

Expliquez les gains ou les limites observés face au pic de fréquentation. Si aucun Pod n’est ajouté, appuyez l’explication sur les requêtes, métriques et conditions du HPA. Atteindre quatre Pods n’est pas une obligation. Si le Job affiche `Failed`, lisez ses journaux : un seuil d’erreurs k6 peut avoir été dépassé.

### 6. Corriger un incident

L’enseignant vous fournira un symptôme et un manifeste, accessibles aussi hors classe. Appliquez l’incident **après les essais de charge**, sur une boutique fonctionnelle.

Identifiez la cause et enregistrez la correction dans **`manifestes/incident-corrige-service.yaml`**. Reportez-la aussi dans le manifeste de référence, puis refaites le test qui échouait. Conservez le PVC, le Secret et les données.

**Preuve :** courte fiche de dépannage avec symptôme, hypothèse, commande et sortie décisives, champ corrigé et résultat final. Elle doit permettre à un collègue de réutiliser la démarche.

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
kubectl apply --dry-run=server -n tp3-boutique -f charge/ui-hpa.yaml
```

Rétablissez ensuite le HPA.

```bash
kubectl apply -n tp3-boutique -f charge/ui-hpa.yaml
```

Vérifiez que sa mesure CPU réapparaît dans `TARGETS`.

```bash
kubectl get hpa ui -n tp3-boutique
```

**Preuves :** résultat de la réexécution, accès Web, même Order ID et mêmes PVC/PV. Dans `reproduction.md`, indiquez les prérequis et comment lancer le script; ne recopiez pas ses commandes.

## Remise

**14 décembre 2026 à 23 h 59 (heure de Montréal).** Le canal de dépôt sera précisé par l’enseignant.

**Retard : 10 % de pénalité par jour. Après cinq jours de retard, la note est de 0.**

Chaque étudiant remet **`MATRICULE.zip`**, par exemple `1234567.zip`, en conservant les zéros initiaux. Placez les fichiers suivants directement à la racine du ZIP :

```text
1234567.zip
├── deployer.sh
├── namespace.yaml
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
│   └── incident-corrige-service.yaml
├── charge/
│   ├── charge-ui-job.yaml
│   ├── ui-hpa.yaml
│   └── test.js
├── resultats/
│   ├── sans-hpa.txt
│   └── avec-hpa.txt
└── remise/
    ├── rapport.pdf
    └── reproduction.md
```

- **`remise/rapport.pdf`** : preuves et réponses OneNote suivant [le modèle de rapport](remise/modele-rapport.md), avec nom et matricule.
- **`deployer.sh`** : votre script de déploiement complété.
- **`remise/reproduction.md`** : prérequis, lancement du script et instructions pour recréer le Secret, selon [le modèle fourni](remise/reproduction.md). Indiquez son nom et ses clés, sans leurs valeurs.
- **`resultats/`** : les deux journaux complets de k6 en texte.
- **Les autres dossiers** : tous les fichiers finaux, fournis ou complétés, avec leurs noms exacts.

Avant le dépôt, ouvrez le ZIP et vérifiez son arborescence, les rapports et le PDF. Excluez `.git`, sauvegardes, fichiers temporaires, autres ZIP, mots de passe, exports de Secret et kubeconfig. Les manifestes doivent rester propres, sans `status`, `uid` ou `resourceVersion`.

Si une partie manque, expliquez-la dans `reproduction.md`; ne fabriquez pas de preuve. Conservez votre déploiement et ses données jusqu’à la correction.

## Évaluation

| Critère | Points sur 100 |
|---|---:|
| Déploiement, lecture des manifestes et vérifications | 15 |
| Réseau, DNS et accès par Ingress | 15 |
| Modification de configuration et gestion des réplicas | 15 |
| Stockage et preuve de persistance | 20 |
| Ressources, HPA et interprétation de la charge | 20 |
| Diagnostic et correction durable | 10 |
| Organisation des preuves et reproductibilité | 5 |
| **Total** | **100** |

Les critères sont évalués séparément. Une partie incomplète n’annule pas les autres : remettez vos fichiers et expliquez votre démarche. Helm, le VPA et la haute disponibilité de PostgreSQL ne sont pas demandés.

## Provenance

Les images proviennent de [Retail Store Sample v1.6.3](https://github.com/aws-containers/retail-store-sample-app/releases/tag/v1.6.3). Elles sont déjà publiées; aucun service AWS n’est nécessaire. [Licence du projet d’origine](provenance/LICENSE-retail-store-sample).
