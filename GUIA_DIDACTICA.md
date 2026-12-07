# Guía didáctica — instalador de programas de edición de vídeo (Windows y Linux)

Esta guía explica **qué hace cada paso**, no solo qué comando copiar. Está disponible también en [inglés](GUIA_DIDACTICA_EN.md) y [asturiano](GUIA_DIDACTICA_AST.md).

## 0. Antes de empezar

- El proyecto instala **programas gratuitos o de código abierto** desde fuentes oficiales.
- Nunca pide claves, cracks ni deshabilitar antivirus.
- Los programas libres no requieren cuenta; las tiendas oficiales pueden pedirla.
- Necesitas permisos de administrador/sudo solo para instalar paquetes.

**Conceptos que aprenderás:** gestor de paquetes, `winget`, enlaces oficiales, simulación (dry-run), confirmación interactiva y espejo Git bidireccional.

## 1. Obtener el código

```bash
git clone https://github.com/BENDER35/sc_video_editing_win_lin.git
cd sc_video_editing_win_lin
```

Si no tienes git, puedes descargar el ZIP de la pestaña *Releases*.

## 2. Ver el catálogo (sin instalar nada)

```bash
chmod +x install_video_editing.sh
./install_video_editing.sh --list --lang es
```

Verás una tabla con `ID`, `NOMBRE`, `TIPO` y `NOTA`. El **ID** es lo que usarás para instalar, por ejemplo `kdenlive` o `kdenlive`.

Prueba también el diagnóstico del entorno:

```bash
./install_video_editing.sh --check --lang es
```

Te dirá qué gestor de paquetes detectó (`apt`, `dnf`, `pacman`, `zypper`), si hay `sudo` y `flatpak`.

## 3. Simular la instalación (dry-run)

Antes de cambiar el sistema, **siempre simula**:

```bash
./install_video_editing.sh --dry-run --install kdenlive,shotcut --lang es
```

Verás líneas como:

```text
MODO SIMULACIÓN (--dry-run): no se harán cambios.
  $ apt-get install -y kdenlive
  $ flatpak install -y flathub org.shotcut.Shotcut
```

El símbolo `$` representa una orden que **no se ha ejecutado**. Cuando estés de acuerdo, quita `--dry-run`.

## 4. Instalar en Linux

```bash
./install_video_editing.sh --install kdenlive,shotcut,handbrake --lang es
```

El script:

1. Detecta tu distribución y gestor de paquetes.
2. Muestra el plan y pide confirmación (`s` / `n`).
3. Instala paquetes nativos con `sudo apt/dnf/pacman/zypper`.
4. Si no hay paquete nativo, prueba con Flatpak desde Flathub.
5. Para programas sin paquete nativo, abre el enlace oficial o usa Flatpak desde Flathub.
6. Escribe un registro en `/tmp/video_editing_installer_linux.log`.

Para instalar todo el catálogo:

```bash
./install_video_editing.sh --all --yes --lang es
```

`--yes` responde automáticamente que sí. Úsalo solo cuando ya hayas revisado el plan con `--dry-run`.

### Notas por programa

- **Kdenlive**: Edición de vídeo, libre. Se instala desde tu repositorio o Flatpak.
- **Shotcut**: Edición de vídeo, libre (Flatpak). Se instala desde tu repositorio o Flatpak.
- **HandBrake**: Conversión de vídeo, libre. Se instala desde tu repositorio o Flatpak.

## 5. Instalar en Windows

Abre **PowerShell** (no hace falta administrador para consultar; sí para winget si tu política lo pide).

Si PowerShell bloquea scripts locales, permite solo scripts propios:

```powershell
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
```

Después:

```powershell
cd .\sc_video_editing_win_lin
.\install_video_editing.ps1 -List -Lang es
.\install_video_editing.ps1 -All -DryRun -Yes -Lang es
.\install_video_editing.ps1 -Install kdenlive,shotcut,winget -Lang es
```

El script en Windows:

1. Comprueba si existe `winget` (`Get-Command winget`).
2. Instala lanzadores con `winget install --id ... --exact --accept-package-agreements`.
3. Instala los lanzadores oficiales con `winget install --id Microsoft.AppInstaller` y `winget install --id Microsoft.WindowsStore`.
4. Abre los sitios oficiales de los programas libres para descargar su instalador.
5. Guarda el registro en `%TEMP%\video_editing_installer_windows.log`.

> Si `winget` no aparece, instala **App Installer** desde Microsoft Store y vuelve a ejecutar el script.

