# Progreso: Toshiba Pasopia 7 para la familia MiST

Organización: rwmist-devel. Origen: teiram/calypso-ports (commit 5ce3b43, 24/12/2026), pasopia7 v0.2;
submódulos Pasopia7_MiSTer@2fe7d00, mist-modules@d239442. No estaba en mist-binaries ni en SiDi-FPGA
(mirado el 25/12).

## Hecho (25/12)
- 57 MHz (core y SDRAM) y 25 MHz (monitor) exactos, de dos PLL con el mismo cristal (25/57 del tiempo):
  57/50 y 1/2 desde 50 MHz, 19/9 y 25/27 desde 27. AUTO_MERGE_PLLS OFF.
- SDRAM: SDRAM_CLK = reloj de la memoria invertido (DDIO); el dato se toma en el flanco de bajada y se
  pasa al de subida, sin latencia extra. El modelo del chip de sim/ va igual, en el flanco de bajada.
- rtl/vga_lines.sv: el barrido del monitor sigue solo, en negro, cuando el ordenador no da líneas
  (reset, o vídeo sin programar), con LINES_FREE líneas, para que la tele no pierda el sincronismo.
  Parámetro FULL: 480 líneas activas para el HDMI (la imagen tiene 400), con borde negro. El HDMI
  lleva su propia instancia con tv=0.
- hdmi_wait: reset de 2,5 s solo al encender, en la SiDi128.
- Sin entrada de audio para la cinta (no la hay en estas placas).

## Simulado (25/12)
- Banco de teiram adaptado (sim/build.sh): Pasopia 7, 0 unidades, 0 ficheros, PRINT 1+2 = 3. Sin
  accesos tarde ni errores del modelo de SDRAM. Monitor: 800 x 524, 59,6 Hz.
- No simulado: discos, cintas, RAM PAC y los otros dos modelos.

- Compilación (25/12, Quartus 17.0.2; MiST con 13.1.4):

| | MiST | SiDi | SiDi128 | Poseidon |
|---|---|---|---|---|
| Elementos lógicos | 13.752 (56 %) | 13.584 (61 %) | 14.641 (12 %) | 13.624 (9 %) |
| Bloques de memoria M9K | 49 de 66 | 49 de 66 | 54 de 432 | 49 de 720 |
| Peor setup / hold | 0,64 / 0,15 ns | 0,97 / 0,15 ns | 0,80 / 0,14 ns | 2,02 / 0,13 ns |

## Pendiente
- Pruebas en placa.

## 31/12/2026: refresco de la SDRAM
- Refresco de la SDRAM: 200 relojes con el bus libre y 420 con él ocupado, en vez de 400 y 800. Con mucha
  carga se pasaba del límite de los chips de estas placas (8192 filas en 64 ms; el de la Calypso tiene 4096).
- Simulado: un refresco cada 3,54 us (como mucho 7,44; antes 14,07, con un límite de 7,81). La imagen, idéntica.
- Compilación (31/12, Quartus 17.0.2; MiST con 13.1.4):

| | MiST | SiDi | SiDi128 | Poseidon |
|---|---|---|---|---|
| Elementos lógicos | 13.799 (56 %) | 13.627 (61 %) | 14.638 (12 %) | 13.638 (9 %) |
| Bloques de memoria M9K | 49 de 66 | 49 de 66 | 54 de 432 | 49 de 720 |
| Peor setup / hold | 1,43 / 0,15 ns | 0,93 / 0,15 ns | 0,39 / 0,14 ns | 2,35 / 0,10 ns |
