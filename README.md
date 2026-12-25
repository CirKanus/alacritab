# Alacritab

[Alacritty](https://github.com/alacritty/alacritty) con pestañas, cambiando lo
mínimo. Se puede instalar junto al Alacritty original.

> Proyecto **no oficial**, sin relación con el equipo de Alacritty. No les
> envíes a ellos los fallos de Alacritab.

![Icono](assets/alacritab.svg)

## Cómo funciona

Este repositorio no contiene el código de Alacritty. Al compilar:

1. descarga la versión oficial indicada en `VERSION`,
2. aplica `patches/tabs.patch`, que añade las pestañas,
3. ejecuta `rebrand.sh`, que cambia el nombre para que ambos convivan.

La versión `0.17.0.1` es la primera revisión sobre Alacritty `0.17.0`.

| Ruta | Contenido |
|---|---|
| `VERSION` | Versión de Alacritty y revisión propia |
| `alacritab.sh` | Todas las tareas; sin argumentos muestra la ayuda |
| `patches/tabs.patch` | El código de las pestañas |
| `rebrand.sh` | El cambio de nombre |
| `packaging/` | AppImage y paquete para openSUSE (OBS) |
| `examples/` | Configuración de ejemplo |

## Instalar

En la sección **Releases** hay dos archivos; elige uno.

### RPM para openSUSE Tumbleweed

```sh
sudo zypper install --allow-unsigned-rpm ./alacritab-*.rpm
```

No está firmado y no se actualiza solo: para cada versión nueva hay que
descargarlo e instalarlo otra vez.

### AppImage

Dale permiso de ejecución y ábrelo.

Guárdalo antes en su sitio definitivo, por ejemplo `~/Applications`. Al abrirlo
crea dos archivos, para salir en el menú y para que Plasma muestre su icono en
la ventana. Si lo mueves, se corrigen al volver a abrirlo.

- `~/.local/share/applications/Alacritab.desktop`
- `~/.local/share/icons/hicolor/scalable/apps/Alacritab.svg`

Para que no los cree, ábrelo con `ALACRITAB_NO_DESKTOP=1`. Si dejas de usar el
AppImage o pasas al paquete de OBS, borra el AppImage y esos dos archivos.

## Configurar

La configuración va en `~/.config/alacritab/alacritab.toml`. Admite todas las
opciones de Alacritty más la sección `[tabs]`; mira `examples/alacritab.toml`.
Las pestañas son siempre rectangulares; se pueden cambiar sus colores, la letra y
el texto.

| Acción | Atajo |
|---|---|
| Nueva pestaña | `Ctrl+Shift+T` |
| Cerrar pestaña | `Ctrl+Shift+W` |
| Siguiente / anterior | `Ctrl+Tab` / `Ctrl+Shift+Tab` |
| Mover pestaña | `Ctrl+Shift+.` / `Ctrl+Shift+,` |
| Cambiar título | `Ctrl+Shift+Alt+T` |

## Compilar

En openSUSE Tumbleweed:

```sh
sudo zypper install git cargo rust cmake gcc-c++ freetype-devel \
    fontconfig-devel libxcb-devel libxkbcommon-devel
./alacritab.sh appimage
```

## Cambiar algo de las pestañas

```sh
./alacritab.sh preparar     # deja el código en src/
# edita los archivos de src/
./alacritab.sh probar
./alacritab.sh guardar      # actualiza patches/tabs.patch
```

Sube `REVISION` en `VERSION`, haz commit y publica.

## Pasar a una versión nueva de Alacritty

Una tarea semanal avisa con una incidencia cuando sale una versión nueva.

```sh
./alacritab.sh actualizar
./alacritab.sh probar
```

Si hay conflictos, el script dice en qué archivos. Corrígelos en `src/` y
ejecuta `./alacritab.sh guardar`.

## Publicar

La etiqueta debe coincidir con `VERSION`. GitHub crea la versión con el
AppImage y el RPM.

```sh
git commit -am "Alacritab 0.17.0.1"
git tag v0.17.0.1
git push origin main v0.17.0.1
```

## Créditos y licencia

- [Alacritty](https://github.com/alacritty/alacritty), de sus autores.
- Las pestañas vienen de [alacritty-tabs](https://github.com/xlab/alacritty-tabs),
  de Max Kupriianov, adaptadas a las versiones estables de Alacritty.

Licencia Apache 2.0, igual que Alacritty. Cambios respecto al original: se han
añadido pestañas y se ha cambiado el nombre del programa.
