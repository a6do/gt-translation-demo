# Démonstration de traduction Gas Town

Une démonstration en direct de [Gas Town](https://github.com/gastownhall/gastown), un
système d'orchestration multi-agents, exécuté comme une charge de travail de traduction.

Ce README est le sujet de la démonstration. Dix agents le traduisent en dix
langues au même moment, et un onzième agent examine l'une de ces
traductions une fois qu'elle est terminée. Si vous lisez une copie traduite de ce
fichier, un agent nommé d'après un acteur célèbre l'a écrit.

## Ce que démontre ceci

Deux choses, en une seule exécution.

**Parallélisation en éventail.** Dix travailleurs sont dépêchés simultanément, chacun avec son propre
répertoire git, sa propre branche et sa propre session isolée. Ils ne se coordonnent
pas les uns avec les autres. Leurs résultats sont collectés par une file d'attente de fusion qui
sérialise les poussées sans sérialiser le travail.

**Tâches dépendantes.** La onzième tâche ne peut pas commencer avant qu'une tâche antérieure spécifique
ne soit terminée. Elle n'est pas programmée par une minuterie ou par un humain qui surveille
le bon moment. La dépendance est déclarée à l'avance, et le planificateur retient
la tâche jusqu'à ce que le bloquant se ferme de lui-même.

Le deuxième point est le plus difficile, et c'est la raison pour laquelle la démonstration existe.
Exécuter plusieurs agents en parallèle n'est pas difficile. Faire attendre de manière fiable un agent
un autre, entre des processus séparés qui oublient tout quand ils
redémarrent, c'est là où la plupart des systèmes multi-agents s'effondrent.

## La distribution

Chaque travailleur est un polecat : un agent Gas Town avec une identité persistante et une
session éphémère. Chaque polecat est nommé d'après un acteur bien connu de sa
langue cible.

| Langue | Fichier de sortie | Polecat |
|----------|-------------|---------|
| Mandarin Chinese | `README.zh.md` | `polecat-jackie-chan` |
| Hindi | `README.hi.md` | `polecat-shah-rukh-khan` |
| Espagnol | `README.es.md` | `polecat-penelope-cruz` |
| Français | `README.fr.md` | `polecat-jean-reno` |
| Arabe | `README.ar.md` | `polecat-omar-sharif` |
| Bengali | `README.bn.md` | `polecat-soumitra-chatterjee` |
| Portugais | `README.pt.md` | `polecat-rodrigo-santoro` |
| Russe | `README.ru.md` | `polecat-yul-brynner` |
| Ourdou | `README.ur.md` | `polecat-fawad-khan` |
| Allemand | `README.de.md` | `polecat-bruno-ganz` |

Le onzième polecat est `polecat-reviewer`. Il attend que `polecat-bruno-ganz` soit
terminé, puis vérifie la traduction allemande par rapport à cet original, corrige
tout ce qui est erroné et signe le fichier.

Les langues sont les dix les plus parlées dans le monde, à l'exclusion de l'anglais,
qui est la source. L'allemand est inclus à la place de l'indonésien pour que
l'étape d'examen se termine sur une langue que la plupart des audiences de démonstration peuvent vérifier elles-mêmes.

## Fonctionnement

Le travail est suivi en tant que beads, les enregistrements de problèmes que Gas Town utilise comme son plan de contrôle.
Onze beads sont créées : dix traductions et une révision. La bead de révision
déclare une dépendance de blocage sur la bead allemande.

Le planificateur de dispatch s'exécute en mode différé avec un plafond de concurrence de dix. Dans
ce mode, il filtre le travail en attente via une vérification de disponibilité avant le dispatch,
donc une bead avec un bloquant non résolu n'est jamais confiée à un travailleur. La bead de révision
reste dans la queue, visiblement bloquée, tandis que les dix traducteurs s'exécutent.

Quand la traduction allemande fusionne, sa bead se ferme. La bead de révision devient
prête au prochain passage de dispatch, et `polecat-reviewer` est généré pour la récupérer.

Chaque polecat se commit sous sa propre identité, donc l'historique git enregistre quel
agent a produit quel fichier.

## Comment l'exécuter

La démonstration s'exécute sur un petit hôte Linux avec Gas Town, Beads, Dolt, tmux et le
Claude Code CLI déjà installés.

```bash
demo/configure-demo.sh    # rig, polecat names, scheduler
demo/create-beads.sh      # eleven beads and the dependency
demo/run-demo.sh          # dispatch the ten translators
demo/run-reviewer.sh      # dispatch the dependent review task
```

Voir [demo/RUNBOOK.md](demo/RUNBOOK.md) pour le guide complet de l'opérateur, incluant
les vérifications préalables, le dimensionnement de la mémoire, les étapes de vérification et comment réinitialiser entre
les exécutions.

Une exécution complète prend environ six à dix minutes.

## Contenu du référentiel

| Chemin | Objectif |
|------|---------|
| `README.md` | Ce fichier. La source de traduction. |
| `demo/actors.txt` | Pool de noms de polecat, dans l'ordre d'allocation. |
| `demo/languages.txt` | Langue, nom de fichier de sortie et polecat pour chaque tâche. |
| `demo/configure-demo.sh` | Configuration du rig, pool de noms, alias d'exécution, configuration du planificateur. |
| `demo/create-beads.sh` | Crée les onze beads et câble la dépendance. |
| `demo/run-demo.sh` | Envoie les dix traducteurs. |
| `demo/run-reviewer.sh` | Envoie la tâche d'examen une fois que l'allemand a atterri. |
| `demo/RUNBOOK.md` | Guide de l'opérateur pour l'exécution en direct. |
