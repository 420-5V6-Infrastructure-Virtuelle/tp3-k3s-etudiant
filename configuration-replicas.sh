#!/usr/bin/env bash
# Commandes des points 3 et 4 du TP : configuration, réplicas et persistance.
# À utiliser avant le HPA, avec la boutique déjà déployée.
# Modifier d'abord le thème dans le fichier local configuration/ui-configmap.yaml.
# Les pauses sont fournies pour observer les résultats avant de poursuivre.
set -eu
cd -- "$(dirname -- "$0")"

# Compléter uniquement les six TODO. Conserver les pauses et la sélection du Pod fournies.
# Une fois le script complété, supprimer les deux lignes echo et exit suivantes.
echo "Squelette à compléter avant utilisation."
exit 1

# TP 3.1 — Appliquer le nouveau thème.
# Fichier : configuration/ui-configmap.yaml, sans -n.
# TODO : ajouter le dry-run serveur puis l'apply de ce ConfigMap.

# Pause fournie : observer le résultat de l'application du seul ConfigMap.
read -r -p "Actualisez la boutique et observez le thème. Entrée pour continuer. "

# TP 3.2 — Faire prendre en compte la configuration par les nouveaux Pods.
# TODO : demander le remplacement des Pods du Deployment ui dans tp3-boutique,
# puis attendre son rollout status (300s), sans modifier l'image.

# Pause fournie : vérifier le nouveau thème avant de continuer.
read -r -p "Actualisez la boutique et vérifiez le nouveau thème. Entrée pour continuer. "

# TP 3.3 — Passer à deux réplicas.
# TODO : demander deux réplicas de ui, attendre son rollout,
# puis afficher les Pods ui avec leurs IP et les EndpointSlices du Service ui.

# Pause fournie : comparer les IP des Pods aux destinations du Service.
read -r -p "Comparez les deux Pods prêts et les EndpointSlices. Entrée pour continuer. "

# TP 3.4 — Sélection fournie : choisir un seul Pod ui du namespace du TP.
# La variable contient son nom; ne pas remplacer cette sélection par une suppression globale.
pod_a_remplacer=$(kubectl get pods -n tp3-boutique -l app.kubernetes.io/name=ui -o jsonpath='{.items[0].metadata.name}')
test -n "$pod_a_remplacer"

# TODO : supprimer uniquement le Pod nommé dans la variable pod_a_remplacer,
# attendre le rollout de ui, puis afficher les Pods ui et les EndpointSlices du Service ui.

# Pause fournie : observer le remplacement avant le retour à un réplica.
read -r -p "Vérifiez les deux Pods prêts et leurs destinations. Entrée pour continuer. "

# TP 3.5 — Revenir à un réplica.
# TODO : demander un réplica de ui, attendre son rollout et afficher les Pods ui.

# Fin : aucune création/suppression de Secret, PVC, Service ou namespace.
# Aucun HPA, Job, incident ni changement d'image dans ce script.

# TP 4.1 et 4.2 — Port-forward dans un AUTRE terminal.
# Ouvrir manuellement 18081:80 vers le Service orders dans tp3-boutique.
# Garder ce terminal ouvert. Ne pas insérer ici une commande port-forward bloquante.
read -r -p "Ouvrez le port-forward dans un autre terminal. Entrée lorsqu'il est prêt. "

# TP 4.3 — Consulter les commandes et retrouver l'Order ID de l'étape 2.
# Commande fournie dans le TP : à conserver.
curl -fsS http://127.0.0.1:18081/orders
printf '\n'
read -r -p "Vérifiez votre Order ID; sinon arrêtez le script. Entrée pour poursuivre. "

# TP 4.4 et 4.5 — Remplacer uniquement PostgreSQL et attendre son remplaçant prêt.
# Pod concerné : orders-postgresql-0, dans tp3-boutique.
# TODO : ajouter la suppression de ce seul Pod, puis l'attente de sa recréation
# et de sa disponibilité. Ne pas supprimer le StatefulSet, le PVC ou le PV.

# TP 4.5 — Refaire la même lecture après remplacement.
curl -fsS http://127.0.0.1:18081/orders
printf '\n'
read -r -p "Vérifiez que le même Order ID est présent. Entrée pour terminer. "
