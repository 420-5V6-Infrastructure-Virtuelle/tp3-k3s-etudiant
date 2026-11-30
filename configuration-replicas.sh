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


# TP 4.1 — Ouvrir l’accès au Service orders en arrière-plan (code fourni).
# La sortie est conservée dans un fichier temporaire pendant l’exécution.
journal_port_forward=$(mktemp "${TMPDIR:-/tmp}/tp3-port-forward.XXXXXX")
pid_port_forward=""

# Arrêter uniquement le port-forward lancé par ce script, même en cas d’erreur.
arreter_port_forward() {
  if [ -n "$pid_port_forward" ]; then
    kill "$pid_port_forward" 2>/dev/null || true
    wait "$pid_port_forward" 2>/dev/null || true
  fi
  rm -f -- "$journal_port_forward"
}
trap arreter_port_forward EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

kubectl port-forward -n tp3-boutique service/orders 18081:80 > "$journal_port_forward" 2>&1 &
pid_port_forward=$!

# TP 4.2 — Attendre que l’accès soit prêt avant la lecture des commandes (code fourni).
# Vérifier le démarrage de notre port-forward et une réponse HTTP réussie.
port_forward_pret=0
for tentative in {1..30}; do
  if ! kill -0 "$pid_port_forward" 2>/dev/null; then
    printf 'Le port-forward a échoué. Vérifiez notamment que le port 18081 est libre.\n' >&2
    cat "$journal_port_forward" >&2
    exit 1
  fi
  if grep -q 'Forwarding from 127.0.0.1:18081' "$journal_port_forward" &&
     curl -fsS --connect-timeout 1 --max-time 2 http://127.0.0.1:18081/orders >/dev/null 2>&1; then
    port_forward_pret=1
    break
  fi
  sleep 1
done
if [ "$port_forward_pret" -ne 1 ]; then
  printf 'Le Service orders ne répond pas après les tentatives de connexion.\n' >&2
  cat "$journal_port_forward" >&2
  exit 1
fi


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
curl -fsS --retry 5 --retry-connrefused --retry-delay 1 --connect-timeout 2 --max-time 5 http://127.0.0.1:18081/orders
printf '\n'

# Pause fournie : comparer avec l’Order ID relevé avant le remplacement.
read -r -p "Vérifiez que le même Order ID est présent. Entrée pour terminer. "

# L’arrêt du port-forward est automatique à la fin du script grâce au trap EXIT.
