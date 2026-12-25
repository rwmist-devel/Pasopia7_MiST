#!/bin/bash
# Writes the projects and the PLLs of the four boards (boards/<board>/)
set -e
cd "$(dirname "$0")/.."
python3 tools/mkboards.py . pasopia7 pasopia7_mist_top pasopia7.sdc "57/50|19/9"
python3 tools/mkpll.py boards/mist/pll_video.v pll_video "Cyclone III" 37037 25/27
python3 tools/mkpll.py boards/sidi/pll_video.v pll_video "Cyclone IV E" 37037 25/27
python3 tools/mkpll.py boards/sidi128/pll_video.v pll_video "Cyclone 10 LP" 20000 1/2
python3 tools/mkpll.py boards/poseidon/pll_video.v pll_video "Cyclone IV GX" 20000 1/2
