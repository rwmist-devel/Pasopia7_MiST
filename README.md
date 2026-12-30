# Toshiba Pasopia 7 for MiST, SiDi, SiDi128 and Poseidon

[Versión en español](README_es.md)

The Toshiba Pasopia 7 (1983) for the boards of the MiST family, with three models:

- Pasopia 7: Z80 at 4 MHz, 64 KB, 640x200 graphics in 8 colors, two SN76489 and T-BASIC7.
- Pasopia 7 LCD: the same computer with a panel of 320x64 dots.
- Pasopia: the first model (1981), with T-BASIC 1.1.

It is the Calypso core by Manuel Teira ([teiram/calypso-ports](https://github.com/teiram/calypso-ports/tree/master/pasopia7), version 0.2), from the
[MiSTer core](https://github.com/MiSTer-devel/Pasopia7_MiSTer) by Alan Steremberg.

| | Poseidon | SiDi128 | MiST | SiDi |
|---|---|---|---|---|
| FPGA | EP4CGX150 | 10CL120 | EP3C25 | EP4CE22 |
| Video | VGA 6 bits | VGA 8 bits | VGA 6 bits | VGA 6 bits |
| Audio | I2S | I2S | sigma-delta | sigma-delta |
| HDMI | – | yes, with sound | – | – |

The picture for the monitor is 640x480 at 60 Hz (31 kHz). With the scandoubler disabled in the
firmware settings it is the 15 kHz one, for a television.

## HDMI (SiDi128)

The SiDi128 build also drives the HDMI connector (ITE IT6613 transmitter), with the sound:
640x480 at 60 Hz, also when the VGA output is at 15 kHz.

- The ARM of the board configures the transmitter over I2C 1 to 2 s after loading the core. The
  core waits in reset 2.5 s at power-on (not after the OSD reset), so that its first screen
  shows up on the TV.
- The raster of the monitor and the one of the HDMI go on in black when the computer gives no
  picture (in a reset, or before a program sets the video up), so the TV does not lose sync.

## Status

Compiles and meets timing on the four boards (MiST with Quartus 13.1, the others with 17.0):

| | MiST | SiDi | SiDi128 | Poseidon |
|---|---|---|---|---|
| Logic elements | 13,799 (56 %) | 13,627 (61 %) | 14,638 (12 %) | 13,638 (9 %) |
| M9K memory blocks | 49 of 66 | 49 of 66 | 54 of 432 | 49 of 720 |
| Worst setup / hold | 1.43 / 0.15 ns | 0.93 / 0.15 ns | 0.39 / 0.14 ns | 2.35 / 0.10 ns |

In simulation the Pasopia 7 starts its BASIC and runs commands, and the picture for the monitor has the right timing. Not
tested on the boards yet: reports are welcome.

## How to run

Copy these files (in `releases/`) to the root of the SD card:

- `PASOPIA7.ROM`: the BIOS, the BASIC and the font of the Pasopia 7. Needed.
- `PASOPIA7.R01`: the ROMs of the first Pasopia, for that model.
- `PASOPIA7.R02`: the ROM of the Kanji PAC. Optional.

`tools/mkroms.py pasopia7.zip pasopia.zip` makes the three files from the ROM sets of MAME.

Without disks, the computer looks for them for some seconds before it asks how many drives and files to use:
answer `0` and Enter to both. The BASIC is ready when it shows `Ok`.

### Tapes

Choose a CAS or WAV file with *Tape*. For most of them type `CLOAD` and Enter, and `RUN` when the computer shows
`Ok`. For a program in machine code, `BLOAD#-1,"NAME"`. The computer starts and stops the tape, that also stops
when no program reads it. *Rewind Tape* goes back to the start, and choosing the file again too.

With *Tape Speed* in Fast, the computer and the tape go 3 times faster while the tape moves. The big WAV files,
over 50 KB for each second, go at the normal speed. If a WAV gives errors, try it in Normal, and then with *Tape
Shaper* in On.

### Floppy disks

Choose D88 images with *Floppy Drive 1* and *Floppy Drive 2*, and then *Reset*: the computer starts the disk of
drive 1. Programs can write to them. The first Pasopia takes some 9 seconds to start a disk.

Tapes and disks are for one of the two models: a program of the other one can load and show a black screen.

### RAM PAC

The BASIC saves the programs in the RAM PAC with `SAVE "NAME"`, and `LOAD "NAME"` and `FILES` read them. Choose a
file of 32 KB with *RAM PAC* to keep them in the SD card, as `RAMPAC.BIN`, that is empty. Without a file they are
lost when the power goes off.

## Keyboard

| Key | Pasopia |
|---|---|
| F1 to F10 | F1 to F10 |
| F11 | LABEL |
| Scroll Lock | KANJI |
| Left Alt | GRAPH |
| Right Alt | KANA |
| Home | HOME/CLS |
| Insert | INS |
| Backspace | DEL |

## OSD

| Option | Notes |
|---|---|
| Model | Pasopia 7, Pasopia 7 LCD or Pasopia (restarts the computer) |
| Keyboard Symbols | US writes the symbols of a US keyboard, Japanese follows the position of the keys |
| Floppy Drive 1, 2 | the floppy disks (`.D88`) |
| RAM PAC | the file of the RAM PAC (`.BIN`, 32 KB) |
| Tape | `.CAS`, `.WAV` |
| Rewind Tape | goes back to the start |
| Tape Speed | Fast, 3 times the original, or Normal |
| Tape Shaper | makes the signal of a bad recording clean again |
| Tape Audio | to hear the tape while the motor is on |
| Display | color monitor, or a white, green or amber one |
| Scanlines | darkens alternate lines |
| Reset | restarts the computer |

The LED lights while a file loads or the motor of the tape or of the floppy drives runs.

## Changes from the Calypso core

- HDMI output on the SiDi128 (`rtl/hdmi_sidi128.sv`, see above), with its own `vga_lines`.
- `rtl/vga_lines.sv` goes on by itself when the computer gives no lines, and has a version with 480 lines
  for the HDMI.
- Board top (`rtl/pasopia7_mist_top.sv`) for the four boards, chosen with a macro in each `.qsf`: 27 or 50 MHz
  clock, 6 or 8 bit VGA, I2S or sigma-delta audio. The 57 MHz of the core and the 25 MHz of the monitor are
  exact in the four, from two PLLs with the same crystal.
- No audio input for the tapes: these boards do not have it.
- `SDRAM_CLK` is the memory clock inverted in the DDIO register of the pin; the SDRAM controller
  (`rtl/sdram.sv`) takes the read data on the falling edge and registers it on the next rising
  one, without more latency. The model of the chip in `sim/` works the same way.
- `sim/build.sh` builds the simulation of the computer (GHDL and Verilator).

## Building

```
git clone --recursive https://github.com/rwmist-devel/Pasopia7_MiST.git
```

Each board has its project in `boards/<board>/` (`pasopia7_<board>.qpf`):

- Poseidon, SiDi128, SiDi: Quartus Prime Lite 17.0.
- MiST: Quartus II 13.1 (the last one with Cyclone III).

The PLLs (`pll.v`, and `pll_video.v` for the monitor, of each board) and the
`.qsf` files are generated by `tools/mkall.sh`. The timing constraints are common to
every board (`boards/pasopia7.sdc`).

GitHub Actions (`.github/workflows/build.yml`) compiles the four boards and keeps the
`.rbf` files as an artifact; a `v*` tag also creates a release.

## Credits

- **Manuel Teira (teiram)**: the Calypso core.
- **Alan Steremberg**: the MiSTer core.
- **Daniel Wallner and others**: the T80.
- **mist-devel**: mist-modules and the MiST firmware.

## Thanks

- To the **[Retro-Wiki](https://www.retrowiki.es) FPGA-dev Team**.
- To **Ron (RetroCripta)**, for his ideas and for testing the builds.

## AI assistance and resources

Parts of this port were developed with the assistance of Claude (Anthropic): code,
simulation and documentation. Access was provided by
[Advanced Computer Trading, S.L.](https://www.actsl.com), which authorised its publication.
Design decisions, integration, hardware testing and the final review were done by the author.

## License

This program is free software: you can redistribute it and/or modify it under the terms of
the GNU General Public License as published by the Free Software Foundation, either version
3 of the License, or (at your option) any later version. See [LICENSE](LICENSE).

Version 3 is needed because the mist-modules files are GPL v3 or later. The top of the Calypso
core is GPL v2 or later; its other files have no notice (calypso-ports has no LICENSE
file), and third-party files keep their own notices. The ROMs of the computers, in
`releases/`, belong to their owners.

## Disclaimer

This project is provided "as is", without warranty of any kind. In no event shall the
authors be liable for any damage arising from its use; use it at your own risk.

---

Port by Shaeon (Carlos Palmero).
