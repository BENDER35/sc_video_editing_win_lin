# Guía didáctica — instalador de programes d'edición de videu (Windows y Linux)

Esta guía esplica **qué fai cada pasu**, non namás qué comandu copiar. Tamién ta en [español](GUIA_DIDACTICA.md) y [inglés](GUIA_DIDACTICA_EN.md).

## 0. Antes d'empezar

- El proyeutu instala **programes gratuitos o de códigu abiertu** dende fontes oficiales.
- Nunca pide claves nin cracks nin desactivar l'antivirus.
- Los programes llibres nun riquen cuenta; les tiendes oficiales puen pidila.
- Los permisos d'alministrador/sudo namás fan falta pa instalar paquetes.

**Conceptos que vas aprender:** xestor de paquetes, `winget`, enllaces oficiales, simulación (dry-run), confirmación interactiva y espeyu Git bidireicional.

## 1. Consiguir el códigu

```bash
git clone https://github.com/BENDER35/sc_video_editing_win_lin.git
cd sc_video_editing_win_lin
```

Si nun tienes git, descarga'l ZIP de la pestaña *Releases*.

## 2. Ver el catálogu (ensin instalar nada)

```bash
chmod +x install_video_editing.sh
./install_video_editing.sh --list --lang ast
```

Vas ver una tabla con `ID`, `NOME`, `TIPU` y `NOTA`. L'**ID** ye lo que uses pa instalar, por exemplu `kdenlive` o `kdenlive`.

Prueba tamién el diagnósticu del entornu:

```bash
./install_video_editing.sh --check --lang ast
```

Dícite qué xestor de paquetes detectó (`apt`, `dnf`, `pacman`, `zypper`) y si hai `sudo` y `flatpak`.

## 3. Simular la instalación (dry-run)

Antes de camudar el sistema, **siempre simula**:

```bash
./install_video_editing.sh --dry-run --install kdenlive,shotcut --lang ast
```

Vas ver llinies como:

```text
MODO SIMULACIÓN (--dry-run): nun se van facer cambeos.
  $ apt-get install -y kdenlive
  $ flatpak install -y flathub org.shotcut.Shotcut
```

El símbolu `$` marca una orde que **nun s'executó**. Cuando te pongas d'alcuerdu, quita `--dry-run`.

## 4. Instalar en Linux

```bash
./install_video_editing.sh --install kdenlive,shotcut,handbrake --lang ast
```

El script:

1. Detecta la distro y el xestor de paquetes.
2. Muestra'l plan y pide confirmación (`s` / `n`).
3. Instala paquetes nativos con `sudo apt/dnf/pacman/zypper`.
4. Si nun hai paquete nativu, prueba con Flatpak dende Flathub.
5. Pa programes ensin paquete nativu, abre l'enllaz oficial o usa Flatpak dende Flathub.
6. Escribe un rexistru en `/tmp/video_editing_installer_linux.log`.

Pa instalar tol catálogu:

```bash
./install_video_editing.sh --all --yes --lang ast
```

`--yes` responde automáticamente que sí. Úsalu namás dempués de revisar el plan con `--dry-run`.

### Notes por programa

- **Kdenlive**: Edición de videu, llibre. Instálase dende'l repositoriu o Flatpak.
- **Shotcut**: Edición de videu, llibre (Flatpak). Instálase dende'l repositoriu o Flatpak.
- **HandBrake**: Conversión de videu, llibre. Instálase dende'l repositoriu o Flatpak.

## 5. Instalar en Windows

Abre **PowerShell** (non fai falta alministrador pa consultar; sí pa winget si la política lo pide).

Si PowerShell bloquea los scripts locales, permite namás los propios/remotos con firma:

```powershell
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
```

Dempués:

```powershell
cd .\sc_video_editing_win_lin
.\install_video_editing.ps1 -List -Lang ast
.\install_video_editing.ps1 -All -DryRun -Yes -Lang ast
.\install_video_editing.ps1 -Install kdenlive,shotcut,winget -Lang ast
```

El script en Windows:

1. Comprueba si esiste `winget` (`Get-Command winget`).
2. Instala lanzadores con `winget install --id ... --exact --accept-package-agreements`.
3. Instala los lanzadores oficiales con `winget install --id Microsoft.AppInstaller` y `winget install --id Microsoft.WindowsStore`.
4. Abre les webs oficiales de los programes llibres pa descargar l'instalador.
5. Guarda'l rexistru en `%TEMP%\video_editing_installer_windows.log`.

