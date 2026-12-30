#!/bin/bash


# Einmalig: Pakete und llvm-mingw
./prepare.sh --linux-arm64
wget -P ~ https://github.com/mstorsjo/llvm-mingw/releases/download/20261215/llvm-mingw-20261215-ucrt-ubuntu-22.04-x86_64.tar.xz
tar -xf ~/llvm-mingw-20261215-ucrt-ubuntu-22.04-x86_64.tar.xz -C ~
LLVM=~/llvm-mingw-20261215-ucrt-ubuntu-22.04-x86_64

# Version X
./build-gcc-binutils-all.sh --llvm-mingw "$LLVM" --tag Version-X
#mkdir -p ~/toolchains/X && mv build-*/ build.log ~/toolchains/X/

# --- hier Codebasis auf Version Y wechseln ---

# Version Y
#./build-gcc-binutils-all.sh --llvm-mingw "$LLVM" --tag Version-Y
#mkdir -p ~/toolchains/Y && mv build-*/ build.log ~/toolchains/Y/



# Warum verschieben? Arms Skripte überspringen configure, wenn im Build-Verzeichnis schon ein Makefile liegt.
# Ohne das Aufräumen würde Version Y mit Einstellungen und Resten von Version X gebaut. build-*/ mit Schrägstrich
# am Ende erfasst nur Ordner, die build-*.sh-Skripte bleiben also liegen.
# 
# Die Stufe clean reicht dafür nicht: Sie räumt das separate Newlib-Verzeichnis für Windows-x64 (build-newlib-arm-none-eabi/) nicht auf.
# 
# Hinweise:
# 
# Ergebnisse: Die Archive liegen danach z. B. unter ~/toolchains/X/build-mingw-arm64-arm-none-eabi/bin-tar/. Brauchst Du nur sie,
# kannst Du die großen obj/-Ordner löschen.
# --tag ist optional und erscheint in gcc --version. Erlaubt ist ein Wort ohne Leerzeichen. Ohne Angabe wird der Name aus git describe gebildet.
# Windows-ARM64: Der GCC-Patch muss auch zu Version Y passen. Falls nicht, bricht build.sh ab, allerdings erst beim letzten Host.
# Die anderen drei sind dann schon fertig.