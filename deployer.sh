#!/usr/bin/env bash
# Exécuter depuis le dossier du projet : bash deployer.sh
# Prérequis : bon contexte kubectl; namespace et Secret orders-db déjà créés.
# But : déployer les fichiers demandés, sans supprimer les ressources ni les données.
# Complétez seulement les six emplacements TODO ci-dessous avec vos commandes validées.
# Conservez les commandes déjà fournies, sauf le bloc de protection indiqué plus bas.
# N'ajoutez pas de nouvelle étape ni d'application globale d'un dossier.
set -eu

# Travailler dans le dossier contenant ce script : commande fournie, à conserver.
cd -- "$(dirname -- "$0")"

# BLOC DE PROTECTION : compléter progressivement pendant les étapes 1 et 2 du TP.
# Après l'Ingress fonctionnel et tous les TODO complétés, retirer seulement
# les deux lignes echo et exit suivantes pour permettre le premier lancement.
echo "Squelette à compléter avant utilisation."
exit 1

# 1. Namespace : appliquer uniquement namespace.yaml, sans -n.
# TODO : ajouter la commande kubectl apply de ce fichier fourni.

# Secret : commande fournie, à conserver. Vérifier sa présence sans afficher ses valeurs.
# Le Secret se crée manuellement avant le script; ne pas ajouter sa création ici.
kubectl get secret orders-db -n tp3-boutique >/dev/null

# 2. Configuration : cinq fichiers, chacun testé puis appliqué sans -n :
# configuration/catalog-configmap.yaml, configuration/carts-configmap.yaml,
# configuration/orders-configmap.yaml, configuration/checkout-configmap.yaml,
# configuration/ui-configmap.yaml.
# TODO : ajouter un dry-run serveur puis un apply pour chaque fichier, un à la fois.

# 3. PostgreSQL : manifestes/postgresql-pvc-service-statefulset.yaml.
# Le fichier crée le PVC initial; les exécutions suivantes réutilisent ce volume.
# TODO : ajouter le dry-run serveur, l'apply avec -n tp3-boutique,
# puis le rollout status du StatefulSet orders-postgresql (délai maximal 300s).

# 4. Backend : ces quatre fichiers, dans l'ordre, chacun déployé séparément :
# manifestes/catalog-deployment-service.yaml, manifestes/carts-deployment-service.yaml,
# manifestes/orders-deployment-service.yaml, manifestes/checkout-deployment-service.yaml.
# TODO : pour chaque fichier, ajouter le dry-run serveur, l'apply avec -n tp3-boutique,
# puis le rollout status de son Deployment : catalog, carts, orders ou checkout (300s).

# 5. Interface : manifestes/ui-deployment-service.yaml.
# TODO : ajouter le dry-run serveur, l'apply avec -n tp3-boutique,
# puis le rollout status du Deployment ui (300s).

# 6. Accès Web : manifestes/ui-ingress.yaml.
# TODO : ajouter le dry-run serveur et l'apply avec -n tp3-boutique,
# puis un kubectl get affichant deployments, statefulsets, pods, services, ingresses et pvc
# dans tp3-boutique. Ce bilan ne remplace pas les tests fonctionnels manuels.

# FIN DU PÉRIMÈTRE : ne pas ajouter d'autres commandes après ces tâches.
# Garder hors du script : création/rotation du Secret, suppression de ressources,
# modification des réplicas avec scale, restart, incident, curl, port-forward,
# tests de persistance et outils de charge/ (ConfigMap k6 et Job).
# Ne pas appliquer manifestes/ui-hpa.yaml ni manifestes/incident-corrige-service.yaml ici.
# Le HPA s'applique séparément à l'étape 5 du TP, puis après la validation finale.
