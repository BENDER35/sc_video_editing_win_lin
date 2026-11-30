# sc_video_editing_win_lin

Instalador interactivu de **programes d'edición de videu recomendados** pa **Windows** y **Linux**, con documentación en **español**, **inglés** y **asturianu (bable)**, espeyu automáticu bidireicional GitHub ⇄ GitLab y una release en ZIP.

[![Espeyu GitHub → GitLab](https://github.com/BENDER35/sc_video_editing_win_lin/actions/workflows/mirror-to-gitlab.yml/badge.svg)](https://github.com/BENDER35/sc_video_editing_win_lin/actions/workflows/mirror-to-gitlab.yml)
[![Pipeline GitLab → GitHub](https://gitlab.com/BENDER_5000/sc_video_editing_win_lin/badges/main/pipeline.svg)](https://gitlab.com/BENDER_5000/sc_video_editing_win_lin/-/pipelines)

- GitHub: <https://github.com/BENDER35/sc_video_editing_win_lin>
- GitLab: <https://gitlab.com/BENDER_5000/sc_video_editing_win_lin>

## Principios

- **Namás fontes llexítimes**: repositorios de la distro, Flathub, tiendes oficiales y webs de proyeutos llibres.
- **Nun s'usen cracks nin claves nin repositorios pirata**.
- **Nada s'instala ensin confirmación**: usa `--dry-run` / `-DryRun` pa ver el plan primero.
- **Idempotente**: executalu otra vuelta nun duplica les instalaciones.

## Catálogu

| ID | Programa | Tipu | Linux | Windows |
|----|------|------|-------|---------|
| `kdenlive` | Kdenlive | Llibre | Paquete / Flatpak | Descarga oficial |
| `shotcut` | Shotcut | Llibre | Paquete / Flatpak | Descarga oficial |
| `handbrake` | HandBrake | Llibre | Paquete / Flatpak | Descarga oficial |
| `winget` | App Installer (winget) | Lanzador | Xestor de paquetes | winget `Microsoft.AppInstaller` |
| `store` | Microsoft Store | Lanzador | Xestor de paquetes | winget `Microsoft.WindowsStore` |

## Entamu rápido

### Linux

```bash
git clone https://github.com/BENDER35/sc_video_editing_win_lin.git
cd sc_video_editing_win_lin
chmod +x install_video_editing.sh
./install_video_editing.sh --list --lang ast
./install_video_editing.sh --dry-run --install kdenlive,shotcut --lang ast
./install_video_editing.sh --install kdenlive,shotcut --lang ast
```

Opciones: `--list`, `--check`, `--install ID[,ID...]`, `--all`, `--dry-run`, `--yes`, `--lang es|en|ast`, `--help`.

### Windows

PowerShell (5.1 o 7+):

```powershell
.\install_video_editing.ps1 -List -Lang ast
.\install_video_editing.ps1 -All -DryRun -Yes -Lang ast
.\install_video_editing.ps1 -Install kdenlive,shotcut,winget -Lang ast
```

Opciones: `-List`, `-Check`, `-Install ID[,ID...]`, `-All`, `-DryRun`, `-Yes`, `-Lang es|en|ast`, `-Version`, `-Help`.

> En Windows el script usa `winget` pa los lanzadores y abre los enllaces oficiales de cada programa. Si nun hai `winget`, instala **App Installer** dende Microsoft Store.

## Pruebes

```bash
make test          # bash -n + pruebes Linux + pruebes PowerShell (pwsh)
make lint          # shellcheck (si tá disponible)
```

La batería de PowerShell (`tests/test_windows.ps1`) executase con `pwsh` y comprueba el catálogu, la simulación, los idiomes, los parámetros y los códigos de salida.

## Espeyu bidireicional

| Direición | Mecanismu | Secretu necesariu |
|-----------|-----------|-------------------|
| GitHub → GitLab | GitHub Actions `.github/workflows/mirror-to-gitlab.yml` | `GITLAB_TOKEN` (secretu del repositoriu en GitHub) |
| GitLab → GitHub | GitLab CI `.gitlab-ci.yml` | `GH_TOKEN` (variable CI/CD en GitLab) |

`scripts/mirror.sh` empuja rames y etiquetes **sin `--force`**, refuga divergencies y evita bucles col marcador `[mirror-skip]`. Modu verificación:

```bash
bash scripts/mirror.sh --to gitlab --verify
bash scripts/mirror.sh --to github --verify
```

## Documentación

- [Guía didáctica (español)](GUIA_DIDACTICA.md)
- [Guía didáctica (inglés)](GUIA_DIDACTICA_EN.md)
- [Guía didáctica (asturianu)](GUIA_DIDACTICA_AST.md)
- [README (español)](README.md)
- [README (inglés)](README_EN.md)
- [Notes de la release](RELEASE_NOTES.md)

## Llicencia

MIT. Los programes y servicios pertenecen a los sos autores; esti proyeutu namás automatiza enllaces ya instaladores oficiales.
