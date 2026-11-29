# TP3 - Modèle de rapport

**Remise : 14 décembre 2026 à 23 h 59 (heure de Montréal).**

**Retard : une pénalité de 10 % par jour de retard s’applique. Après cinq jours de retard, la note du TP est de 0.**

Nom :

Matricule :

Date des essais :

Reprenez ces rubriques dans OneNote, puis exportez le document sous `remise/rapport.pdf`. Joignez des extraits lisibles des commandes et sorties utiles. Les noms, adresses et mesures doivent provenir de votre cluster.

## 1. Déploiement

- Contexte et namespace utilisés :
- État des workers et disponibilité des métriques :
- Preuve dry-run, application et rollout de `ui` :
- Composants prêts et nœuds qui les hébergent :
- PVC et PV utilisés :
- Pourquoi un StatefulSet pour la base ?
- Quelle différence entre `Running` et un Pod prêt ?

## 2. Réseau et accès

- Schéma des composants, Services et ports :
- Accès par `boutique.blackfriday.test` et confirmation d’une commande :
- Résolution DNS et réponse HTTP de `catalog` depuis le Pod de diagnostic :
- Rôles de CoreDNS et de Flannel :
- Pourquoi ne pas utiliser la ClusterIP dans le fichier hosts du poste ?
- Rôles du sélecteur, de `port` et de `targetPort` dans le Service `ui` :

## 3. Configuration et réplicas

| Élément | Avant | Après |
|---|---|---|
| Thème dans le ConfigMap | | |
| Thème observé après application du ConfigMap seul | | |
| Thème après remplacement des Pods | | |
| Référence de l’image | | |

- Commandes et résultat visible :
- Quand les nouvelles variables sont-elles reçues ?

| Vérification | Observation et preuve |
|---|---|
| Deux Pods `ui` prêts | |
| IP des Pods et destinations du Service | |
| Pod supprimé et Pod de remplacement | |
| Retour à un seul réplica prêt | |

- Pourquoi le Pod supprimé a-t-il été remplacé ?
- Pour QA : namespace, configurations et données à prévoir, fichiers et images réutilisables :

## 4. Persistance

| Élément | Avant le remplacement | Après le remplacement |
|---|---|---|
| Nom du Pod PostgreSQL | | |
| UID du Pod PostgreSQL | | |
| Nom du PVC | | |
| Nom du PV | | |
| Même Order ID retrouvé par l’API | | |

- Commandes et sorties qui établissent vos résultats :
- Pourquoi ce test ne prouve-t-il ni une sauvegarde ni la disponibilité après perte du disque ?
- Ce qu’apporterait NFS :

## 5. Charge et HPA

| Réglage commun aux deux essais | Valeur |
|---|---|
| Image de `ui` | |
| Request CPU / limit CPU | |
| Request mémoire / limit mémoire | |
| VUS / ITERATIONS / durée | |
| Adresse et route testées | |

| Mesure | Sans HPA | Avec HPA |
|---|---|---|
| CPU au repos par Pod | | |
| `http_reqs` : total | | |
| Débit en requêtes par seconde | | |
| `http_req_duration` : `p(95)` | | |
| `http_req_failed` | | |
| Vérification HTTP 200 | | |
| CPU maximal observé pour un Pod `ui` | | |
| Nombre maximal de Pods `ui` prêts | | |

- Cible CPU du HPA, en pourcentage et en `m` :
- `TARGETS` au repos et maximum observé :
- Évolution des réplicas pendant et après la charge :
- Preuve de diminution et retour au minimum, si des Pods ont été ajoutés; sinon, explication :
- Commandes et rapports `resultats/sans-hpa.txt` et `resultats/avec-hpa.txt` :
- Analyse de la comparaison et limites du test :
- Conclusion sur la réaction de l’interface au pic de fréquentation du Black Friday :
- Si aucun Pod n’a été ajouté : vérifications qui expliquent ce résultat :

## 6. Fiche de dépannage

| Élément | Votre observation |
|---|---|
| Symptôme et test qui le reproduit | |
| Hypothèse | |
| Commande et sortie qui établissent la cause | |
| Ressource, champ et valeur corrigés | |
| Même test après correction | |
| Fichier `manifestes/incident-corrige-service.yaml` et correction reportée dans le fichier de référence | |

## 7. Réexécution et reproduction

- Script `deployer.sh` complété et prérequis dans `reproduction.md` :
- Résultat de la réexécution finale :
- Accès Web, même Order ID et mêmes PVC/PV après réexécution :
- HPA rétabli et mesure CPU visible :
- Nom du Secret et noms de ses clés, sans les valeurs :
- Instruction pour le recréer avec de nouvelles valeurs :
- Fichiers remis :
- Partie incomplète, le cas échéant, et dernière vérification :

## Vérification de la remise

- Archive nommée `MATRICULE.zip` avec mon matricule :
- Dossiers et fichiers placés selon l’arborescence de l’énoncé :
- Rapports k6 sauvegardés dans `resultats/` :
- Instructions complétées dans `remise/reproduction.md` :

## Déclaration de travail personnel

Je confirme avoir réalisé ce TP sans utiliser d’intelligence artificielle, conformément aux consignes de l’énoncé.

Nom :

Date :
