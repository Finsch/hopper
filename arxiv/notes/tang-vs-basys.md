# Fiche comparative : Tang Nano 20K vs Basys 3

Dec 29, 2026 · @Jimmy

Comparaison de deux cartes FPGA pour le projet RISC-V (rv32-core, console de jeux, synthétiseur, Linux Computer). **Choix retenu : Tang Nano 20K.**

## En bref

|  | Sipeed Tang Nano 20K | Digilent Basys 3 |
| --- | --- | --- |
| Prix indicatif | ≈ 25 à 40 € | ≈ 140 à 170 € |
| Points forts | Prix, SDRAM, HDMI, petite taille | Tout est sur la carte, VGA simple, Vivado, documentation |
| Points faibles | Peu de boutons, HDMI plus complexe, support SystemVerilog partiel | Prix, pas de RAM externe, pas de Linux possible |
| Idéale pour | Petit budget, garder Linux possible | Débuter sans bricolage |

## Caractéristiques techniques

|  | Tang Nano 20K | Basys 3 |
| --- | --- | --- |
| FPGA | Gowin GW2AR-18 | AMD (Xilinx) Artix-7 XC7A35T |
| Logique | 20 736 LUT4 | 33 280 cellules logiques (LUT6) |
| Mémoire interne (block RAM) | 828 Kbit (≈ 100 Ko) | 1 800 Kbit (≈ 225 Ko) |
| Multiplicateurs matériels | 48 (18×18) | 90 (DSP) |
| Mémoire externe | 64 Mbit (8 Mo) de SDRAM | Aucune |
| PLL (horloges) | 2 | 5 tuiles de gestion d’horloge |
| Taille | ≈ 54 × 23 mm | Carte d’enseignement standard |

## Entrées / sorties

|  | Tang Nano 20K | Basys 3 |
| --- | --- | --- |
| Vidéo | HDMI (720p max, son possible) | VGA 12 bits |
| Boutons | 2 | 5 boutons + 16 interrupteurs |
| LED | 6 + 1 LED RGB | 16 + afficheur 7 segments à 4 chiffres |
| Liaison série avec le PC | USB-UART intégré (puce BL616) | USB-UART intégré |
| Programmation | USB-C, programmateur intégré | Micro-USB, programmateur intégré |
| Clavier | Pas de port clavier (voir plus bas) | Port USB hôte : clavier USB filaire direct (via PS/2) |
| Extensions | Broches au pas de 2,54 mm | 4 connecteurs Pmod |
| Stockage | Lecteur de carte microSD | Flash SPI |

## Logiciels

|  | Tang Nano 20K | Basys 3 |
| --- | --- | --- |
| Outil constructeur | Gowin EDA, version éducation (gratuite) | Vivado (édition gratuite) |
| Chaîne open source | Yosys + nextpnr | Possible, moins mature |
| SystemVerilog | Support partiel (prévoir `sv2v`) | Support complet |
| Documentation | Correcte (wiki Sipeed, GitHub) | Excellente, très utilisée à l’université |

## Adéquation au projet

| Projet | Tang Nano 20K | Basys 3 |
| --- | --- | --- |
| CPU RV32I + SoC de base | ✅ Largement assez | ✅ Largement assez |
| Console de jeux (Pong, Snake, Breakout) | ✅ Via HDMI, ajouter des boutons | ✅ Via VGA, rien à ajouter |
| Synthétiseur | ✅ Multiplicateurs, son par HDMI ou haut-parleur | ✅ Multiplicateurs, module Pmod audio ou PWM |
| Linux Computer | ⚠️ Juste : 8 Mo suffisent pour un Linux sans MMU, c’est limite avec MMU | ❌ Impossible sans RAM externe |

## Matériel supplémentaire à prévoir

| Besoin | Tang Nano 20K | Basys 3 |
| --- | --- | --- |
| Écran | Écran ou télé HDMI | Écran VGA (ou adaptateur VGA → HDMI) |
| Commandes de jeu | Plaque d’essai + 6 boutons (≈ 5 à 10 €), ou clavier du PC via l’UART | Clavier USB filaire, ou les boutons de la carte |
| Son | Haut-parleur (≈ 2 €), ou son par HDMI | Filtre RC sur une broche (≈ 1 €) ou module Pmod audio |
| Entrée MIDI (synthé) | Prise DIN + opto-coupleur + résistances (≈ 5 €) | Idem (≈ 5 €) |
| Fils, plaque d’essai | Oui | Facultatif |

