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
# TODO : ajouter le dry-run serveur, l'apply et la vérification du pvc
# Inscrivez les 3 commandes demandées dans ce points
# Tester le manifeste pour détecter les erreurs sans créer les ressources.
#kubectl ...

# Appliquer le manifeste.
#kubectl ...

# Attendre que PostgreSQL soit prêt.
kubectl rollout status statefulset/orders-postgresql -n tp3-boutique --timeout=300s


# Vérifier que le PVC affiche Bound dans la colonne STATUS.
#kubectl ...


# TP 1.4 — Déployer le backend, un composant à la fois.
# TODO : inscrire les 19 commandes demandées : 4 pour catalog,
# puis 5 pour chacun des composants carts, orders et checkout.

# Composant : catalog
# ConfigMap : configuration/catalog-configmap.yaml
# Tester le manifeste du ConfigMap avec un dry-run serveur.
#kubectl ...

# Appliquer le manifeste du ConfigMap.
#kubectl ...

# Tester le manifeste Deployment/Service avec un dry-run serveur.
#kubectl ...

# Appliquer le manifeste Deployment/Service.
#kubectl ...

# Attendre que les Pods du Deployment soient prêts (commande fournie).
kubectl rollout status deployment/catalog -n tp3-boutique --timeout=300s


# Composant : carts
# ConfigMap : configuration/carts-configmap.yaml
# Tester le manifeste du ConfigMap avec un dry-run serveur.
#kubectl ...

# Appliquer le manifeste du ConfigMap.
#kubectl ...

# Tester le manifeste Deployment/Service avec un dry-run serveur.
#kubectl ...

# Appliquer le manifeste Deployment/Service.
#kubectl ...

# Attendre que les Pods du Deployment soient prêts.
#kubectl ...


# Composant : orders
# ConfigMap : configuration/orders-configmap.yaml.
# Deployment/Service : manifestes/orders-deployment-service.yaml.

# Tester le manifeste du ConfigMap avec un dry-run serveur.
#kubectl ...

# Appliquer le manifeste du ConfigMap.
#kubectl ...

# Tester le manifeste Deployment/Service avec un dry-run serveur.
#kubectl ...

# Appliquer le manifeste Deployment/Service.
#kubectl ...

# Attendre que les Pods du Deployment soient prêts.
#kubectl ...


# Composant : checkout
# ConfigMap : configuration/checkout-configmap.yaml.
# Deployment/Service : manifestes/checkout-deployment-service.yaml.

# Tester le manifeste du ConfigMap avec un dry-run serveur.
#kubectl ...

# Appliquer le manifeste du ConfigMap.
#kubectl ...

# Tester le manifeste Deployment/Service avec un dry-run serveur.
#kubectl ...

# Appliquer le manifeste Deployment/Service.
#kubectl ...

# Attendre que les Pods du Deployment soient prêts.
#kubectl ...


# TP 1.5 — Déployer l’interface.
# TODO : inscrire les 5 commandes demandées.

# Composant : ui
# ConfigMap : configuration/ui-configmap.yaml.
# Deployment/Service : manifestes/ui-deployment-service.yaml.

# Tester le manifeste du ConfigMap avec un dry-run serveur.
#kubectl ...

# Appliquer le manifeste du ConfigMap.
#kubectl ...

# Tester le manifeste Deployment/Service avec un dry-run serveur.
#kubectl ...

# Appliquer le manifeste Deployment/Service.
#kubectl ...

# Attendre que les Pods du Deployment soient prêts.
#kubectl ...


# TP 2.2 — Déployer l’Ingress rédigé au point 2.1.
# Fichier : manifestes/ui-ingress.yaml, avec -n tp3-boutique.
# TODO : inscrire les 3 commandes demandées.

# Tester le manifeste Ingress avec un dry-run serveur.
#kubectl ...

# Appliquer le manifeste Ingress.
#kubectl ...

# Vérifier que l’Ingress boutique indique le nom du site et le Service attendus.
#kubectl ...

# TP 2.4 — Afficher le bilan du script.
# TODO : inscrire 1 commande dans tp3-boutique.

