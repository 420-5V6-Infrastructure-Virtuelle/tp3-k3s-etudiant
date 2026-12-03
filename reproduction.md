# TP3 - Instructions de reproduction

**Remise sur LÉA : 14 décembre 2026 à 23 h 59 (heure de Montréal).**

**Retard : une pénalité de 10 % par jour de retard s’applique. Après cinq jours de retard, la note du TP est de 0.**

Nom :

Matricule :

Nom du ZIP remis :

Complétez ce document avec les prérequis et les fichiers de votre projet. Ne mettez aucune valeur de mot de passe ni aucun contenu de kubeconfig.

## Environnement

- Namespace de l’application :
- Nom du site utilisé dans le navigateur :
- Association à prévoir dans le fichier hosts du poste :

## Secret à recréer

- Nom du Secret :
- Namespace :
- Noms des clés :
- Instructions pour créer ce Secret avec de nouvelles valeurs, sans écrire vos valeurs actuelles :

## Script de déploiement

Le script complété se trouve à la racine : `deployer.sh`. Ne recopiez pas son contenu ici.

- Contexte kubectl et prérequis :
- Création initiale du namespace et du Secret :
- Dossier depuis lequel lancer `bash deployer.sh` :
- Moment où appliquer le HPA, séparément :

## Configuration des essais

- Request et limit CPU de `ui` :
- Paramètres et durée de la charge :
- Comment préparer l’essai sans HPA, puis celui avec HPA :
- Rapport du premier essai : `resultats/sans-hpa.txt`.
- Rapport du deuxième essai : `resultats/avec-hpa.txt`.

<!-- Point 6 temporairement suspendu.
## Correction de l’incident

- Fichier de correction : `manifestes/incident-corrige-service.yaml`.
- Fichier de référence dans lequel la correction a aussi été reportée :
-->

## Éléments incomplets, s’il y en a

Indiquez la partie concernée, les fichiers ou résultats manquants, le résultat obtenu et la dernière vérification effectuée. Si tout est terminé, indiquez-le.

## Script des points 4 et 5

`configuration-replicas.sh` regroupe le test de persistance et les deux essais de charge. Réaliser d’abord les manipulations manuellement, puis compléter uniquement les emplacements demandés. Exécuter le script après les points 4 et 5 pour vérifier l’enchaînement avant remise.

Avant de le lancer, ouvrir le port-forward orders `18081:80` dans un autre terminal et préparer le ConfigMap `charge-ui-script` avec la clé `test.js`. Le script vérifie sa présence, retire le HPA pour préparer un essai avec un Pod fixe, puis applique le HPA avant le second essai. Les pauses permettent de préparer le suivi dans un autre terminal. Garder le port-forward ouvert jusqu’à la fin du script, puis l’arrêter avec Ctrl+C.

Les journaux attendus sont `resultats/sans-hpa.txt` et `resultats/avec-hpa.txt`. `deployer.sh` reste limité aux points 1 à 3; ne pas le relancer pendant que le HPA pilote ui.

Au point 3.4, le script demande le nom d’un Pod parmi ceux qu’il vient d’afficher. Choisissez un nom actuel à chaque passage; ne supprimez ni le namespace, ni le PVC, ni le Secret pour rejouer le script. Retirez le HPA avant le rejeu de `deployer.sh`.
