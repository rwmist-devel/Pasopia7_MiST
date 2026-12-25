# Toshiba Pasopia 7 para MiST, SiDi, SiDi128 y Poseidon

[English version](README.md)

El Toshiba Pasopia 7 (1983) para las placas de la familia MiST, con tres modelos:

- Pasopia 7: Z80 a 4 MHz, 64 KB, gráficos de 640x200 en 8 colores, dos SN76489 y T-BASIC7.
- Pasopia 7 LCD: el mismo ordenador con un panel de 320x64 puntos.
- Pasopia: el primer modelo (1981), con T-BASIC 1.1.

Es el core para Calypso de Manuel Teira ([teiram/calypso-ports](https://github.com/teiram/calypso-ports/tree/master/pasopia7), versión 0.2), a partir del
[core de MiSTer](https://github.com/MiSTer-devel/Pasopia7_MiSTer) de Alan Steremberg.

| | Poseidon | SiDi128 | MiST | SiDi |
|---|---|---|---|---|
| FPGA | EP4CGX150 | 10CL120 | EP3C25 | EP4CE22 |
| Vídeo | VGA 6 bits | VGA 8 bits | VGA 6 bits | VGA 6 bits |
| Audio | I2S | I2S | sigma-delta | sigma-delta |
| HDMI | – | sí, con sonido | – | – |

La imagen para el monitor es de 640x480 a 60 Hz (31 kHz). Con el scandoubler desactivado en los
ajustes del firmware es la de 15 kHz, para una televisión.

## HDMI (SiDi128)

En la SiDi128 el core también saca la imagen por el conector HDMI (transmisor ITE IT6613), con
sonido: 640x480 a 60 Hz, también cuando la salida VGA va a 15 kHz.

- El ARM de la placa configura el transmisor por I2C 1-2 s después de cargar el core. El core
  espera en reset 2,5 s al encender (no tras el reset del OSD), para que su primera pantalla
  salga en la tele.
- La imagen del monitor y la del HDMI siguen en negro cuando el ordenador no da vídeo (en un
  reset, o antes de que un programa lo configure), así la tele no pierde el sincronismo.

## Estado

Compila y cumple tiempos en las cuatro placas (MiST con Quartus 13.1, las demás con 17.0):

| | MiST | SiDi | SiDi128 | Poseidon |
|---|---|---|---|---|
| Elementos lógicos | 13.752 (56 %) | 13.584 (61 %) | 14.641 (12 %) | 13.624 (9 %) |
| Bloques de memoria M9K | 49 de 66 | 49 de 66 | 54 de 432 | 49 de 720 |
| Peor setup / hold | 0,64 / 0,15 ns | 0,97 / 0,15 ns | 0,80 / 0,14 ns | 2,02 / 0,13 ns |

En simulación el Pasopia 7 arranca su BASIC y ejecuta órdenes, y la imagen para el monitor tiene la temporización
correcta. Falta probarlo en las placas: se agradecen los informes.

## Uso

Hay que copiar estos ficheros (en `releases/`) a la raíz de la SD:

- `PASOPIA7.ROM`: la BIOS, el BASIC y el juego de caracteres del Pasopia 7. Hace falta.
- `PASOPIA7.R01`: las ROM del primer Pasopia, para ese modelo.
- `PASOPIA7.R02`: la ROM del Kanji PAC. Opcional.

`tools/mkroms.py pasopia7.zip pasopia.zip` crea los tres ficheros a partir de los de MAME.

Sin discos, el ordenador los busca durante unos segundos antes de preguntar cuántas unidades y ficheros usar: hay
que responder `0` y Enter a las dos. El BASIC está listo cuando muestra `Ok`.

### Cintas

Se elige un fichero CAS o WAV con *Tape*. Para la mayoría se escribe `CLOAD` y Enter, y `RUN` cuando el ordenador
muestra `Ok`. Para un programa en código máquina, `BLOAD#-1,"NOMBRE"`. El ordenador pone en marcha y para la cinta,
que también se para cuando ningún programa la lee. *Rewind Tape* vuelve al principio, y elegir el fichero otra vez
también.

Con *Tape Speed* en Fast, el ordenador y la cinta van 3 veces más rápido mientras se mueve la cinta. Los WAV
grandes, de más de 50 KB por segundo, van a la velocidad normal. Si un WAV da errores, hay que probar en Normal, y
después con *Tape Shaper* en On.

### Disquetes

Se eligen imágenes D88 con *Floppy Drive 1* y *Floppy Drive 2*, y después *Reset*: el ordenador arranca el disco de
la unidad 1. Los programas pueden escribir en ellos. El primer Pasopia tarda unos 9 segundos en arrancar un disco.

Las cintas y los discos son para uno de los dos modelos: un programa del otro puede cargar y mostrar una pantalla
negra.

### RAM PAC

El BASIC guarda los programas en el RAM PAC con `SAVE "NOMBRE"`, y `LOAD "NOMBRE"` y `FILES` los leen. Para
conservarlos en la SD se elige un fichero de 32 KB con *RAM PAC*, como `RAMPAC.BIN`, que está vacío. Sin fichero se
pierden al apagar.

## Teclado

| Tecla | Pasopia |
|---|---|
| F1 a F10 | F1 a F10 |
| F11 | LABEL |
| Bloq Despl | KANJI |
| Alt izquierda | GRAPH |
| Alt derecha | KANA |
| Inicio | HOME/CLS |
| Insert | INS |
| Retroceso | DEL |

## OSD

| Opción | Notas |
|---|---|
| Model | Pasopia 7, Pasopia 7 LCD o Pasopia (reinicia el ordenador) |
| Keyboard Symbols | US escribe los símbolos de un teclado US, Japanese sigue la posición de las teclas |
| Floppy Drive 1, 2 | los disquetes (`.D88`) |
| RAM PAC | el fichero del RAM PAC (`.BIN`, 32 KB) |
| Tape | `.CAS`, `.WAV` |
| Rewind Tape | vuelve al principio |
| Tape Speed | Fast, 3 veces la original, o Normal |
| Tape Shaper | limpia la señal de una mala grabación |
| Tape Audio | para oír la cinta mientras el motor gira |
| Display | monitor en color, o blanco, verde o ámbar |
| Scanlines | oscurece una línea de cada dos |
| Reset | reinicia el ordenador |

El LED se enciende mientras se carga un fichero o gira el motor de la cinta o el de las disqueteras.

## Cambios respecto al core de Calypso

- Salida HDMI en la SiDi128 (`rtl/hdmi_sidi128.sv`, ver arriba), con su propio `vga_lines`.
- `rtl/vga_lines.sv` sigue por su cuenta cuando el ordenador no da líneas, y tiene una versión de 480 líneas para
  el HDMI.
- Top de placa (`rtl/pasopia7_mist_top.sv`) para las cuatro placas, elegida con una macro en cada `.qsf`: reloj de
  27 o 50 MHz, VGA de 6 u 8 bits, audio I2S o sigma-delta. Los 57 MHz del core y los 25 MHz del monitor son exactos
  en las cuatro, de dos PLL con el mismo cristal.
- Sin entrada de audio para las cintas: estas placas no la tienen.
- `SDRAM_CLK` es el reloj de memoria invertido en el registro DDIO del pin; el controlador de la
  SDRAM (`rtl/sdram.sv`) toma el dato leído en el flanco de bajada y lo registra en el siguiente
  de subida, sin más latencia. El modelo del chip en `sim/` funciona igual.
- `sim/build.sh` construye la simulación del ordenador (GHDL y Verilator).

## Compilar

```
git clone --recursive https://github.com/rwmist-devel/Pasopia7_MiST.git
```

Cada placa tiene su proyecto en `boards/<placa>/` (`pasopia7_<placa>.qpf`):

- Poseidon, SiDi128, SiDi: Quartus Prime Lite 17.0.
- MiST: Quartus II 13.1 (el último con Cyclone III).

Los PLL (`pll.v`, y `pll_video.v` para el monitor, de cada placa) y los
`.qsf` los genera `tools/mkall.sh`. Las restricciones de tiempos son comunes a todas las
placas (`boards/pasopia7.sdc`).

GitHub Actions (`.github/workflows/build.yml`) compila las cuatro placas y guarda los `.rbf`
como artefacto; una etiqueta `v*` crea además una release.

## Créditos

- **Manuel Teira (teiram)**: el core para Calypso.
- **Alan Steremberg**: el core de MiSTer.
- **Daniel Wallner y otros**: el T80.
- **mist-devel**: mist-modules y el firmware de MiST.

## Agradecimientos

- Al **[Retro-Wiki](https://www.retrowiki.es) FPGA-dev Team**.
- A **Ron (RetroCripta)**, por sus ideas y por probar las versiones.

## Ayuda de IA y recursos

Partes de este port se han desarrollado con la ayuda de Claude (Anthropic): código,
simulación y documentación. El acceso lo ha proporcionado
[Advanced Computer Trading, S.L.](https://www.actsl.com), que ha autorizado su publicación.
Las decisiones de diseño, la integración, las pruebas en hardware y la revisión final son
del autor.

## Licencia

Este programa es software libre: puedes redistribuirlo y/o modificarlo bajo los términos de
la Licencia Pública General GNU publicada por la Free Software Foundation, en su versión 3 o
(a tu elección) cualquier versión posterior. Ver [LICENSE](LICENSE).

Hace falta la versión 3 porque los ficheros de mist-modules son GPL v3 o posterior. El top del core
de Calypso es GPL v2 o posterior; sus demás ficheros no llevan aviso (calypso-ports no
tiene fichero LICENSE), y los de terceros mantienen sus propios avisos.
Las ROM de los ordenadores, en `releases/`, pertenecen a sus dueños.

## Exención de responsabilidad

Este proyecto se ofrece "tal cual", sin garantía de ningún tipo. Los autores no serán
responsables de ningún daño derivado de su uso; úsalo bajo tu propia responsabilidad.

---

Port de Shaeon (Carlos Palmero).
