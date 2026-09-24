# Entorno de desarrollo con Nix + devenv

Este directorio usa [devenv](https://devenv.sh) para replicar el entorno ideal
de ejecución de **MPass** en Arch Linux.

## Requisitos

- [Nix](https://nixos.org/download/) (cualquier instalación: single-user,
  multi-user, o `nix` de los repos de Arch).
- [devenv](https://devenv.sh/getting-started/) (instalado con
  `nix profile install nixpkgs#devenv` o desde AUR).
- Dependencias de Electron/Chromium del sistema (solo Arch, ver abajo).

## Uso

```bash
# 1. Entrar al entorno (descarga node/npm reproducibles la primera vez)
devenv shell

# 2. Instalar dependencias de npm (una sola vez, o cuando cambie package.json)
setup

# 3. Lanzar la app en modo desarrollo (Vite + Electron)
dev
# equivalente a: npm run dev

# Útil: levantar el dev server con `devenv up`
devenv up
```

Otros comandos disponibles dentro del shell:

| Comando          | Acción                                      |
| ---------------- | ------------------------------------------- |
| `setup`          | `npm install`                               |
| `dev`            | `npm run dev`                               |
| `build`          | `npm run build` (electron-builder)          |
| `lint`           | `npm run lint`                              |
| `check-electron` | Verifica las librerías de Electron en Arch  |

## Dependencias de Electron en Arch Linux

El binario de Electron lo descarga `npm install` (paquete `electron`) y se
ejecuta contra las librerías del sistema. En Arch se instalan con:

```bash
sudo pacman -S --needed nss nspr at-spi2-core cups libdrm mesa \
  gtk3 glib2 alsa-lib libxkbcommon libx11 libxcb libxcomposite \
  libxdamage libxext libxfixes libxrandr pango cairo expat dbus \
  systemd-libs
```

> `check-electron` (dentro del shell) te dice exactamente qué falta.

## Notas

- El entorno fija Node.js 22 LTS (la versión que espera la toolchain de
  Electron 39 / Vite 7).
- `devenv shell` + [direnv](https://devenv.sh/integrations/direnv/) permiten
  activación automática: `devenv direnvrc >> ~/.config/direnv/direnvrc` y un
  `.envrc` con `use devenv`.
- En Wayland, si Electron no elige el backend correcto, descomenta
  `ELECTRON_OZONE_PLATFORM_HINT` en `devenv.nix`.