> Si nun apaez `winget`, instala **App Installer** dende Microsoft Store y vuelve a executar el script.

**Prueba multiplataforma:** puedes executar la versión de Windows en Linux con `pwsh -File install_video_editing.ps1 -All -DryRun -Yes`. El modo simulación nun llama a `winget` nin abre ventanes, asina que sirve pa verificar el script ensin un equipu Windows.

## 6. Interpretar la salida

| Mensaxe | Significáu | Aición |
|---------|------------|--------|
| `OK` | Ferramienta detectada | Nenguna |
| `NO` | Ferramienta ausente | Instalar App Installer o Flathub |
| `AVISU` | Pasu non completáu (falta xestor o paquete non disponible) | Siguir l'enllaz que se muestra |
| `Error` | ID inválidu o fallu del instalador | Revisar el rexistru y volver a intentar |

Los códigos de salida son `0` si tou foi bien, `1` si hubo un error y `2` si los argumentos son incorrectos.

## 7. Resolución de problemes

- **«Permission denied» en Linux:** executua `chmod +x install_video_editing.sh`.
- **«Nun hai paquete conocíu»:** usa l'enllaz oficial que muestra'l script o instala Flatpak.
- **Un enllaz oficial nun abre:** comprueba'l navegador y vuelve a intentar.
- **winget nun s'atopa:** Microsoft Store → *App Installer*.
- **PowerShell bloquea'l script:** usa `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` o `powershell -ExecutionPolicy Bypass -File .\install_video_editing.ps1`.
- **El espeyu nun empuja:** revisa los secretos `GITLAB_TOKEN` (GitHub) y `GH_TOKEN` (GitLab) y les rames protexíes.

## 8. Desinstalación

Usa'l xestor de paquetes/tienda de siempre:

```bash
sudo apt remove kdenlive          # exemplu Debian/Ubuntu
```

```powershell
winget uninstall --id <IdDeWinget>
```

En Windows: *Configuración → Aplicaciones → selecciona'l programa → Desinstalar*.

## 9. Espeyu bidireicional (GitHub ⇄ GitLab)

1. GitHub → GitLab: cada `push` dispara la GitHub Action `mirror-to-gitlab.yml`, que usa `GITLAB_TOKEN`.
2. GitLab → GitHub: cada `push` dispara la xera `mirror_to_github` en `.gitlab-ci.yml`, que usa `GH_TOKEN`.
3. `scripts/mirror.sh` compara los SHA enantes d'empujar: si una rama divergió, **-refuga force-push** y avisa.
4. Los commits con `[mirror-skip]` nel mensaxe non se repliquen, pa evitar bucles.

Verificación manual:

```bash
bash scripts/mirror.sh --to gitlab --verify
bash scripts/mirror.sh --to github --verify
```

## 10. Exercicios propuestos

1. Simula instalar namás `shotcut` n'inglés y compara la salida cola versión n'asturianu.
2. Añade un programa llibre al catálogu de dambos scripts col so ID y URL oficial.
3. Crea un commit con `[mirror-skip]` nel mensaxe y comprueba que non se replica.
4. Executa `make test` y esplica qué valida cada prueba.


## Apéndiz: Windows

1. Instala WSL2 con `wsl --install` y trabaya dende la distro Ubuntu.
2. Pa sincronizar espeyos dende PowerShell, define `GITLAB_TOKEN` o `GH_TOKEN` y executa’l `.ps1` correspondiente en `scripts/`.
3. Comprueba’l resultáu con `git status` y `git ls-remote` en dambes plataformes.


## Apéndiz: Android

1. Instala Termux dende F-Droid (non de Google Play) y executa `pkg update && pkg install git openssh`.
2. Clona’l repositoriu: `git clone <url> && cd <repo>`.
3. Pa sincronizar espeyos dende’l móvil, define `GITLAB_TOKEN` o `GH_TOKEN` y executa `scripts/mirror-to-gitlab.termux.sh` o `scripts/mirror-to-github.termux.sh`.
4. Comprueba con `git status`, `git ls-remote` y viendo los cambios na otra plataforma.


## Apéndiz: versión de Windows (.NET)

1. Instala’l SDK de .NET 10 y abre PowerShell en `dotnet/MirrorNet`.
2. Compila con `dotnet publish -c Release -r win-x64 --self-contained false`.
3. Define `GITLAB_TOKEN` o `GH_TOKEN` y executa `MirrorNet.exe --to=gitlab` o `--to=github`.
4. El programa comprueba cada códigu de salida de `git` y avisa si da fallu daqué.
