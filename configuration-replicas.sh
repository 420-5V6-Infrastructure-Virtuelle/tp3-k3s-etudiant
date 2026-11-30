#!/usr/bin/env bash
# Commandes du point 4 du TP : vérifier la persistance après remplacement de PostgreSQL.
# À utiliser avant le HPA, avec la boutique déjà déployée.
set -eu
cd -- "$(dirname -- "$0")"

# Compléter uniquement le TODO de remplacement de PostgreSQL.
# Une fois ce bloc complété, supprimer les deux lignes echo et exit suivantes.
echo "Squelette à compléter avant utilisation."
exit 1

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