**Prueba multiplataforma:** puedes ejecutar la versión de Windows en Linux con `pwsh -File install_video_editing.ps1 -All -DryRun -Yes`. El modo simulación no llama a `winget` ni abre ventanas, así que sirve para verificar el script sin un equipo Windows.

## 6. Interpretar la salida

| Mensaje | Significado | Acción |
|---------|-------------|--------|
| `OK` | Herramienta detectada | Ninguna |
| `NO` | Herramienta ausente | Instalar App Installer o Flathub |
| `AVISO` | Paso no completado (falta gestor o paquete no disponible) | Seguir el enlace que se muestra |
| `Error` | ID inválido o fallo del instalador | Revisar el registro y volver a intentar |

El código de salida es `0` si todo fue bien, `1` si hubo un error y `2` si los argumentos son incorrectos.

## 7. Resolución de problemas

- **«Permission denied» en Linux:** ejecuta `chmod +x install_video_editing.sh`.
- **«No hay paquete conocido»:** usa el enlace oficial que muestra el script o instala Flatpak.
- **Un enlace oficial no abre:** comprueba el navegador y vuelve a intentarlo.
- **winget no encontrado:** Microsoft Store → *App Installer*.
- **PowerShell bloquea el script:** usa `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` o ejecuta `powershell -ExecutionPolicy Bypass -File .\install_video_editing.ps1`.
- **El espejo no empuja:** revisa los secretos `GITLAB_TOKEN` (GitHub) y `GH_TOKEN` (GitLab) y las ramas protegidas.

## 8. Desinstalación

Usa el gestor de paquetes/tienda de siempre:

```bash
sudo apt remove kdenlive          # ejemplo Debian/Ubuntu
```

```powershell
winget uninstall --id <IdDeWinget>
```

En Windows: *Configuración → Aplicaciones → selecciona el programa → Desinstalar*.

## 9. Espejo bidireccional (GitHub ⇄ GitLab)

1. GitHub → GitLab: cada `push` dispara la GitHub Action `mirror-to-gitlab.yml`, que usa `GITLAB_TOKEN`.
2. GitLab → GitHub: cada `push` dispara el pipeline `mirror_to_github` en `.gitlab-ci.yml`, que usa `GH_TOKEN`.
3. `scripts/mirror.sh` compara los SHA antes de empujar: si una rama divergió, **se niega a hacer force-push** y avisa.
4. Los commits con `[mirror-skip]` en el mensaje no se replican, para evitar bucles.

Comprobación manual:

```bash
bash scripts/mirror.sh --to gitlab --verify
bash scripts/mirror.sh --to github --verify
```

## 10. Ejercicios propuestos

1. Simula instalar solo `shotcut` en inglés y compara la salida con la versión en asturiano.
2. Añade un programa libre al catálogo de ambos scripts con su ID y URL oficial.
3. Crea un commit con `[mirror-skip]` en el mensaje y comprueba que no se replica.
4. Ejecuta `make test` y explica qué valida cada prueba.


## Apéndice: Windows

1. Instala WSL2 con `wsl --install` y trabaja desde la distro Ubuntu.
2. Para sincronizar espejos desde PowerShell, define `GITLAB_TOKEN` o `GH_TOKEN` y ejecuta el `.ps1` correspondiente en `scripts/`.
3. Comprueba el resultado con `git status` y con `git ls-remote` en ambas plataformas.


## Apéndice: Android

1. Instala Termux desde F-Droid (no desde Google Play) y ejecuta `pkg update && pkg install git openssh`.
2. Clona el repositorio y entra en él: `git clone <url> && cd <repo>`.
3. Para sincronizar espejos desde el móvil, define `GITLAB_TOKEN` o `GH_TOKEN` y ejecuta `scripts/mirror-to-gitlab.termux.sh` o `scripts/mirror-to-github.termux.sh`.
4. Verifica con `git status`, `git ls-remote` y comprobando que los cambios aparecen en la otra plataforma.


## Apéndice: versión Windows (.NET)

1. Instala el SDK de .NET 10 y abre PowerShell en `dotnet/MirrorNet`.
2. Compila con `dotnet publish -c Release -r win-x64 --self-contained false`.
3. Define `GITLAB_TOKEN` o `GH_TOKEN` y ejecuta `MirrorNet.exe --to=gitlab` o `--to=github`.
4. El programa comprueba cada código de salida de `git` y avisa si falla algo.
