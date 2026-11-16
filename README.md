# TP3 - Mettre en service la boutique du cégep

## Mandat

Le cégep veut mettre en ligne une boutique de démonstration. L’équipe de développement fournit l’application et ses images. Votre mandat est de la déployer sur votre cluster K3s, de rendre ses commandes persistantes et de vérifier le comportement de l’interface sous charge. Avant de remettre votre travail, vous devrez aussi diagnostiquer et corriger un incident.

**Le TP3 compte pour 20 % de la note finale et se déroule sur deux séances de trois heures.**

- **Séance 27** · Mettre la boutique en service et démontrer la persistance d’une commande.
- **Séance 28** · Configurer et observer le HPA, puis diagnostiquer un incident.

## Préparation

### Cloner le dépôt

Dans le terminal de la VM où vous utilisez `kubectl`, clonez le dépôt avec le compte GitHub qui a accès au TP.

```bash
git clone https://github.com/420-5V6-Infrastructure-Virtuelle/tp3-k3s-etudiant.git
```

Placez-vous à la racine du projet.

```bash
cd tp3-k3s-etudiant
```

### Travailler dans VS Code

**L’utilisation de VS Code est fortement recommandée pour ce TP.** Ouvrez le dossier complet du projet pour avoir les manifestes et le terminal dans la même fenêtre.

```bash
code .
```

Reprenez les extensions vues au Lab1.

- **YAML (Red Hat)** · Repérez les problèmes d’indentation et de syntaxe. Utilisez l’autocomplétion et la validation YAML pendant que vous complétez les manifestes.
- **Kubernetes (Microsoft)** · Utilisez l’autocomplétion des champs Kubernetes et l’explorateur pour retrouver vos Pods, Services et Ingress dans le namespace du TP. Vérifiez que l’explorateur et le terminal utilisent le même contexte Kubernetes.
- **Remote – SSH** · Si VS Code est installé sur votre poste, ouvrez le dossier du TP sur la VM avec cette extension.

