[English](README.md) | [Українська](README.uk.md) | [Español](README.es.md) | [Français](README.fr.md)

# Sunshine end-4 Dots

Los [dots de Hyprland illogical-impulse de end-4](https://github.com/end-4/dots-hyprland), con los
cambios de Sunshine encima: atajos de teclado reelaborados, las notificaciones ya no roban el foco, distribuciones de teclado por ventana
que aprenden tus hábitos, toques del touchpad con una alternativa automática, temas de btop, Spotify e iconos
guiados por el fondo de pantalla, terminales transparentes, un saludo de fastfetch con tus propias fechas
importantes y `cpmatrix`.

El proyecto original se instala tal como lo entrega end-4, fijado al commit
[`2f2a376f`](https://github.com/end-4/dots-hyprland/commit/2f2a376fdb2ad738bf55f693dd0b474b64bb0ab8)
(aquel con el que se hizo el parche), y [`patch/dots-hyprland.patch`](patch/dots-hyprland.patch)
se aplica encima antes de copiar nada a tu carpeta personal.

## Instalación

En un sistema basado en Arch (Arch, EndeavourOS, Garuda, CachyOS, ...), como tu usuario normal:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/tak0dan/Sunshine_end4_Dots/main/install.sh)
```

Usa exactamente esta forma `bash <(...)`, no `curl ... | bash`: los instaladores hacen preguntas y necesitan
tu teclado. Cierra sesión y vuelve a entrar al terminar.

Lo que hace, en orden:

1. descarga este repositorio en `~/.cache/sunshine_end4_dots`
2. coloca los dots de end-4 en el commit fijado en `~/.cache/sunshine_end4_dots-upstream` y aplica el parche
3. ejecuta el propio instalador de end-4 (`./setup install`): sus dependencias, servicios y archivos de configuración,
   ahora con estos cambios. Ofrece hacer copia de seguridad de cualquier configuración que vaya a sobrescribir.
4. copia lo que el instalador de end-4 no copia: `~/.config/hypr/scripts/` y `cpmatrix`
5. instala los paquetes adicionales de [`packages.txt`](packages.txt) (pregunta por los opcionales)
6. pregunta tus elecciones ([`scripts/configure.sh`](scripts/configure.sh), Enter conserva lo que tienes, ejecútalo de nuevo cuando quieras):
   distribuciones de teclado; teclas de terminal y de cierre (preajuste sun `Super+Q` / `Super+C`, preajuste end4 `Super+Enter` / `Super+Q`);
   en equipos Lenovo, la autorrotación (desactivada salvo que digas que sí); logotipo de fastfetch; los fondos de pantalla de Sunshine; qué aplicaciones
   toman sus colores del fondo de pantalla (btop, Spotify, iconos)
7. pregunta por las fechas importantes que fastfetch debe contar (véase abajo)
8. ejecuta [`services.sh`](services.sh), que se asegura de que cada servicio necesario esté activado y en marcha

Ejecutar de nuevo el comando de una línea actualiza todo a la última versión de este repositorio. Tus fechas
importantes se conservan.

Opciones (tras el comando, p. ej. `bash <(curl ...) --skip-packages`):

| opción | efecto |
|---|---|
| `--skip-end4` | no ejecutar el instalador de end-4 (solo el parche y los extras) |
| `--skip-packages` | no instalar los paquetes adicionales |
| `--skip-dates` | no preguntar por fechas importantes |
| `--skip-services` | no ejecutar `services.sh` |
| `--skip-options` | no preguntar por distribuciones, teclas, logotipo, fondos y colores |
| `-y`, `--yes` | no preguntar por paquetes opcionales (instala solo los necesarios) |
| `-- ARGS` | se pasa al `./setup install` de end-4, p. ej. `-- --skip-fish` |

## Cambios respecto a end-4

### Atajos de teclado

| teclas | end-4 | Sunshine |
|---|---|---|
| `Super+Q` | cerrar ventana | abrir el terminal |
| `Super+C` | editor de código | cerrar ventana |
| `Super+Shift+C` | selector de color (hyprpicker) | matar a la fuerza la ventana enfocada |
| `Super+Shift+Alt+Q` | hacer clic en una ventana para matarla | matar a la fuerza la ventana enfocada |
| `Super+B` | barra lateral izquierda (`Super+A` / `Super+O` siguen abriéndola) | navegador (`Super+W` también) |
| `Super+Space` | — | alternar mosaico/flotante (`Super+Alt+Space` sigue funcionando) |
| `Super+Shift+flechas` | mover ventana | redimensionar ventana (se repite mientras se mantiene) |
| `Super+Alt+flechas` | — | mover ventana |
| `Super+Shift+número` | — | mover la ventana a ese espacio de trabajo y seguirla |
| `Ctrl+Super+número` | — | mover la ventana a ese espacio de trabajo, sin moverte tú |
| `Super+Alt+número` | mover la ventana al espacio de trabajo en silencio | — (usa `Ctrl+Super+número`) |
| `Super+número` | ir al espacio de trabajo | igual; pulsado en el espacio de trabajo actual, vuelve al anterior |
| `Alt+Tab` / `Alt+Shift+Tab` | — | ventana siguiente / anterior del espacio de trabajo; una ventana a pantalla completa o maximizada pasa su modo a la siguiente |
| `Shift+Alt` (mantén Shift) | — | cambiar la distribución de teclado solo para la ventana enfocada |
| `Alt+Shift` (mantén Alt) | — | cambiar la distribución de teclado en todas partes |
| `Ctrl+Super+Backslash` | redimensionar a 640×480 (roto en la configuración Lua) | corregido |

Pulsar `Super` solo sigue abriendo la búsqueda. Desde Hyprland 0.57, la liberación de `Super` se notifica
incluso después de haber pulsado otra tecla con ella, así que en la configuración de end-4 cada combinación con `Super` también
abría la búsqueda. Ahora cada atajo que usa `Super` también avisa a la shell de que era una combinación, de modo que solo
una pulsación aislada abre la búsqueda.

Las teclas numéricas de la fila superior se enlazan solo por nombre de tecla. end-4 también las enlazaba por código de tecla, para
distribuciones cuya fila numérica escribe otros caracteres (AZERTY, por ejemplo). Ambos atajos se disparaban con una sola
pulsación, lo que rompía la alternancia de «volver al espacio de trabajo anterior», así que se eliminó el conjunto de códigos de tecla.
En esas distribuciones usa el teclado numérico, que sigue enlazado.

### Ventanas y notificaciones

- **Las notificaciones ya no te llevan a otro espacio de trabajo.** end-4 tiene `focus_on_activate = true`:
  cuando una aplicación pide atención (un mensaje nuevo de Telegram, un enlace abierto en un navegador en
  segundo plano), Hyprland cambia a ella. Esto está desactivado; en su lugar la ventana se marca como urgente.
  Telegram también tiene su propia regla, como red de seguridad para las aplicaciones que usan la vía de activación de X11.
- **Inicio automático:** el terminal predeterminado ejecutando `cpmatrix` en el espacio de trabajo 1 y el navegador predeterminado en el
  espacio de trabajo 2. «Predeterminado» significa los ajustes `terminal` y `browser` de end-4 (el primero instalado de
  sus listas), o los tuyos de `~/.config/hypr/custom/variables.lua`. Se colocan en su espacio de trabajo solo al
  inicio; las ventanas abiertas después van al espacio de trabajo actual.
- **Distribuciones de teclado:** `us`, `es`, `ua`. Cada ventana recuerda su propia distribución
  (`Tak0-Per-Window-Switch.py`). `layout_tracker.py` también aprende qué distribución usas en cada aplicación:
  `python3 ~/.config/hypr/hyprland/scripts/layout_tracker.py stats`. Ambos se ejecutan como servicios de usuario y
  se vuelven a conectar tras reiniciar Hyprland en lugar de vigilar sockets muertos.
- **Touchpad:** un toque con un dedo = clic izquierdo, toque en la esquina inferior derecha = clic derecho, toque y mantener = arrastrar
  (`tak0-touchpad-taps`). Si ese servicio se detiene, el toque nativo de libinput toma el relevo automáticamente, salvo en
  libinput 1.33.0, que ha abortado Hyprland: allí se muestra una notificación y pulsar el panel sigue haciendo clic.
- **El indicador de distribución de la barra** sigue un cambio al instante y siempre muestra la distribución del
  teclado en el que escribes. La versión de end-4 tomaba el último evento de cualquier dispositivo, incluidos los
  virtuales, buscaba cada nombre con un proceso aparte (perdiendo cambios rápidos sucesivos)
  y animaba cada cambio.
- **Zen Browser es el navegador predeterminado**: está instalado, definido como predeterminado del sistema para enlaces y
  archivos HTML (`services.sh`), y es el primero de la lista de navegadores de Hyprland (Zen, Firefox, Brave, Chromium,
  luego Google Chrome; end-4 prueba Chrome primero), que usan el inicio automático y `Super+W` / `Super+B`.
- El borde de la ventana activa es el color de acento sólido (end-4: un contorno tenue).

### Menú de archivos de configuración

Un botón de documento en la barra (entre el widget multimedia y los espacios de trabajo) y en la barra lateral
derecha (junto a Ajustes) abre una lista de todos los archivos de configuración de este conjunto, agrupados en Hyprland,
tus anulaciones, shell y terminales, aplicaciones y temas, y scripts y servicios. Haz clic en un archivo para abrirlo
en tu editor de texto predeterminado (la aplicación predeterminada del sistema para texto plano); clic derecho para abrir
su carpeta. Los archivos que no existen en tu equipo están ocultos. También disponible como
`qs -c ii ipc call configFiles toggle` y como atajo global `quickshell:configFilesToggle`.

### Terminales y shell

- **foot** (el terminal predeterminado): `Ctrl+C` interrumpe (end-4: copiar), copiar es `Ctrl+Shift+C`,
  pegar `Ctrl+Shift+V`. 20 % de transparencia.
- **kitty**: `Ctrl+C` interrumpe (end-4: copiar o interrumpir), copiar es `Ctrl+Shift+C`. 40 % de transparencia,
  ajustable. Su configuración se incluye con el parche.
- El esquema de colores del terminal ya no fuerza un fondo opaco, así que se ve la transparencia.
- **fish**: ejecuta fastfetch en cada shell nueva, `Ctrl+V` pega del portapapeles, `~/.local/bin`
  se añade al PATH.
- **starship**: el prompt muestra la hora.

### Temas guiados por el fondo de pantalla

Se regeneran en cada cambio de fondo de pantalla (`Ctrl+Super+T`) mediante
`~/.config/matugen/templates/wallpaper-theme/wallpaper-theme.py`. Muestrea el fondo, agrupa
sus colores en familias de matiz, los numera y completa la paleta con matices complementarios,
complementarios divididos, tríada y análogos en el círculo cromático del pintor. Un fondo verde y negro
también recibe rosa y ocre. Luego los roles se asignan con una jerarquía fija, una escala de tonos y un
presupuesto de croma, calibrados con Material/matugen, de modo que el resultado se mantiene sereno.

- **btop**: `~/.config/btop/themes/wallust.theme`, recargado en las instancias de btop en ejecución. btop también
  recibe un fondo transparente y se actualiza cada 100 ms (valor predeterminado de btop: 2 s).
- **Spotify** (con spicetify): el tema «Wallpaper», aplicado sin reiniciar Spotify.
- **Iconos**: Wallpaper-dark y Wallpaper-light, recoloreados a partir de Breeze y usados por las aplicaciones KDE/Qt.
- matugen también escribe un `matugen.theme` estilo Material para btop, que puedes elegir en las opciones de btop.

### Otros

- **Dolphin**: archivos ocultos visibles en el panel de carpetas; la vista y la barra lateral ligeramente transparentes.
- **fastfetch**: un logotipo de sol y contadores para tus fechas importantes.
- **cpmatrix** en `~/.local/bin`: una lluvia hexadecimal al estilo cmatrix con ventanas de hackeo de Cyberpunk 2077 y
  widgets del sistema en vivo. Ejecuta `cpmatrix` (`q` sale, `cpmatrix -h` para las opciones). Solo necesita Python.

## Fechas importantes

fastfetch muestra cuánto tiempo hace de cada fecha, por ejemplo:

```
│ ├󰃭 Running Linux (since 2024-03-17)
│ │ └2 years 7 months
│ └󰃭 At my job (since 2025-09-01)
│   └428 days
```

El instalador las pide. Cámbialas cuando quieras con:

```bash
~/.cache/sunshine_end4_dots/scripts/set-dates.sh
```

Se guardan en `~/.config/fastfetch/custom-info.json`.

## Servicios

`services.sh` comprueba y, cuando hace falta, corrige:

- `tak0-per-window-switch.service` (de usuario): el oyente de distribución de teclado por ventana
- `hypr-layout-tracker.service` (de usuario): el seguimiento del uso de distribuciones por aplicación
- `tak0-touchpad-taps.service` (de usuario): toque con un dedo = clic / toque en la esquina inferior derecha = clic derecho
- `ydotool.service` (de usuario) y `bluetooth.service`, en los que se apoya la shell de end-4
- pertenencia a los grupos `video` e `input`
- numpy y pillow de Python (generador de temas) y `~/.local/bin` en el PATH (cpmatrix)
- Zen Browser como navegador predeterminado del sistema
- el tema de btop generado y los temas de iconos, y los ajustes de spicetify si spicetify está instalado

```bash
~/.cache/sunshine_end4_dots/services.sh --check   # solo informar
~/.cache/sunshine_end4_dots/services.sh           # informar y corregir
```

Para el tematizado de Spotify, spicetify necesita acceso de escritura a la carpeta de Spotify una vez. Es el paso
documentado de spicetify, así que se deja en tus manos: `sudo chmod a+wr /opt/spotify -R && spicetify backup apply`.

## Paquetes adicionales

Además de las dependencias de end-4 (véase [`packages.txt`](packages.txt)):

- necesarios: `foot`, `btop`, `fastfetch`, `socat`, `libnotify`, `python-numpy`, `python-pillow` y,
  del AUR, `zen-browser-bin`
- opcionales: `lm_sensors` (temperaturas en btop), `easyeffects` (end-4 lo inicia pero no lo instala),
  y del AUR `spotify` y `spicetify-cli`

Los paquetes del AUR se instalan con `paru` o `yay` si alguno de ellos está instalado.

## Actualizar el parche (mantenedores)

Edita la configuración en uso y luego:

```bash
tools/build-patch.sh
```

Reconstruye `patch/dots-hyprland.patch` a partir de los archivos listados en `patch/files.txt`, sustituye
los archivos de `tools/examples/` (fechas personales y el inicio automático publicado en
`hypr/hyprland/execs.lua`, así que edita esa copia para cambios de inicio automático) y comprueba que el parche se aplica a un checkout limpio de end-4
y reproduce los archivos en uso.

## Desinstalar

Usa el desinstalador de end-4: `cd ~/.cache/sunshine_end4_dots-upstream && ./setup uninstall`. Luego
elimina los extras: `~/.local/bin/cpmatrix`, `~/.config/hypr/scripts/` y los servicios de usuario:

```bash
for u in tak0-per-window-switch.service hypr-layout-tracker.service tak0-touchpad-taps.service; do
    systemctl --user disable --now "$u"
    rm -f "$HOME/.config/systemd/user/$u"
done
```

## Licencia

GPL-3.0, como los dots de end-4 en los que se basa. Véase [LICENSE](LICENSE). Todo el mérito del proyecto
original es de [end-4](https://github.com/end-4/dots-hyprland).
