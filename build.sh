#!/usr/bin/env bash
set -euo pipefail

IMAGE_NAME="glassos-archiso-builder:latest"
OUT_DIR="$(pwd)/out"
mkdir -p "$OUT_DIR"

echo "==> 1/2 Construindo imagem Docker e compilando repositório local [glassos-local]..."
docker build -t "$IMAGE_NAME" .

echo "==> 2/2 Executando mkarchiso em container privilegiado..."
docker run --rm --privileged \
  -v "${OUT_DIR}:/out" \
  "$IMAGE_NAME" \
  bash -euo pipefail -c '
    rm -rf /build/profile /build/work
    cp -a /src/profile /build/profile

    AIROOT="/build/profile/airootfs"

    # Cria usuário live/persistente "glass" (UID 1000, senha padrão: glass)
    HASH=$(openssl passwd -6 "glass")
    cat > "${AIROOT}/etc/passwd" <<EOF
root:x:0:0:root:/root:/usr/bin/bash
glass:x:1000:1000:GlassOS User:/home/glass:/usr/bin/bash
EOF
    cat > "${AIROOT}/etc/shadow" <<EOF
root:${HASH}:19800:0:99999:7:::
glass:${HASH}:19800:0:99999:7:::
EOF
    cat > "${AIROOT}/etc/group" <<EOF
root:x:0:root
wheel:x:998:glass
audio:x:995:glass
video:x:986:glass
input:x:994:glass
gamemode:x:980:glass
glass:x:1000:
EOF
    cat > "${AIROOT}/etc/gshadow" <<EOF
root:::root
wheel:::glass
audio:::glass
video:::glass
input:::glass
gamemode:::glass
glass:!::
EOF

    # Gera locale pt_BR.UTF-8 no chroot da ISO
    mkdir -p "${AIROOT}/etc"
    echo "pt_BR.UTF-8 UTF-8" > "${AIROOT}/etc/locale.gen"
    echo "en_US.UTF-8 UTF-8" >> "${AIROOT}/etc/locale.gen"

    # Habilita serviços systemd via symlinks no filesystem Linux nativo
    WANTS="${AIROOT}/etc/systemd/system/multi-user.target.wants"
    SYSD="${AIROOT}/etc/systemd/system"
    mkdir -p "$WANTS" "${SYSD}/sleep.target.wants"

    ln -sf /usr/lib/systemd/system/sddm.service "${SYSD}/display-manager.service"
    ln -sf /usr/lib/systemd/system/NetworkManager.service "${WANTS}/NetworkManager.service"
    ln -sf /usr/lib/systemd/system/bluetooth.service "${WANTS}/bluetooth.service"
    ln -sf /usr/lib/systemd/system/thermald.service "${WANTS}/thermald.service"
    ln -sf /usr/lib/systemd/system/power-profiles-daemon.service "${WANTS}/power-profiles-daemon.service"
    ln -sf /usr/lib/systemd/system/ananicy-cpp.service "${WANTS}/ananicy-cpp.service"
    ln -sf /usr/lib/systemd/system/scx.service "${WANTS}/scx.service"
    ln -sf /etc/systemd/system/glass-persist.service "${WANTS}/glass-persist.service"

    ln -sf /usr/lib/systemd/system/nvidia-suspend.service "${SYSD}/sleep.target.wants/nvidia-suspend.service"
    ln -sf /usr/lib/systemd/system/nvidia-hibernate.service "${SYSD}/sleep.target.wants/nvidia-hibernate.service"
    ln -sf /usr/lib/systemd/system/nvidia-resume.service "${SYSD}/sleep.target.wants/nvidia-resume.service"

    # Garante permissões de execução nos scripts
    chmod 755 "${AIROOT}"/usr/local/bin/*

    # Executa mkarchiso
    mkarchiso -v -w /build/work -o /out /build/profile
  '

echo "==> ISO gerada com sucesso em: ${OUT_DIR}/"
ls -lh "$OUT_DIR"/*.iso
