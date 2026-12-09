FROM archlinux:latest

ENV LANG=C.UTF-8

# Atualiza sistema, inicializa keyrings (Arch + CachyOS) e instala dependências de build
RUN pacman -Syu --noconfirm && \
    pacman -S --noconfirm --needed \
      archiso base-devel git sudo curl wget \
      clang llvm lld cmake extra-cmake-modules ninja \
      qt6-base qt6-declarative qt6-tools kwin kconfigwidgets kcmutils \
      kwindowsystem kdecoration libepoxy wayland-protocols plasma-wayland-protocols \
      sassc openssl && \
    pacman-key --init && \
    pacman-key --populate archlinux && \
    pacman-key --recv-keys F3B607488DB35A47 --keyserver keyserver.ubuntu.com && \
    pacman-key --lsign-key F3B607488DB35A47 && \
    useradd -m -G wheel -s /bin/bash builder && \
    echo "builder ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/builder && \
    chmod 440 /etc/sudoers.d/builder

WORKDIR /build
COPY build-aur-repo.sh /build/build-aur-repo.sh
RUN chmod +x /build/build-aur-repo.sh && chown -R builder:builder /build

# Pré-compila o repositório AUR local em usuário não-root
USER builder
RUN /build/build-aur-repo.sh

USER root
COPY profile /src/profile
