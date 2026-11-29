#!/usr/bin/env bash
# Exécuter depuis le dossier du projet : bash deployer.sh
# Prérequis : bon contexte kubectl; namespace et Secret orders-db déjà créés.
# Ce script conserve le Secret et les données; il crée le PVC initial, puis le réutilise.
# Il ne lance aucun test de charge.
set -eu

# Travailler dans le dossier contenant ce script.
cd -- "$(dirname -- "$0")"

# À retirer lorsque toutes les étapes ci-dessous sont complétées.
echo "Squelette à compléter avant utilisation."
exit 1

# 1. Appliquer namespace.yaml (cette commande peut être rejouée).
# TODO : écrire la commande kubectl apply.

# Vérifier que le Secret préparé manuellement est présent, sans afficher ses valeurs.
kubectl get secret orders-db -n tp3-boutique >/dev/null

# 2. Pour chacun des cinq fichiers configuration/*-configmap.yaml :
# TODO : tester avec --dry-run=server, puis appliquer; ne pas utiliser -n.

# 3. Pour manifestes/postgresql-pvc-service-statefulset.yaml :
# TODO : tester, appliquer avec -n tp3-boutique, attendre le StatefulSet prêt.

# 4. Pour chacun des fichiers suivants dans manifestes/ :
# catalog-deployment-service.yaml, carts-deployment-service.yaml,
# orders-deployment-service.yaml et checkout-deployment-service.yaml.
# TODO : tester, appliquer avec -n tp3-boutique et attendre le Deployment prêt.

# 5. Pour manifestes/ui-deployment-service.yaml :
# TODO : tester, appliquer avec -n tp3-boutique et attendre le Deployment prêt.

# 6. Pour manifestes/ui-ingress.yaml :
# TODO : tester, appliquer avec -n tp3-boutique et afficher les ressources obtenues.

# Le HPA s'applique séparément à l'étape 5 du TP, puis après la validation finale.
# Ne pas ajouter de suppression, de création du Secret ou de Job de charge ici.