## Points d’attention avec la Tang Nano 20K

- **Vérifier le modèle** : puce GW2AR-18, « Tang Nano 20K » (pas 9K, 4K ou 1K).
- **Prendre la version avec broches soudées**, sauf si tu as un fer à souder.
- **HDMI** demande un encodeur TMDS et une horloge 10 fois plus rapide que l’horloge pixel : un bloc de plus à concevoir.
- **SystemVerilog** : écrire du code simple et synthétisable ; convertir avec `sv2v` si l’outil le refuse.
- **Mémoire synchrone** : la block RAM répond au cycle suivant, à prévoir dans la conception du CPU monocycle.
- **Portabilité** : isoler les éléments propres à Gowin (PLL, mémoires, sérialiseur HDMI) dans de petits fichiers adaptateurs.

## Conclusion

La **Tang Nano 20K** offre le meilleur rapport prix / possibilités : elle couvre la console de jeux et le synthétiseur, et garde une porte ouverte vers Linux grâce à sa SDRAM, au prix d’un peu plus de câblage et d’un HDMI plus exigeant. La **Basys 3** est plus confortable et mieux documentée, mais quatre à cinq fois plus chère, et elle ne permet pas le Linux Computer.

Les prix varient selon le revendeur et le pays : à vérifier au moment de l’achat.



































Bon choix pour démarrer. J'ai noté la carte dans `docs/TODO.md`, dans la phase 5, avec les points à prévoir pour le portage.

## Conseils d'achat

- **Vérifie la puce** : le modèle doit être **GW2AR-18**, et la carte s'appeler bien « Tang Nano **20K** ». Les 9K, 4K et 1K sont différentes.
- **Prends la version avec les broches déjà soudées** (*with pin headers* ou *soldered*), sauf si tu as un fer à souder. Sans broches soudées, impossible de la poser sur une plaque d'essai.
- **Petits composants à ajouter**, plus tard, quand on arrivera au FPGA (inutile de les acheter maintenant) :
  - une plaque d'essai et des fils (*jumper wires*) ;
  - 6 boutons-poussoirs ;
  - un petit haut-parleur, ou une prise jack avec un filtre RC ;
  - pour le synthé : les composants de l'entrée MIDI.

## Ce que ce choix change pour le projet

**Rien pour l'instant.** Toute la phase 1 se passe en simulation, sans carte. Quelques décisions en tiendront compte plus tard :

1. **Écrire du SystemVerilog simple et « synthétisable ».** Les outils de Gowin et la chaîne open source (Yosys) gèrent moins bien SystemVerilog que Vivado. On s'en tiendra à la partie du langage bien supportée partout. Au besoin, l'outil `sv2v` convertira automatiquement notre code en Verilog classique. Verilator, très strict, nous aidera déjà à rester dans les clous.

2. **Garder le cœur indépendant de la carte.** Les éléments propres à Gowin (PLL, mémoires, sérialiseur HDMI) seront isolés dans des petits fichiers « adaptateurs ». Le CPU et le SoC resteront portables : si un jour tu passes sur une autre carte, il n'y aura que ces adaptateurs à refaire.

3. **Anticiper la mémoire synchrone.** C'est le piège déjà mentionné : la mémoire interne du FPGA répond au cycle suivant. On en tiendra compte en concevant le CPU monocycle.

4. **HDMI plutôt que VGA** pour la console. Ce sera un bloc un peu plus complexe, mais il y a beaucoup d'exemples pour cette carte, et c'est une compétence intéressante à montrer.

Pour l'instant, on revient à l'étape 2 : le modèle Python du processeur. As-tu pu lire `docs/01-rv32i-isa.md` et faire les exercices de décodage ? Si quelque chose n'est pas clair, c'est le moment de demander, car le modèle Python reprendra exactement ces règles.