## La question de base : comment donner un programme à un processeur ?

Un processeur ne comprend **que des nombres**. Chaque instruction est un nombre de 32 bits rangé en mémoire. Par exemple, `00a00513` veut dire « mets 10 dans le registre a0 ».

Écrire un programme directement en nombres, c'est possible, mais c'est horrible. Nous, on veut écrire :

```c
s = s + i;
```

Il faut donc un **traducteur** : du C (lisible par un humain) vers des nombres (lisibles par le processeur). C'est le rôle de la **chaîne de compilation** (*toolchain*) RISC-V.

---

## La distinction clé : compiler ≠ lier

Comme pour simuler/tester, il y a deux métiers différents.

**Compiler**, c'est **traduire** un fichier, tout seul, dans la langue du processeur. Le compilateur travaille sur `sum.c` sans savoir ce qu'il y a dans les autres fichiers ni où le programme sera rangé en mémoire.

**Lier** (*linker*, en français « édition de liens »), c'est **assembler les morceaux et leur donner une adresse**. L'éditeur de liens prend tous les fichiers traduits, les met bout à bout dans la mémoire, et complète les trous : « `main` est à l'adresse 0x38, donc le saut vers `main` va à 0x38 ».

**L'analogie :** des auteurs écrivent chacun un chapitre d'un livre. Dans leur texte, ils mettent « voir chapitre 3, page ?? », parce qu'ils ne connaissent pas la mise en page finale. L'**éditeur** (le *linker*) rassemble les chapitres, numérote les pages et remplace tous les « ?? » par les bons numéros.

| | Fait quoi | Outil |
|---|---|---|
| **Compilateur** | C → assembleur (texte) | `gcc` (partie `cc1`) |
| **Assembleur** | assembleur → code machine, avec des trous | `as` |
| **Éditeur de liens** | colle les morceaux, fixe les adresses, remplit les trous | `ld` |

`riscv64-unknown-elf-gcc` est le **chef d'orchestre** : en une seule commande, il appelle les trois à la suite.

---

## Le compilateur croisé

Le `gcc` normal de ton PC fabrique du code **x86** (pour ton processeur Intel ou AMD). Ce code ne voudrait rien dire pour un processeur RISC-V : ce sont deux langues différentes.

On a donc besoin d'un compilateur **croisé** (*cross-compiler*) :
- il **tourne** sur ton PC (x86) : c'est l'**hôte** (*host*) ;
- il **fabrique** du code RISC-V : c'est la **cible** (*target*).

C'est comme un traducteur qui vit en France mais écrit en japonais.

Son nom se décode en trois morceaux :

```
riscv64 - unknown - elf - gcc
   │         │       │
   │         │       └─ pas de système d'exploitation ; résultat au format ELF
   │         └───────── pas de fabricant particulier
   └─────────────────── processeur cible : RISC-V (64 bits, mais sait aussi faire du 32 bits)
```

Les options `-march=rv32i -mabi=ilp32` lui disent : « fais du RISC-V **32 bits**, uniquement avec les instructions de base ». Exactement ce que notre processeur saura faire.

---

## Les 4 étapes, une par une

```
sum.c  ──[1. préprocesseur]──► sum.i ──[2. compilateur]──► sum.s ──[3. assembleur]──► sum.o ─┐
                                                                                             ├─[4. linker]──► sum.elf
start.S ─────────────────── mêmes étapes ──────────────────────────────────────────► start.o ─┘
```

### 1. Le préprocesseur : le copier-coller

Il traite les lignes qui commencent par `#` : il remplace `#include "x.h"` par le contenu du fichier, et `#define N 10` par 10 partout. C'est du texte vers du texte, rien de plus.

### 2. Le compilateur : le C devient de l'assembleur

C'est la partie intelligente. Il comprend ton C et choisit les instructions RISC-V qui font la même chose :

```c
for (int i = 1; i <= n; i++)  s += i;
```

devient

```asm
.L3:  add   a0, a0, a5      # s += i
      addi  a5, a5, 1       # i++
      bne   a5, a4, .L3     # recommence si i != n+1
```

L'**assembleur** est encore du texte, mais chaque ligne correspond à **une instruction** du processeur. On peut le voir soi-même :

```bash
riscv64-unknown-elf-gcc -march=rv32i -mabi=ilp32 -O1 -S sum.c -o -
```

### 3. L'assembleur : le texte devient des nombres

`as` traduit chaque ligne en son nombre de 32 bits : `add a0, a0, a5` → `00f50533`. C'est une traduction presque mot à mot.

