try; import KaimonSlate; catch; error("This is a Kaimon Slate notebook — running it as plain Julia needs the KaimonSlate runtime in this environment. Add it with `import Pkg; Pkg.add(\"KaimonSlate\")`, or open it in Kaimon Slate."); end; KaimonSlate.standalone!(@__MODULE__; dir=@__DIR__)

#%% md id=titre bg=aurora layout=title
@md"""
# 🦠 EPIDEMIC LAB

### Notre interface expliquée étape par étape

Simulation SEIRS · Julia

"""

#%% md id=plan bg=nebula
@md"""
## Sommaire

1. Présentation générale de l'interface
2. Les quatre états de santé et leur code couleur
3. Configuration des paramètres
4. Lancement et contrôle de la simulation
5. Lecture des résultats
6. Organisation du code de l'interface
"""

#%% md id=vue bg=midnight
@md"""
## 1 · Présentation générale de l'interface

:::: columns
::: {.column width="40%"}
![Interface numérotée](rapport/images_presentation/page_numerotee.png){width=100%}
:::
::: column
| N° | Zone | À quoi elle sert |
|:-:|---|---|
| **1** | Panneaux de réglage | choisir les paramètres |
| **2** | LANCER / PAUSE | contrôler la simulation |
| **3** | Ligne d'état | savoir où on en est |
| **4** | Cartes | compter les personnes |
| **5** | Barre de progression | voir l'avancement |
| **6** | Grille | voir chaque personne |
| **7** | Journal | suivre les événements |
| **8** | Courbes | voir l'évolution |

**Le parcours** : régler → lancer → observer.
:::
::::
"""

#%% md id=seirs bg=midnight
@md"""
## 2 · Les quatre états de santé et leur code couleur

![Cycle SEIRS](rapport/images_presentation/schema_seirs.png){width=100%}

Les **mêmes couleurs** sont utilisées dans les cartes, sur la grille et dans les courbes.
"""

#%% md id=pop bg=midnight
@md"""
## 3 · Configuration des paramètres

## 3.1 ·  🌍 la population

:::: columns
::: {.column width="26%"}
![Population](rapport/images_presentation/params_pop.png){width=100%}
:::
::: column
| Curseur | Paramètre | Signification |
|---|---|---|
| **Population** | `n_agents` | nombre de personnes au départ |
| **Infectés initiaux** | `initial_infected` | personnes déjà en état I au départ |

Ces deux valeurs fixent la **situation de départ**, avant le premier pas.

!!! note "Population de départ"
    Le modèle gère naissances et décès : l'effectif **change** au cours du temps.
:::
::::
"""

#%% md id=virus bg=midnight
@md"""
## 3.2 · 🦠 le virus

:::: columns
::: {.column width="23%"}
![Virus](rapport/images_presentation/params_virus.png){width=100%}
:::
::: column
| Curseur | Paramètre | Question à laquelle il répond |
|---|---|---|
| **Contagiosité** | `infectiousness` | Quelle chance de transmettre lors d'un contact ? |
| **Latence** | `latency_period` | Combien de temps avant d'être contagieux ? |
| **Durée infection** | `duration` | Combien de temps reste-t-on infecté ? |
| **Guérison** | `chance_recover` | Quelle chance de survivre à l'infection ? |
| **Immunité** | `immunity_duration` | Combien de temps reste-t-on protégé ? |

- Les **probabilités** vont de 0 à 1
- Les **durées** se comptent en **pas de simulation** (affichés « jours »)
:::
::::
"""

#%% md id=protection bg=midnight
@md"""
## 3.3 · 🛡️ la protection

:::: columns
::: {.column width="27%"}
![Protection](rapport/images_presentation/params_protection.png){width=100%}
:::
::: column
| Réglage | Effet dans le modèle |
|---|---|
| **Masques** | port du masque par les agents (`wearing_mask`) |
| **Vaccination** | agents vaccinés (`vaccinated`) |
| **Stratégie** | façon de calculer le risque de transmission |

### Le menu « Stratégie »
- **Classique** : seul le virus compte
- **Protégée** : les masques et les vaccins réduisent le risque

```julia
struct BasicTransmission     <: TransmissionStrategy end
struct ProtectedTransmission <: TransmissionStrategy end
```

!!! warning "Important"
    En stratégie **Classique**, les masques et la vaccination ne changent pas la probabilité de transmission.
:::
::::
"""

#%% md id=rythme bg=midnight
@md"""
## 3.4 ·  ⏱️ le rythme

:::: columns
::: {.column width="28%"}
![Rythme](rapport/images_presentation/params_rythme.png){width=100%}
:::
::: column
| Curseur | Effet |
|---|---|
| **Vitesse** | rapidité de l'animation à l'écran |
| **Durée (jours)** | nombre de pas à simuler |

- La **Vitesse** change l'affichage, **pas le résultat**
- Un « jour » est un **tick** : un pas de calcul, pas forcément un jour réel
:::
::::
"""

#%% md id=boutons bg=midnight
@md"""
## 4 · Lancement et controle de la simulation 
## 4.1 · Les boutons

:::: columns
::: {.column width="28%"}
![Boutons](rapport/images_presentation/boutons.png){width=100%}
:::
::: column
| Bouton | Action |
|---|---|
| ▶ **LANCER** | lit les réglages, crée un **nouveau modèle**, puis démarre les pas |
| ⏯ **PAUSE** | suspend la boucle ; le modèle reste en mémoire et peut reprendre |

Les réglages sont pris en compte au moment du clic sur **LANCER**.
:::
::::
"""

