#!/usr/bin/env bash
# Exécuter depuis le dossier du projet : bash deployer.sh
# Les numéros ci-dessous correspondent aux sous-étapes du TP.
# Compléter uniquement les six TODO avec vos commandes de déploiement validées.
# Conserver les commandes fournies, sauf les deux lignes à supprimer indiquées plus bas.
# Appliquer chaque fichier séparément; ne pas appliquer un dossier entier.
set -eu

# Commande fournie : travailler dans le dossier du script.
cd -- "$(dirname -- "$0")"

# TP 1.6 : compléter progressivement les blocs liés aux points 1.1 à 1.5.
# TP 2.4 : lorsque l'Ingress fonctionne et que tous les TODO sont complétés,
# supprimer uniquement ces deux lignes, qui empêchent l'exécution du script :
# echo "Squelette à compléter avant utilisation."
# exit 1
# Ci-dessous, echo affiche le message et exit 1 arrête immédiatement le script.
echo "Squelette à compléter avant utilisation."
exit 1

# TP 1.1 — Créer le namespace.
# Fichier : namespace.yaml, sans -n.
# TODO : ajouter son kubectl apply.

# TP 1.2 — Secret déjà créé manuellement : commande fournie à conserver.
# Vérifier uniquement sa présence; ne pas ajouter sa création ni afficher ses valeurs.
kubectl get secret orders-db -n tp3-boutique >/dev/null

# TP 1.3 — Déployer PostgreSQL et le stockage.
# Fichier : manifestes/postgresql-pvc-service-statefulset.yaml.
# Le PVC est créé initialement, puis réutilisé sans suppression.
# TODO : ajouter le dry-run serveur, l'apply avec -n tp3-boutique,
# puis le rollout status du StatefulSet orders-postgresql (300s).

# TP 1.4 — Déployer le backend, un composant à la fois :
# catalog, carts, orders, checkout.
# Pour chaque composant, les fichiers sont :
# configuration/COMPOSANT-configmap.yaml, sans -n;
# manifestes/COMPOSANT-deployment-service.yaml, avec -n tp3-boutique.
# TODO : pour chaque composant, ajouter dry-run puis apply du ConfigMap,
# puis dry-run et apply du fichier Deployment/Service,
# puis rollout status de son Deployment (300s), avant de passer au suivant.

# TP 1.5 — Déployer l'interface.
# Fichiers : configuration/ui-configmap.yaml, sans -n;
# manifestes/ui-deployment-service.yaml, avec -n tp3-boutique.
# TODO : ajouter dry-run puis apply du ConfigMap,
# puis dry-run et apply du fichier Deployment/Service,
# puis rollout status du Deployment ui (300s).

# TP 2.2 — Déployer l'Ingress rédigé au point 2.1.
# Fichier : manifestes/ui-ingress.yaml.
# TODO : ajouter le dry-run serveur puis l'apply avec -n tp3-boutique.

# TP 2.4 — Afficher le bilan du script.
# TODO : ajouter un kubectl get des deployments, statefulsets, pods,
# services, ingresses et pvc dans tp3-boutique.

# Hors script : tests du point 2.3, création du Secret (1.2),
# bilan manuel du point 1.6, changements de configuration/réplicas (3),
# test de persistance (4), charge/HPA (5) et injection d'incident (6).
# Ne pas supprimer de ressources ni appliquer ui-hpa.yaml ou incident-corrige-service.yaml ici.
# TP 7 : rejouer ce même script après retrait temporaire du HPA; ne pas ajouter d'étape.
