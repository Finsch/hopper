Voici le plan, en français.

## Phase 1 : le processeur de référence (monocycle)

| Étape | Contenu | Statut |
|---|---|---|
| **00 — Outils** | WSL2, Verilator, cocotb, GCC RISC-V, vérifications `sanity/` | ✅ |
| **01 — Le jeu d'instructions sur papier** | Les 32 registres, les 6 formats d'instructions (R, I, S, B, U, J), les ~40 instructions RV32I, décoder `sum.dump` bit par bit | **← prochaine** |
| **02 — Le modèle Python** | Mémoire, registres, décodeur, boucle *lire → décoder → exécuter*, tests pytest. Objectif : `sum.bin` donne a0 = 55 | |
| **03 — Tests officiels + CI** | La suite officielle `riscv-tests`, et GitHub qui lance les tests à chaque push | |
| **04 — L'ALU** | Premier vrai circuit en SystemVerilog (la calculatrice), testé avec cocotb contre le modèle Python | |
| **05 — Le banc de registres** | Les 32 registres en SystemVerilog | |
| **06 — Le décodeur** | Lit une instruction et produit les signaux de commande et la constante (l'« immédiat ») | |
| **07 — Le CPU monocycle** | On assemble tout : PC, lecture des instructions, accès mémoire, sauts | |
| **08 — De vrais programmes sur le circuit** | `sum.bin` sur le CPU, comparaison instruction par instruction avec le modèle Python, tests officiels | |
| **09 — Exceptions et interruptions** | Registres CSR, mode machine, `ecall`, `mret`, compteurs de cycles | |

## Phases suivantes

| Phase | Contenu |
|---|---|
| **2 — Pipeline** | 5 étages (chaîne de montage), gestion des dépendances entre instructions |
| **3 — Optimisation** | Prédiction de branchements, compteurs de performance, multiplication (RV32M) |
| **4 — SoC** | Bus, RAM/ROM, UART, timer, GPIO, contrôleur d'interruptions, programmes C avec `printf` |
| **5 — FPGA** | Synthèse, analyse du timing, passage sur une vraie carte → **rv32-core v1.0** |

Puis les trois machines : **Audio Machine**, **Game Console**, **Linux Computer**.

La liste complète, avec les cases à cocher, est dans `docs/TODO.md`.