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

## Script du point 4

`configuration-replicas.sh` contient uniquement le test de persistance du point 4. Les commandes de déploiement, de configuration et de réplicas des points 1 à 3 sont regroupées dans `deployer.sh`. Lancer ces scripts avant le HPA; le premier lancement de `deployer.sh` intervient une fois le point 3 terminé.

Pour le point 4, réaliser les manipulations manuellement et ajouter uniquement les commandes demandées aux emplacements à compléter dans `configuration-replicas.sh`. Les commandes fournies restent en place; ne pas recopier toutes les manipulations. Exécuter ce script seulement après avoir terminé le point 4, pour vérifier son enchaînement avant remise. Le port-forward orders `18081:80` doit rester actif dans un autre terminal pendant les manipulations et la réexécution, puis être arrêté avec Ctrl+C. Le script fait partie des fichiers à corriger.
