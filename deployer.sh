#!/usr/bin/env bash
# Exécuter depuis le dossier du projet : bash deployer.sh
# Les numéros ci-dessous correspondent aux sous-étapes du TP.
# Compléter uniquement les onze TODO avec vos commandes de déploiement validées.
# Conserver les commandes fournies, sauf les deux lignes à supprimer indiquées plus bas.
# Appliquer chaque fichier séparément; ne pas appliquer un dossier entier.
set -eu

# Commande fournie : travailler dans le dossier du script.
cd -- "$(dirname -- "$0")"

# Ci-dessous, echo affiche le message et exit 1 arrête immédiatement le script.
# Supprimer ces deux lignes après avoir complété les TODO.
echo "Squelette à compléter avant utilisation."
exit 1

# TP 1.1 — Créer le namespace.
# 1 commande kubectl à ajouter.
# Fichier : namespace.yaml
# TODO : Créer le namespace tp3-boutique à l'aide du fichier namespace.yaml



# TP 1.2 — Secret déjà créé manuellement : commande fournie à conserver.
# Aucune commande à ajouter : la vérification est fournie.
# Vérifier uniquement sa présence; ne pas ajouter sa création ni afficher ses valeurs.
kubectl get secret orders-db -n tp3-boutique >/dev/null



# TP 1.3 — Déployer PostgreSQL et le stockage.
# Fichier : manifestes/postgresql-pvc-service-statefulset.yaml à compléter.
# TODO : ajouter le dry-run serveur, l'apply avec -n tp3-boutique et la vérification du pvc
# Inscrivez les 3 commandes demandées dans ce points
# Tester le manifeste pour détecter les erreurs sans créer les ressources.


# Appliquer le manifeste.


# Attendre que PostgreSQL soit prêt.
kubectl rollout status statefulset/orders-postgresql -n tp3-boutique-enseignant --timeout=300s


# Vérifier que le PVC affiche Bound dans la colonne STATUS.



# TP 1.4 — Déployer le backend, un composant à la fois :
# 20 commandes kubectl à ajouter : 5 par composant.
# catalog, carts, orders, checkout.
# Pour chaque composant, les fichiers sont :
# configuration/COMPOSANT-configmap.yaml, sans -n;
# manifestes/COMPOSANT-deployment-service.yaml, avec -n tp3-boutique.
# TODO : pour chaque composant, ajouter dry-run puis apply du ConfigMap,
# puis dry-run et apply du fichier Deployment/Service,
# puis rollout status de son Deployment (300s), avant de passer au suivant.



# TP 1.5 — Déployer l'interface.
# 5 commandes kubectl à ajouter.
# Fichiers : configuration/ui-configmap.yaml, sans -n;
# manifestes/ui-deployment-service.yaml, avec -n tp3-boutique.
# TODO : ajouter dry-run puis apply du ConfigMap,
# puis dry-run et apply du fichier Deployment/Service,
# puis rollout status du Deployment ui (300s).



# TP 2.2 — Déployer l'Ingress rédigé au point 2.1.
# 2 commandes kubectl à ajouter.
# Fichier : manifestes/ui-ingress.yaml.
# TODO : ajouter le dry-run serveur puis l'apply avec -n tp3-boutique.



# TP 2.4 — Afficher le bilan du script.
# 1 commande kubectl à ajouter.
# TODO : ajouter un kubectl get des deployments, statefulsets, pods,
# services, ingresses et pvc dans tp3-boutique.



# TP 3.1 — Appliquer le nouveau thème.
# 2 commandes kubectl à ajouter.
# Fichier : configuration/ui-configmap.yaml, sans -n.
# TODO : ajouter le dry-run serveur puis l'apply de ce ConfigMap.



# Pause fournie : observer le thème avant de remplacer les Pods.
read -r -p "Actualisez la boutique et observez le thème. Entrée pour continuer. "



# TP 3.2 — Faire prendre en compte la nouvelle configuration.
# 2 commandes kubectl à ajouter.
# Deployment : ui, dans le namespace tp3-boutique.
# TODO : ajouter le rollout restart du Deployment,
# puis son rollout status (300s), sans modifier l'image.



# Pause fournie : vérifier le thème après le remplacement des Pods.
read -r -p "Actualisez la boutique et vérifiez le nouveau thème. Entrée pour continuer. "



# TP 3.3 — Passer à deux réplicas.
# 4 commandes kubectl à ajouter.
# Deployment : ui, dans le namespace tp3-boutique.
# TODO : ajouter la commande pour passer à deux réplicas,
# puis le rollout status (300s), l'affichage des Pods ui avec leurs IP
# et l'affichage des EndpointSlices du Service ui.



# Pause fournie : comparer les IP des Pods aux destinations du Service.
read -r -p "Comparez les deux Pods prêts et les EndpointSlices. Entrée pour continuer. "



# TP 3.4 — Remplacer un seul Pod ui.
# 4 commandes kubectl à ajouter; la sélection du Pod est fournie.
# Sélection fournie à conserver : la variable contient le nom d'un Pod ui.
pod_a_remplacer=$(kubectl get pods -n tp3-boutique -l app.kubernetes.io/name=ui -o jsonpath='{.items[0].metadata.name}')
test -n "$pod_a_remplacer"

# TODO : supprimer uniquement le Pod nommé dans "$pod_a_remplacer",
# puis ajouter le rollout status de ui (300s), l'affichage des Pods ui
# et l'affichage des EndpointSlices du Service ui, dans tp3-boutique.



# Pause fournie : observer le remplacement avant le retour à un réplica.
read -r -p "Vérifiez les deux Pods prêts et leurs destinations. Entrée pour continuer. "



# TP 3.5 — Revenir à un réplica.
# 3 commandes kubectl à ajouter.
# Deployment : ui, dans le namespace tp3-boutique.
# TODO : ajouter la commande pour revenir à un réplica,
# puis le rollout status (300s) et l'affichage des Pods ui avec leurs IP.



# Hors script : création du Secret, test de persistance (4), charge/HPA (5).
# Seule la suppression d'un Pod ui prévue en 3.4 est permise ici.
# Ne pas supprimer de Secret, PVC, PV, Service ou namespace.
# Ne pas appliquer ui-hpa.yaml ni incident-corrige-service.yaml ici.
# Point 7 suspendu : aucune réexécution finale demandée.
