# Mouvement et transitions de l'app

Vocabulaire repris du projet JLS_facturation (`globals.css`) et traduit en Flutter dans `app/lib/theme/motion.dart`.

## Tokens (`Motion`)

| Token | Valeur | Usage |
|---|---|---|
| `settle` | `Cubic(0.16, 1, 0.3, 1)` | courbe unique des entrées : départ vif, arrêt très doux |
| `hover` | 130 ms | survols, fonds de ligne |
| `fast` | 150 ms | chevrons, petits fondus |
| `base` | 250 ms | panneau droit, dialogues, menus |
| `slow` | 350 ms | déploiement de hauteur, sortie d'une ligne |
| `calm` | 500 ms | apparitions lentes (nouveau message) |

`Motion.of(context, durée)` renvoie `Duration.zero` quand le système demande moins de mouvement.

## Briques

- `Reveal` (`ui/reveal.dart`) : montre ou masque un bloc en déployant sa hauteur avec un fondu.
- `showMiraDialog` (`ui/mira_dialog.dart`) : toutes les boîtes de dialogue (fondu, zoom 0,96 → 1, montée de 2 %).
- `DepartureTracker` et `LeavingRow` (`ui/mail_departures.dart`) : un message archivé ou supprimé reste en « fantôme » à sa place, s'estompe et referme sa hauteur.
- `FadeSlideIn` (existant) : entrée des lignes en cascade, des sections et du fond de l'aide.

## Décisions

- **D-M1 Une seule courbe.** `settle` pour toutes les entrées ; les sorties utilisent `easeIn` (elles partent sans traîner).
- **D-M2 Fantômes plafonnés.** Pas de sortie animée au changement de dossier, de recherche, de tri ou de filtre (la signature de liste change), ni au-delà de 12 messages retirés d'un coup, ni en animations réduites : la liste se remplace alors directement.
- **D-M3 Tests intacts.** `add_account_panel` utilise un fondu (`FadeSlideIn`) et non `Reveal` : les tests existants attendent les sections présentes dès l'image suivante, et l'arbre de widgets ne doit pas changer.
- **D-M4 Migration prudente des durées.** Seules les durées d'animation égales à 130, 150 et 250 ms passent aux tokens ; les autres littéraux (timers, anti-rebond, durées propres à un geste) restent tels quels pour ne pas changer le comportement.
- **D-M5 Animations réduites.** Respectées par les briques nouvelles et par `PaneSwitcher`, menus et toasts ; les transitions de couleur au survol restent actives (pas de déplacement).
- **D-M6 Changement de dossier.** Les lignes de la nouvelle liste entrent déjà en cascade (`FadeSlideIn`) : aucun changement.
- **Vérification.** Suite Flutter complète : 1378 réussis, 16 ignorés, 1 échec (`draft_ai_controller_test`, déjà rouge sur `dev`, sans lien avec ce chantier). `./ci.sh` (Rust, normes, architecture) n'a pas tourné : à lancer sur accord.
