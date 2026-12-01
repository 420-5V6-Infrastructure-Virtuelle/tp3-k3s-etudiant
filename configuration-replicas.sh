#!/usr/bin/env bash
# Exécuter depuis le dossier du projet : bash configuration-replicas.sh
# Réaliser les manipulations manuellement; lancer ce script une fois les points 4 et 5 terminés.
# Les numéros ci-dessous correspondent aux points 4 et 5 du TP.
# Compléter les cinq TODO avec les dix-sept commandes demandées.
# Conserver les commandes fournies, sauf les deux lignes à supprimer indiquées plus bas.
set -eu

# Commande fournie : travailler dans le dossier du script.
cd -- "$(dirname -- "$0")"

# Ci-dessous, echo affiche le message et exit 1 arrête immédiatement le script.
# Supprimer ces deux lignes après avoir complété les TODO.
echo "Squelette à compléter avant utilisation."
exit 1


# TP 4.1 — Lancer le port-forward dans un autre terminal.
# Garder ce terminal ouvert pendant le test; ne pas lancer le port-forward ici.

# TP 4.2 — Attendre que l’accès au Service orders soit prêt (code fourni).
port_forward_pret=0
for tentative in {1..30}; do
  if curl -fsS --connect-timeout 1 --max-time 2 http://127.0.0.1:18081/orders >/dev/null 2>&1; then
    port_forward_pret=1
    break
  fi
  sleep 1
done
if [ "$port_forward_pret" -ne 1 ]; then
  printf 'Le Service orders ne répond pas. Vérifiez le port-forward dans l’autre terminal.\n' >&2
  exit 1
fi


# TP 4.3 — Consulter les commandes et retrouver l’Order ID conservé à l’étape 2.
# Aucune commande à ajouter : la lecture et la pause sont fournies.
curl -fsS http://127.0.0.1:18081/orders
printf '\n'
read -r -p "Vérifiez votre Order ID; sinon arrêtez le script. Entrée pour poursuivre. "


# TP 4.4 — Supprimer uniquement le Pod PostgreSQL.
# TODO : inscrire 1 commande.
# Pod concerné : orders-postgresql-0.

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
read -r -p "Vérifiez que le même Order ID est présent. Entrée pour passer aux tests de charge du point 5. "

# Après le test, arrêter le port-forward avec Ctrl+C dans son terminal.

# TP 5.1 — Vérifier la préparation de la charge.
# Créer manuellement le ConfigMap au point 5.2 du TP avant de lancer le script.
# Vérification fournie : sa création ne doit pas être répétée ici.
kubectl get configmap charge-ui-script -n tp3-boutique >/dev/null
# Aucune commande à ajouter dans ce bloc : les vérifications sont fournies.

# Vérifier que le ConfigMap charge-ui-script contient la clé test.js.
kubectl describe configmap charge-ui-script -n tp3-boutique

# Dossier fourni pour conserver les journaux des deux essais.
mkdir -p resultats


# TP 5.2 — Réaliser le premier essai sans HPA.
# TODO : inscrire les 6 commandes demandées; la suppression du HPA et l’attente du Job sont fournies.
# Garder les mêmes fichiers de charge et ressources pendant les deux essais.

# Retirer le HPA ui s’il existe déjà pour préparer l’essai sans autoscaling (commande fournie).
kubectl delete hpa ui -n tp3-boutique --ignore-not-found

# Demander un seul réplica pour le Deployment ui.
#kubectl ...

# Vérifier que les Pods sont prêts.
#kubectl ...

# Pause fournie : relever le CPU au repos et préparer l’observation dans un autre terminal.
read -r -p "Relevez le CPU au repos et préparez le suivi des ressources dans un autre terminal. Entrée pour lancer le premier essai. "

# Tester le manifeste charge/charge-ui-job.yaml sans créer le Job.
#kubectl ...

# Appliquer le manifeste du Job charge-ui.
#kubectl ...

# Attendre que le Job charge-ui soit terminé avec succès (commande fournie).
kubectl wait --for=condition=complete job/charge-ui -n tp3-boutique --timeout=300s

# Sauvegarder les journaux complets du Job dans resultats/sans-hpa.txt.
#kubectl ...

# Supprimer uniquement le Job charge-ui terminé avant le deuxième essai.
#kubectl ...


# TP 5.3 — Déployer le HPA rédigé dans manifestes/ui-hpa.yaml.
# TODO : inscrire les 3 commandes demandées.

# Tester le manifeste du HPA sans modifier le cluster.
#kubectl ...

# Appliquer le manifeste du HPA.
#kubectl ...

# Afficher le HPA ui et vérifier ses paramètres.
#kubectl ...


# TP 5.4 — Réaliser le deuxième essai avec HPA.
# TODO : inscrire les 5 commandes demandées; l’attente du Job est fournie.

# Afficher les Pods ui et vérifier qu’un seul réplica est prêt avant la charge.
#kubectl ...

# Afficher le HPA ui et vérifier qu’une mesure CPU est disponible.
#kubectl ...

# Pause fournie : vérifier le CPU au repos et lancer le suivi HPA dans l’autre terminal.
# Ne pas placer une commande de suivi continu (-w) dans ce script.
read -r -p "Attendez un Pod prêt, un CPU au repos et une mesure HPA connue. Lancez le suivi HPA dans l’autre terminal. Entrée pour démarrer le deuxième essai. "

# Appliquer le même manifeste charge/charge-ui-job.yaml pour recréer le Job.
#kubectl ...

# Attendre que le Job charge-ui soit terminé avec succès (commande fournie).
kubectl wait --for=condition=complete job/charge-ui -n tp3-boutique --timeout=300s

# Sauvegarder les journaux complets du Job dans resultats/avec-hpa.txt.
#kubectl ...

# Supprimer uniquement le Job charge-ui terminé.
#kubectl ...

# Pause fournie : comparer les essais et observer la diminution des réplicas.
read -r -p "Comparez les deux journaux et observez le retour vers le minimum du HPA. Entrée pour terminer. "
