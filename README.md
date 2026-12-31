# LibreELEC RK322X Gaming

Distribución experimental de videojuegos para TV Box basados en Rockchip RK3228 y RK3229.

## Objetivo

Crear una imagen arrancable desde microSD que inicie directamente en EmulationStation, con RetroArch y núcleos Libretro, sin incluir Kodi en la imagen final.

## Base de desarrollo

El proyecto toma como referencia la rama comunitaria [LibreELEC.tv — libreelec-12.2-rk322x](https://github.com/rk-unofficial-cfw/LibreELEC.tv/tree/libreelec-12.2-rk322x).

Este repositorio es independiente: no modifica el repositorio original ni presupone que exista compatibilidad con todas las placas RK322X.

## Objetivos técnicos

- Soporte progresivo para RK3228 y RK3229.
- EmulationStation como interfaz de inicio.
- RetroArch y núcleos Libretro independientes de Kodi.
- Perfiles Device Tree para distintas placas.
- Detección automática de hardware cuando sea fiable, con selección manual como alternativa.
- SSH y transferencia de archivos por red.
- Arranque inicial desde microSD, sin modificar la eMMC interna.
- No distribuir ROMs, BIOS ni otros contenidos protegidos por derechos de autor.

## Estado

**En fase de investigación y adaptación.** Todavía no hay una imagen final validada en hardware.

La compatibilidad deberá probarse en placas reales y documentarse por modelo y revisión de PCB. No se garantiza que una única configuración funcione en todas las variantes.

## Seguridad durante las pruebas

Las primeras pruebas se realizarán desde microSD. No se debe escribir en la memoria eMMC interna del TV Box como parte del procedimiento inicial.

## Licencia y atribuciones

LibreELEC y los componentes de terceros conservan sus respectivas licencias y avisos de copyright. Antes de redistribuir imágenes se revisarán las obligaciones de cada componente.