#%% md id=flux bg=midnight
@md"""
## 4.2 · Du clic à l'écran

![Du clic à l'affichage](rapport/images_presentation/schema_clic.png){width=100%}

Les étapes 4 et 5 sont **répétées** jusqu'à la durée choisie.

```julia
# schéma simplifié de la boucle
model = initialize_model(; reglages...)
for tick in 1:duree
    step!(model, 1)      # chaque agent exécute agent_step!
    afficher(model)      # l'écran est mis à jour
end
```
"""

#%% md id=etat bg=midnight
@md"""
## 5 · Lectures des résultats 
## 5.1 · État et progression

![Ligne d'état](rapport/images_presentation/etat.png){width=85%}

![Barre de progression](rapport/images_presentation/progression.png){width=85%}

| Élément | Ce qu'il indique |
|---|---|
| **Statut** | si la simulation tourne ou est terminée |
| **Jour x / N** | pas actuel sur le nombre total choisi |
| **Décès** | nombre de personnes retirées du modèle par décès |
| **Barre** | la même avancée, sous forme visuelle |
"""

#%% md id=compteurs bg=midnight
@md"""
## 5.2 · Les compteurs

![Compteurs](rapport/images_presentation/compteurs.png){width=100%}

La fonction `count_health_status` parcourt les agents et les classe par état.

| Carte | État | Couleur |
|---|:-:|---|
| **Sains** | S | bleu |
| **Exposés** | E | orange |
| **Infectés** | I | rouge |
| **Guéris** | R | vert |

"""

#%% md id=deces bg=midnight
@md"""
## 5.3 · Décès et immunité

![Décès et immunisés](rapport/images_presentation/indicateurs.png){width=60%}

| Carte | Ce qu'elle mesure |
|---|---|
| 💀 **Décès** | agents retirés du modèle : maladie ou vieillesse |
| 🛡️ **Immunisés** | part de la population actuellement protégée, en pourcentage |

Un agent guéri n'est immunisé **que temporairement** : après la durée d'immunité, il redevient sain.
"""

#%% md id=grille bg=midnight
@md"""
## 5.4 · La grille

:::: columns
::: {.column width="46%"}
![Grille](rapport/images_presentation/grille.png){width=92%}
:::
::: column
**Un point = une personne.** Sa couleur = son état.

🔵 sain · 🟠 exposé · 🔴 infecté · 🟢 guéri

::: incremental
- **Bords périodiques** : sortir à droite, c'est revenir à gauche
- **Déplacement** : marche aléatoire d'une case à l'autre
- **Contact** : la transmission se fait entre agents sur la **même case**
:::
:::
::::
"""

#%% md id=journal bg=midnight
@md"""
## 5.5 · Le  journal

:::: columns
::: {.column width="40%"}
![Journal](rapport/images_presentation/journal.png){width=100%}
:::
::: column
Le journal est un **fil d'événements datés** : il raconte la simulation avec des phrases.

- chaque ligne commence par le **jour** de l'événement
- les messages les plus **récents** sont en haut
- il signale les moments importants : départ, alerte, décès…

!!! note "Complément des chiffres"
    Les cartes montrent **l'état actuel**, le journal garde **la mémoire** de ce qui s'est passé.
:::
::::
"""

#%% md id=courbes bg=midnight
@md"""
## 5.6 ·Les courbes

![Courbes](rapport/images_presentation/courbes.png){width=80%}

- **Axe horizontal** : le temps (jours) · **axe vertical** : le nombre de personnes
- **Une courbe par état**, avec les mêmes couleurs que la grille
- À chaque pas, les effectifs sont **enregistrés** puis ajoutés aux courbes
"""

#%% md id=archi bg=midnight
@md"""
## 6 · Organisation du code de l'interface

| Fichier dans `src/interface/` | Rôle |
|---|---|
| `interface_web.jl` | la page web : commandes et affichage |
| `visualisation.jl` | graphiques |
| `style.css` | couleurs et mise en page |
"""

#%% md id=recap bg=nebula
@md"""
## Conclusion : bilan et perspectives

:::: columns
::: column
### ✅ Bilan
- Interface interactive
- Paramètres configurables
- Suivi en temps réel
- Visualisation des résultats
:::
::: column
### 🔧 Améliorations
- Corriger les bords de la grille
- Déplacer la légende
- Adapter l'affichage aux écrans
- Fluidifier la simulation
:::
::: column
### 🚀 Perspectives
- Comparer plusieurs scénarios
- Exporter les résultats
- Ajouter des indicateurs
- Sauvegarder les simulations
:::
::::

**Epidemic Lab constitue une première version fonctionnelle d'un simulateur épidémique interactif. Le projet permet déjà de configurer une population, de suivre la propagation d'une maladie et d'observer son évolution grâce à une interface dédiée. Les prochaines améliorations viseront à rendre l'outil plus ergonomique, plus robuste et plus complet, tout en renforçant les possibilités d'analyse et de comparaison des scénarios.**
"""


# ╔═╡ Slate.config · per-notebook settings (Settings panel)
#   docid = 9fd58eff-3012-4c12-a561-b3970c3d8e36
#   format = 2
# ╚═╡
