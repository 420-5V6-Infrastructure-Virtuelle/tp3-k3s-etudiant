#!/usr/bin/env bash
# Exécuter depuis le dossier du projet : bash configuration-replicas.sh
# Les numéros ci-dessous correspondent au point 4 du TP.
# Compléter uniquement les deux TODO avec les trois commandes demandées.
# Conserver les commandes fournies, sauf les deux lignes à supprimer indiquées plus bas.
set -eu

# Commande fournie : travailler dans le dossier du script.
cd -- "$(dirname -- "$0")"

# Ci-dessous, echo affiche le message et exit 1 arrête immédiatement le script.
# Supprimer ces deux lignes après avoir complété les TODO.
echo "Squelette à compléter avant utilisation."
exit 1


# TP 4.1 — Préparer l’accès au Service orders.
# Aucune commande à ajouter ici : lancer le port-forward 18081:80 dans un autre terminal.
# Le Service orders se trouve dans tp3-boutique.
# Ne pas inscrire cette commande dans le script : elle bloquerait la suite.


# TP 4.2 — Garder le terminal du port-forward ouvert.
# Pause fournie : confirmer que cet accès est prêt avant de poursuivre.
read -r -p "Ouvrez le port-forward dans un autre terminal. Entrée lorsqu'il est prêt. "


# TP 4.3 — Consulter les commandes et retrouver l’Order ID conservé à l’étape 2.
# Aucune commande à ajouter : la lecture et la pause sont fournies.
curl -fsS http://127.0.0.1:18081/orders
printf '\n'
read -r -p "Vérifiez votre Order ID; sinon arrêtez le script. Entrée pour poursuivre. "


# TP 4.4 — Supprimer uniquement le Pod PostgreSQL.
# TODO : inscrire 1 commande.
# Pod concerné : orders-postgresql-0, dans tp3-boutique.
# Conserver le StatefulSet, le PVC et le PV.

# Supprimer uniquement ce Pod et attendre la fin de sa suppression.
#kubectl ...


# TP 4.5 — Vérifier le remplacement du Pod et la conservation de la commande.
# TODO : inscrire les 2 commandes demandées; la lecture curl est fournie.

# Attendre que le Pod orders-postgresql-0 soit recréé.
#kubectl ...

# Vérifier que le Pod de remplacement est prêt avant de poursuivre.
#kubectl ...

# Relire les commandes enregistrées après le remplacement du Pod.
curl -fsS http://127.0.0.1:18081/orders
printf '\n'

# Pause fournie : comparer avec l’Order ID relevé avant le remplacement.
read -r -p "Vérifiez que le même Order ID est présent. Entrée pour terminer. "