Le résultat, `sum.o`, est un **fichier objet**. Il contient du vrai code machine, mais avec des **trous** : `start.S` fait `call main`, et `start.o` ne sait pas encore où se trouve `main` (c'est dans un autre fichier).

### 4. L'éditeur de liens : on assemble le puzzle

`ld` prend `start.o` et `sum.o` et :
- les **place en mémoire**. L'option `-Ttext=0` dit « commence à l'adresse 0 », parce que c'est là que notre processeur lira sa première instruction après le démarrage ;
- **remplit les trous** : « `main` est en 0x38, donc le `call main` de `start` saute vers 0x38 ».

Le résultat est `sum.elf`, le programme final.

---

## Pourquoi `start.S` ? Personne ne prépare le terrain

Sur ton PC, quand tu lances un programme, **Windows ou Linux** a déjà tout préparé avant ton `main()` : la mémoire, la pile, les arguments…

Notre processeur n'a **pas de système d'exploitation**. Après le démarrage, il lit l'adresse 0, et c'est tout. Si on y mettait directement `main`, ça planterait, parce que le C a besoin d'une **pile** (*stack*) pour ranger ses variables et ses adresses de retour.

D'où les trois lignes de `start.S` :

```asm
_start:
    li   sp, 0x00010000   # 1. installe la pile en haut de la mémoire
    call main             # 2. lance le C
1:  j    1b               # 3. main a fini : tourne en rond pour toujours
```

C'est le tout premier code que le processeur exécutera. On l'appelle le **code de démarrage** (*startup code*). Les options `-nostdlib -ffreestanding` disent justement à GCC : « n'ajoute pas ton propre code de démarrage ni ta bibliothèque C, il n'y a pas de système d'exploitation, je m'occupe de tout ».

---

## Après la compilation : les deux outils d'inspection

`sum.elf` est un fichier **avec une étiquette** : il contient le code, mais aussi des informations (le nom des fonctions, à quelle adresse charger chaque partie…). Deux outils l'exploitent :

| Outil | Fait quoi | Produit |
|---|---|---|
| `objdump -d` | **Lit** le code machine et le retraduit en assembleur lisible, avec les adresses | `sum.dump` : pour **nous**, les humains |
| `objcopy -O binary` | **Enlève l'étiquette** : garde uniquement les octets bruts, dans l'ordre | `sum.bin` : pour **le processeur** |

`sum.bin` est exactement ce qu'on mettra dans la mémoire de notre processeur : l'octet 0 du fichier va à l'adresse 0, l'octet 1 à l'adresse 1, etc.

**Petit piège :** dans `sum.bin`, la première instruction `00010137` est rangée `37 01 01 00`, à l'envers. RISC-V range **le petit octet en premier** : c'est le **little-endian**. Notre processeur devra relire les octets dans le bon ordre.

---

## Ce qui se passe quand tu tapes `make`

```
1. riscv64-unknown-elf-gcc ... -o sum.elf start.S sum.c
   → préprocesse start.S et sum.c
   → compile sum.c en assembleur
   → assemble les deux en start.o et sum.o
   → lie le tout à partir de l'adresse 0 → sum.elf

2. riscv64-unknown-elf-objcopy -O binary sum.elf sum.bin
   → enlève l'étiquette → les octets bruts, prêts pour la mémoire

3. riscv64-unknown-elf-objdump -d sum.elf > sum.dump
   → retraduit en texte lisible, pour qu'on puisse vérifier
```

---

## Résumé

- **Le processeur ne comprend que des nombres**, il faut donc traduire le C.
- **`gcc`** est un compilateur **croisé** : il tourne sur ton PC et fabrique du code RISC-V.
- La traduction se fait en **4 étapes** : préprocesseur → compilateur (C → assembleur) → assembleur (texte → nombres) → éditeur de liens (morceaux → programme complet, avec les adresses).
- **`start.S`** remplace le système d'exploitation : il prépare la pile et lance `main`.
- **`objdump`** nous montre le résultat ; **`objcopy`** produit `sum.bin`, les octets qu'on mettra dans la mémoire du processeur.

## Comment ça s'emboîte avec Verilator et cocotb

```
   GCC RISC-V                              Verilator + cocotb
sum.c ──► sum.bin ──── chargé dans la ────► mémoire du CPU simulé
                        mémoire par            │
                        cocotb                 ▼
                                         le CPU exécute
                                               │
                                               ▼
                                    cocotb vérifie : a0 == 55 ?
```

**GCC fabrique le programme, Verilator fait tourner le processeur, cocotb vérifie le résultat.** Aujourd'hui, chacun a été testé séparément dans `sanity/`. Quand le processeur existera, les trois travailleront ensemble.



































prompt : si je comprend bien, gcc riscv compile et link le programme (C) de test, cocotb utilise ce programme pour fournir les i/o au hw simulé par verilator



Presque. Il y a une nuance importante sur le rôle du programme.

**Ce qui est juste :**
- **GCC RISC-V** compile et lie le programme C. Le résultat est `sum.bin`.
- **Verilator** simule le matériel (le processeur).
- **cocotb** pilote la simulation depuis Python.

**La nuance :** le programme n'est pas les entrées-sorties que cocotb envoie au circuit. **C'est le processeur lui-même qui va chercher et exécuter le programme.** cocotb ne fait que l'installer, lancer le processeur, puis vérifier le résultat à la fin.

Concrètement, pour un test de programme sur le CPU, il y aura trois phases :

```
1. Préparer   cocotb met sum.bin dans la mémoire simulée,
              démarre l'horloge et fait un reset.

2. Laisser    Le CPU tourne seul : il lit l'instruction à l'adresse PC,
   tourner    l'exécute, passe à la suivante…
              cocotb ne fait qu'attendre (await) et surveiller,
              par exemple « le PC est-il bloqué sur 0x0C ? ».

3. Vérifier   cocotb lit l'état du CPU : registre a0 == 55 ?
              → PASS ou FAIL.
```

Les vraies entrées du circuit, ce sont l'horloge et le reset. Le programme, lui, est **dans la mémoire**, comme sur un vrai ordinateur.

**Une précision en plus : tous les tests n'utilisent pas GCC.** Il y aura deux sortes de tests :

| Type de test | Exemple | Programme GCC ? | Ce que fait cocotb |
|---|---|---|---|
| **Test unitaire** : une seule pièce | l'ALU, les registres, le décodeur | ❌ non | Il fournit lui-même les entrées (« a = 5, b = 3, opération = addition ») et vérifie la sortie (8). Là, c'est bien cocotb qui fait les entrées-sorties. |
| **Test de système** : le CPU entier | exécuter `sum.bin` | ✅ oui | Il charge le programme, laisse le CPU tourner, puis vérifie l'état final. |

Plus tard, on ajoutera une troisième pièce : le **modèle Python** de l'étape 2. Au lieu de vérifier seulement « a0 == 55 » à la fin, cocotb fera tourner le même programme dans le modèle et dans le CPU simulé, et comparera les deux **après chaque instruction**. Si à un moment ils ne sont pas d'accord, on sait exactement quelle instruction est buggée.

Pour l'instant, rien de tout ça n'est relié : il n'y a pas encore de CPU. Les deux dossiers `sanity/` vérifient chaque outil séparément.



































prompt : que fais le sanity check de riscv_gcc alors : 
cd sanity/riscv_gcc
make
cat sum.dump


Il vérifie **une seule chose : que la chaîne de compilation fonctionne**. Rien n'est exécuté : il n'y a pas encore de processeur pour faire tourner le programme.

## Ce que fait chaque commande

**`make`** lance trois commandes (celles du Makefile) :

| Commande | Ce qu'elle vérifie | Résultat |
|---|---|---|
| `riscv64-unknown-elf-gcc ... -o sum.elf start.S sum.c` | Le compilateur est installé, accepte `-march=rv32i`, et l'éditeur de liens sait placer le programme à l'adresse 0. | `sum.elf` |
| `riscv64-unknown-elf-objcopy -O binary ...` | On sait extraire les octets bruts. | `sum.bin` |
| `riscv64-unknown-elf-objdump -d ...` | On sait relire le résultat. | `sum.dump` |

Si `make` se termine sans erreur, l'outil est bien installé et configuré.

**`cat sum.dump`** affiche le résultat, pour que **toi** tu vérifies à l'œil que GCC a produit ce qu'on attend.

## Ce qu'il faut regarder dans `sum.dump`

1. **Le programme commence bien à l'adresse 0, avec `_start` en premier.** C'est là que notre processeur commencera à lire après le reset. Si `main` était en premier, le processeur sauterait l'installation de la pile.
   ```
   00000000 <_start>:
      0:   00010137    lui  sp,0x10
   ```

2. **Les adresses avancent de 4 en 4** (0, 4, 8, c, 10…). Chaque instruction fait bien 32 bits, sans instructions compressées de 16 bits, que notre processeur ne saura pas lire.

3. **On ne voit que des instructions RV32I** : `add`, `addi`, `lw`, `sw`, `bne`, `jalr`… et pas de `mul` (multiplication) ni d'instructions à virgule. C'est exactement ce que notre processeur saura faire.

4. **Les sauts pointent au bon endroit** : `jalr 52(ra) # 38 <main>` montre que l'éditeur de liens a bien rempli le trou « où est `main` ? ».

## Ce qu'il ne vérifie pas

Il ne vérifie **pas** que le programme calcule bien 55. Pour ça, il faudra un processeur qui l'exécute : d'abord notre modèle Python (étape 2), puis notre CPU en SystemVerilog (étape 8).

En résumé : le sanity check `verilator_cocotb` prouve qu'on sait **simuler et tester un circuit**, et celui-ci prouve qu'on sait **fabriquer des programmes pour notre futur processeur**. Ce sont les deux moitiés dont on aura besoin.