#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="/build/local-repo"
AUR_WORK="/build/aur-work"
mkdir -p "$REPO_DIR" "$AUR_WORK"

build_aur_pkg() {
    local pkg="$1"
    local virtual_provide="${2:-}"
    echo "==> Compilando pacote AUR: ${pkg}"
    rm -rf "${AUR_WORK:?}/${pkg}"
    git clone --depth=1 "https://aur.archlinux.org/${pkg}.git" "${AUR_WORK}/${pkg}"
    pushd "${AUR_WORK}/${pkg}" >/dev/null

    if [[ -n "$virtual_provide" ]]; then
        printf '\nprovides+=(%s)\n' "$virtual_provide" >> PKGBUILD
    fi

    # Compila para x86-64-v3 estrito (sem AVX-512)
    CFLAGS="-march=x86-64-v3 -O3 -pipe" \
    CXXFLAGS="-march=x86-64-v3 -O3 -pipe" \
    MAKEFLAGS="-j$(nproc)" \
    makepkg -s --noconfirm --needed --skippgpcheck

    cp -f ./*.pkg.tar.* "$REPO_DIR/"
    popd >/dev/null
}

# 1. Drivers EC TongFang (Avell A70 ION)
build_aur_pkg "tuxedo-drivers-dkms"

# 2. Shader Liquid Glass KWin (tenta kwin-effects-glass; fallback para better-blur-dx)
if ! build_aur_pkg "kwin-effects-glass" "kwin-effects-liquidglass"; then
    echo "WARN: kwin-effects-glass falhou contra o KWin atual; usando fallback kwin-effects-better-blur-dx-git"
    build_aur_pkg "kwin-effects-better-blur-dx-git" "kwin-effects-liquidglass"
fi

# 3. Ícones estilo macOS e Emojis Apple
build_aur_pkg "whitesur-icon-theme"
build_aur_pkg "ttf-apple-emoji"

# Gera banco de dados do repositório local
repo-add "${REPO_DIR}/glassos-local.db.tar.gz" "${REPO_DIR}"/*.pkg.tar.*
echo "==> Repositório local [glassos-local] pronto em ${REPO_DIR}"