# Afficher les Deployments, StatefulSets, Pods, Services, Ingress et PVC.
#kubectl ...

# TP 3.1 — Appliquer le nouveau thème.
# Fichier : configuration/ui-configmap.yaml, sans -n.
# TODO : inscrire les 2 commandes demandées.

# Tester le manifeste du ConfigMap avec un dry-run serveur.
#kubectl ...

# Appliquer le manifeste du ConfigMap.
#kubectl ...

# Pause fournie : observer le résultat avant de poursuivre.
read -r -p "Actualisez la boutique et observez le thème. Entrée pour continuer. "


# TP 3.2 — Faire prendre en compte la nouvelle configuration.
# Deployment : ui, dans le namespace tp3-boutique.
# TODO : inscrire 1 commande; la commande d’attente est fournie.

# Redémarrer les Pods du Deployment sans modifier l’image.
#kubectl ...

# Attendre que les Pods du Deployment soient prêts (commande fournie).
kubectl rollout status deployment/ui -n tp3-boutique --timeout=300s


# Pause fournie : observer le résultat avant de poursuivre.
read -r -p "Actualisez la boutique et vérifiez le nouveau thème. Entrée pour continuer. "


# TP 3.3 — Passer à deux réplicas.
# Deployment : ui, dans le namespace tp3-boutique.
# TODO : inscrire les 3 commandes demandées; la commande d’attente est fournie.

# Demander deux réplicas pour le Deployment ui.
#kubectl ...

# Attendre que les Pods du Deployment soient prêts (commande fournie).
kubectl rollout status deployment/ui -n tp3-boutique --timeout=300s


# Afficher les Pods ui avec leurs adresses IP.
#kubectl ...

# Afficher les EndpointSlices du Service ui.
#kubectl ...

# Pause fournie : observer le résultat avant de poursuivre.
read -r -p "Comparez les deux Pods prêts et les EndpointSlices. Entrée pour continuer. "


# TP 3.4 — Remplacer un seul Pod ui.
# TODO : inscrire les 4 commandes demandées.
# La saisie du nom et la commande d’attente sont fournies; conservez-les.

# Afficher les Pods ui du namespace tp3-boutique.
#kubectl ...

# Saisie fournie : choisir un nom dans la liste affichée juste au-dessus.
# La variable pod_ui conserve ce nom uniquement pour cette exécution.
read -r -p "Copiez le nom d’un seul Pod ui à supprimer, puis appuyez sur Entrée : " pod_ui
if [ -z "$pod_ui" ]; then
  printf 'Aucun nom saisi : arrêt sans supprimer de Pod.\n' >&2
  exit 1
fi
# Vérification fournie : refuser une option ou le nom d’un autre composant.
if [ "$pod_ui" = "${pod_ui#ui-}" ]; then
  printf 'Choisissez un nom de Pod ui dans la liste affichée.\n' >&2
  exit 1
fi

# Supprimer uniquement le Pod dont le nom est conservé dans "$pod_ui".
# Garder les guillemets autour de la variable dans votre commande.
#kubectl ...


# Attendre que les Pods du Deployment soient prêts (commande fournie).
kubectl rollout status deployment/ui -n tp3-boutique --timeout=300s


# Afficher les Pods ui avec leurs adresses IP après le remplacement.
#kubectl ...

# Afficher les EndpointSlices du Service ui après le remplacement.
#kubectl ...

# Pause fournie : observer le résultat avant de poursuivre.
read -r -p "Vérifiez les deux Pods prêts et leurs destinations. Entrée pour continuer. "


# TP 3.5 — Revenir à un réplica.
# Deployment : ui, dans le namespace tp3-boutique.
# TODO : inscrire les 2 commandes demandées; la commande d’attente est fournie.

# Demander un réplica pour le Deployment ui.
#kubectl ...

# Attendre que les Pods du Deployment soient prêts (commande fournie).
kubectl rollout status deployment/ui -n tp3-boutique --timeout=300s


# Afficher les Pods ui avec leurs adresses IP.
#kubectl ...