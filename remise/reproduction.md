# TP3 - Instructions de reproduction

**Remise : 14 décembre 2026 à 23 h 59 (heure de Montréal).**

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
- Résultat de la réexécution finale après retrait temporaire du HPA :
- Accès Web, Order ID conservé et noms du PVC/PV avant/après :
- HPA rétabli et mesure CPU visible :

## Configuration des essais

- Request et limit CPU de `ui` :
- Paramètres et durée de la charge :
- Comment préparer l’essai sans HPA, puis celui avec HPA :
- Rapport du premier essai : `resultats/sans-hpa.txt`.
- Rapport du deuxième essai : `resultats/avec-hpa.txt`.

## Correction de l’incident

- Fichier de correction : `manifestes/incident-corrige-service.yaml`.
- Fichier de référence dans lequel la correction a aussi été reportée :

## Éléments incomplets, s’il y en a

Indiquez la partie concernée, les fichiers ou preuves manquants, le résultat obtenu et la dernière vérification effectuée. Si tout est terminé, indiquez-le.
