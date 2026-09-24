{ pkgs, lib, config, ... }:

let
  # Electron/Chromium runtime libraries needed by the prebuilt `electron`
  # binary that `npm install` downloads. On Arch Linux these are provided by
  # the host system (see the `check-electron` script below), so we document
  # the matching Arch packages instead of forcing Nix libraries into
  # LD_LIBRARY_PATH (which can conflict with the host glibc on Arch).
  archElectronPackages = [
    "nss" "nspr" "at-spi2-core" "cups" "libdrm" "mesa"
    "gtk3" "glib2" "alsa-lib" "libxkbcommon" "libx11" "libxcb"
    "libxcomposite" "libxdamage" "libxext" "libxfixes" "libxrandr"
    "pango" "cairo" "expat" "dbus" "systemd-libs"
  ];
in {
  # https://devenv.sh/basics/
  env = {
    # Uncomment if Electron picks the wrong display backend on Wayland.
    # ELECTRON_OZONE_PLATFORM_HINT = "auto";
    #
    # Uncomment if Electron fails to start inside a container or with a
    # hardened kernel (do not use this on a normal desktop).
    # ELECTRON_DISABLE_SANDBOX = "1";
  };

  # Reproducible Node.js toolchain (pinned LTS).
  languages.javascript = {
    enable = true;
    package = pkgs.nodejs_22;
    npm.enable = true;
    # We manage node_modules explicitly via the `setup` script below rather
    # than running npm install on every shell entry.
    npm.install.enable = false;
    # Keep the shell lean; TypeScript is already an npm devDependency.
    lsp.enable = false;
  };

  packages = [
    pkgs.git
  ];

  # https://devenv.sh/scripts/
  scripts.setup.exec = ''
    npm install
  '';

  scripts.dev.exec = ''
    npm run dev
  '';

  scripts.build.exec = ''
    npm run build
  '';

  scripts.lint.exec = ''
    npm run lint
  '';

  scripts.check-electron.exec = ''
    ELECTRON_BIN="node_modules/electron/dist/electron"

    if [ ! -f "$ELECTRON_BIN" ]; then
      echo "Electron is not installed yet." >&2
      echo "Run: setup" >&2
      exit 1
    fi

    # Use the host (Arch) loader so system libraries under /usr/lib are found.
    # Nix's `ldd` resolves against the Nix store only and reports false negatives.
    LDD="/usr/bin/ldd"
    if [ ! -x "$LDD" ]; then
      LDD="$(command -v ldd)"
    fi

    missing=$("$LDD" "$ELECTRON_BIN" 2>/dev/null | awk '/not found/ {print $1}' | sort -u)

    if [ -n "$missing" ]; then
      echo "Missing Electron runtime libraries:" >&2
      echo "$missing" >&2
      echo >&2
      echo "Install the required packages on Arch Linux:" >&2
      echo "  sudo pacman -S --needed ${lib.concatStringsSep " " archElectronPackages}" >&2
      exit 1
    fi

    echo "OK: all Electron runtime libraries are present."
  '';

  # https://devenv.sh/processes/
  processes = {
    dev.exec = "npm run dev";
  };

  # https://devenv.sh/basics/
  enterShell = ''
    echo "MPass (local password manager) development environment"
    echo "  setup          -> npm install (first time only)"
    echo "  dev            -> npm run dev (Vite + Electron)"
    echo "  build          -> npm run build (electron-builder)"
    echo "  lint           -> npm run lint"
    echo "  check-electron -> verify Electron runtime libraries"
  '';
}
