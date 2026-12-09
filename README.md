# GlassOS — Avell A70 ION (`archiso`)

Projeto completo para gerar a imagem `.iso` UEFI bootável do **GlassOS** (`x86-64-v3`, CachyOS BORE/sched-ext, NVIDIA RTX 4060 `nvidia-open-dkms` + Intel Iris Xe, TongFang EC `tuxedo-drivers-dkms`, KDE Plasma 6 Wayland Liquid Glass).

## Como compilar a `.iso`

### Opção 1 — Linux ou WSL2 (com Docker)
```bash
chmod +x build.sh build-aur-repo.sh
./build.sh
```

### Opção 2 — Windows PowerShell (com Docker Desktop)
```powershell
.\build.ps1
```

### Opção 3 — Na nuvem (GitHub Actions)
Envie esta pasta para um repositório GitHub (público ou privado) e acione o workflow **Build GlassOS ISO (Avell A70 ION)** em **Actions → Run workflow**. Ao final, baixe o artefato `glassos-a70-iso`.

A `.iso` final será salva em `./out/glassos-a70-YYYY.MM.DD-x86_64.iso`.