Utilisez le **terminal intégré** pour lancer les commandes depuis la racine du projet et lire le résultat avant de poursuivre. [Installation et extensions VS Code du Lab1](https://420-5v6.org/02-kubernetes/exercices/lab01_installation_k3s/)

## Fichiers et environnement

Utilisez le namespace `tp3-boutique` sur le cluster K3s monté durant le cours. Vérifiez que vos workers sont prêts, que les métriques sont disponibles et que Traefik et la StorageClass `local-path` sont présents.

Vous pouvez vous appuyer sur les labs précédents pour retrouver les commandes de validation, de déploiement et de diagnostic. **Appliquez un fichier à la fois** et vérifiez son résultat avant de passer au suivant.

| Fichiers | Travail attendu |
|---|---|
| `namespace.yaml`, `manifestes/catalog.yaml` et `manifestes/carts.yaml` | Fournis, prêts à être appliqués. |
| `manifestes/postgresql.yaml`, `orders.yaml`, `checkout.yaml` et `ui.yaml` | Remplacer tous les marqueurs `A_COMPLETER` dans ces fichiers. |
| `manifestes/ingress.yaml` et `charge/hpa.yaml` | Écrire les deux manifestes. |
| `charge/test.js` et `charge/job.yaml` | Utiliser le même scénario dans les deux essais. |

## Architecture de la boutique

L’application est organisée en **trois tiers**. Chaque tiers a une responsabilité. Dans cette boutique, le backend comprend quatre services qui se partagent le traitement.

Le schéma montre le trajet général d’une requête. Dans votre schéma de remise, indiquez les Services et les communications que vous aurez relevés pendant le déploiement.

```mermaid
flowchart TD
    A["Navigateur"] --> B["Traefik · Point d’entrée"]
    B -->|Règle Ingress| C["Frontend · Présentation"]
    C --> D["Backend · Traitement"]
    D --> E["Base de données · Stockage"]
```

| Tiers | Composant | Service Kubernetes | Port du Service | Rôle |
|---|---|---|---:|---|
| Présentation (**frontend**) | Interface Web | `ui` | 80 | Affiche la boutique dans le navigateur et appelle les services du backend. |
| Traitement (**backend**) | Catalogue | `catalog` | 80 | Fournit la liste et les détails des articles. |
| Traitement (**backend**) | Panier | `carts` | 80 | Gère les articles ajoutés au panier. |
| Traitement (**backend**) | Caisse | `checkout` | 80 | Prépare l’achat et demande l’enregistrement de la commande. |
| Traitement (**backend**) | Commandes | `orders` | 80 | Reçoit les commandes et les enregistre ou les relit dans la base. |
| Données (**database**) | PostgreSQL | `orders-postgresql` | 5432 | Conserve les commandes sur le volume associé au PVC. |

Dans la configuration fournie, le catalogue, le panier et l’état de la caisse fonctionnent en mémoire. **Les commandes enregistrées par le service `orders` doivent être conservées dans PostgreSQL.**

### Accès et tests

- **Traefik et Ingress** · L’Ingress définit le nom et le chemin qui donnent accès au frontend. Traefik applique cette règle aux requêtes venant du navigateur.
- **HPA** · Ajuste le nombre de réplicas du frontend selon la mesure CPU.
- **k6** · Envoie les requêtes du test de charge et produit le rapport que vous utiliserez pour comparer vos essais.

## Séance 27 · Mettre la boutique en service

### 1. Compléter la configuration et le stockage

Créez le namespace. Le manifeste de PostgreSQL contient le PVC, le Service de la base et le StatefulSet. Le StatefulSet doit conserver **un seul réplica**.

> **Lire le manifeste**
>
> **Ouvrez `manifestes/postgresql.yaml`.**
>
> - Dans le StatefulSet, sous `spec.template.spec.containers[].env`, quel Secret et quelles clés PostgreSQL s’attend-il à trouver ?
> - Comparez `spec.template.spec.volumes[].persistentVolumeClaim.claimName` au `metadata.name` du PVC. Quel nom doit relier le Pod à sa demande de stockage ?
> - Comparez la variable `PGDATA` et le `mountPath` à compléter. Où devez-vous monter le volume pour que les fichiers de PostgreSQL y soient écrits ?

- Créez le Secret attendu par PostgreSQL. Choisissez un mot de passe et conservez le même Secret pendant les essais.
- Complétez le PVC pour demander **1 Gi** sur la StorageClass `local-path`. Choisissez le mode d’accès adapté à cette base sur un seul nœud.
- Complétez le montage dans le StatefulSet. Déployez PostgreSQL et vérifiez que son Pod est prêt et que le PVC est `Bound`.

> **Lire le manifeste**
>
> **Ouvrez `manifestes/orders.yaml` et `manifestes/checkout.yaml`.**
>
> - Dans `orders.yaml`, comparez les champs `env[].valueFrom.secretKeyRef` aux références lues dans PostgreSQL. Quelles références doivent correspondre pour que les deux composants partagent les mêmes identifiants ?
> - Dans `checkout.yaml`, sous `data.RETAIL_CHECKOUT_ENDPOINTS_ORDERS`, quelle adresse interne faut-il indiquer à partir du nom et du port du Service de commandes ?

Complétez les fichiers, puis déployez le catalogue, le panier, les commandes et la caisse. Vérifiez que chaque Deployment est prêt.

> **Lire le manifeste**
>
> **Ouvrez `manifestes/ui.yaml` avant d’appliquer le Deployment de l’interface.**
>
> - Dans `spec.template.spec.containers[].resources.requests.cpu`, quelle demande CPU allez-vous déclarer pour la première mesure ?
> - Dans `spec.template.spec.containers[].resources.limits.cpu`, quel plafond CPU allez-vous fixer ?

Complétez ensuite le CPU de l’interface dans `manifestes/ui.yaml`. Pour le premier déploiement, choisissez une **request de 100m à 250m** et une **limit de 300m à 500m**. Gardez les valeurs de mémoire fournies. Vous reviendrez sur votre choix à la séance 28. Appliquez `ui.yaml` et vérifiez qu’un Pod d’interface est prêt.

### 2. Écrire l’Ingress

Créez `manifestes/ingress.yaml` à partir des exigences suivantes.

- Utiliser la classe Ingress `traefik`.
- Répondre au nom `boutique.lab.test`, pour le chemin `/` et ses sous-chemins.
- Diriger les demandes vers le Service de l’interface et son port. Les autres Services demeurent internes.
- Associer le nom à une adresse qui permet de joindre Traefik depuis le poste qui ouvre le navigateur.

Validez puis appliquez le manifeste. Ouvrez la boutique et vérifiez que vous pouvez afficher le catalogue, ajouter un article au panier et obtenir un **Order ID** après avoir passé une commande.

**À noter dans OneNote.** Joignez une preuve d’accès à la boutique par son nom et de la confirmation de la commande. Ajoutez un schéma simple avec Traefik, l’interface, la caisse, le service de commandes et PostgreSQL. Indiquez par quels Services circulent les demandes.

### 3. Démontrer la persistance

Vous devez prouver que **la commande passée à l’étape 2** est encore disponible après le remplacement du Pod PostgreSQL. Choisissez les commandes de vérification et exécutez-les avant et après le remplacement.

1. Relevez l’Order ID et confirmez que le service `orders` renvoie cette commande. L’API interne expose la liste sur `GET /orders`. Un accès temporaire au Service par port-forward est possible.
2. Relevez le nom et l’UID du Pod PostgreSQL, ainsi que le PVC et le volume auquel il est lié.
3. Supprimez uniquement le **Pod PostgreSQL** et attendez que son remplaçant soit prêt.
4. Vérifiez l’UID du nouveau Pod, le lien entre le PVC et le volume, puis retrouvez le même Order ID par l’API. Utilisez la commande passée avant le remplacement pour les deux vérifications.

**À noter dans OneNote.** Présentez un tableau « Avant / Après » avec le nom et l’UID du Pod, le nom du PVC, le nom du PV et l’Order ID. Joignez les commandes et les extraits de sortie qui établissent vos résultats. Expliquez le rôle du StatefulSet et du PVC dans ce que vous avez observé.

## Séance 28 · Observer la charge et dépanner

### 4. Mesurer l’interface et écrire le HPA

Le scénario fourni sollicite le CPU de l’interface en passant par le Service `ui`. Il est indépendant du parcours d’achat. Réutilisez les fichiers de `charge/` pour les deux essais et gardez le même scénario.

> **Lire le manifeste**
>
> **Avant de lancer le Job, ouvrez `charge/job.yaml`.**
>
> - Dans `spec.template.spec.volumes[].configMap.name`, quel nom doit porter le ConfigMap qui fournit le script ?
> - Comparez `spec.template.spec.containers[].args` à `volumeMounts[].mountPath`. Sous quel nom le fichier du script doit-il être accessible dans ce dossier ?
> - Dans `spec.template.spec.containers[].env`, quels réglages devrez-vous garder identiques dans les deux essais ?

1. **Essai de référence.** Avec un seul Pod d’interface prêt, notez son CPU au repos. Créez dans le namespace le ConfigMap que le Job attend, à partir de `charge/test.js`, puis appliquez le Job fourni. Relevez le CPU pendant l’essai et conservez le rapport k6.
2. **Choix des ressources.** Utilisez vos mesures pour confirmer ou ajuster les valeurs CPU dans `manifestes/ui.yaml`, dans les limites données à la séance 27. Expliquez votre choix et précisez si vous avez changé les valeurs entre les essais. Si vous modifiez le Deployment, attendez qu’un Pod soit prêt avant d’ajouter le HPA.
3. **HPA à écrire.** Créez `charge/hpa.yaml` pour le Deployment `ui`. Il doit maintenir **de 1 à 3 réplicas** et viser une utilisation moyenne de **50 % de la request CPU**. Validez et appliquez votre manifeste.
4. **Essai avec HPA.** Supprimez le Job de référence une fois ses journaux sauvegardés. Démarrez le suivi du HPA **avant** de recréer le Job. Attendez une mesure CPU au repos, puis lancez le même scénario. Observez `TARGETS`, l’évolution des réplicas et le nombre de Pods réellement prêts. Conservez le second rapport.

**À noter dans OneNote.** Comparez dans un tableau le nombre de requêtes, le `p(95)`, le taux d’échec, le CPU maximal observé pour un Pod d’interface et le nombre maximal de Pods prêts. Pour le deuxième essai, notez également la cible, le maximum observé dans `TARGETS` et l’évolution des réplicas. Si aucun réplica n’est ajouté, appuyez votre explication sur les mesures, le résultat du Job et les conditions ou événements du HPA.

### 5. Diagnostiquer un incident de mise en service

L’enseignant vous remettra un manifeste d’incident et le symptôme à reproduire. Appliquez ce manifeste dans le namespace du TP lorsque votre essai de charge est terminé. Reproduisez le symptôme, formulez une hypothèse et choisissez les commandes qui permettent de confirmer la cause.

Enregistrez la correction dans `incident-corrige.yaml`. Appliquez le fichier corrigé et refaites le test qui échouait. Conservez les données de la boutique pendant le dépannage.

**À noter dans OneNote.** Indiquez le symptôme, votre hypothèse, la commande et le résultat qui ont établi la cause, le champ YAML corrigé et la preuve que le service fonctionne de nouveau.

## Remise et évaluation

- Déposez les **quatre fichiers complétés**, les **deux manifestes écrits** et `incident-corrige.yaml`.
- Joignez les **deux rapports k6** et un **PDF des pages OneNote** contenant vos preuves et vos explications. Identifiez le test auquel correspond chaque résultat.
- Dans les preuves, indiquez le nom du Secret et ses clés. Gardez les valeurs confidentielles hors des fichiers remis.

| Critère | Pondération dans le TP |
|---|---:|
| Configuration, communications et accès par Ingress | 25 % |
| Configuration du stockage et preuve de persistance | 20 % |
| Ressources, HPA et interprétation de la charge | 25 % |
| Diagnostic, correction du manifeste et vérification | 20 % |
| Qualité des preuves et des explications | 10 % |
| **Total** | **100 %** |

Les critères sont évalués séparément. Si une partie demeure incomplète, remettez les manifestes et les preuves que vous avez pu produire. Indiquez le résultat obtenu et la dernière vérification effectuée.

## Provenance

Les images de la boutique proviennent de [Retail Store Sample v1.6.3](https://github.com/aws-containers/retail-store-sample-app/releases/tag/v1.6.3). Les manifestes sont adaptés pour K3s. [Licence du projet d’origine](provenance/LICENSE-retail-store-sample).
