# Dotfiles

## Zsh: macOS i Ubuntu / WSL

- `zsh/.zshrc` zawiera ustawienia wspólne i wybiera konfigurację według systemu.
- `zsh/.zshrc_aliases` zawiera wspólne aliasy, obecnie `k`.
- `zsh/.zshrc_macos` jest ładowany wyłącznie na macOS. Zawiera skróty `control`, `taskmgr`, `explorer`, `obsidian`, `clip`, `rd` i `rid`, a także lokalne ścieżki aplikacji.
- Na Linuksie można opcjonalnie umieścić własne ustawienia w `~/.zshrc_linux_local`. Plik ten nie należy do repozytorium.

Na każdym systemie sklonuj repozytorium i po zachowaniu istniejącego `~/.zshrc` utwórz symlink do `~/dotfiles/zsh/.zshrc`. Symlink jest istotny: konfiguracja odnajduje pozostałe pliki względem rzeczywistej ścieżki `.zshrc`. Wymagane narzędzia instaluj osobno; integracje Oh My Zsh, nvm, Angular CLI, Go i zoxide są ładowane tylko wtedy, gdy są dostępne.

Stary `~/.zshrc_aliases` nie jest już ładowany automatycznie. Jeśli zawiera dodatkowe własne ustawienia, przenieś wspólne do `zsh/.zshrc_aliases`, a ustawienia systemowe do właściwego pliku. Po zmianach uruchom nową sesję Zsh.

## PowerShell na Windows

W `powershell/profile.ps1` przygotowano wspólne nazwy skrótów: skróty Git zgodne z wybranymi aliasami Oh My Zsh (`gst`, `gss`, `gco`, `gpsup`, `gd`, `gds`, `gcmsg`, `gstl`, `gsts`, `gstaa`, `gstp`, `gstu`, `gmc`, `gma`) przekazują argumenty do Gita, `k` wywołuje `kubectl`, a `clip` jest aliasem `Set-Clipboard` (np. `"tekst" | clip`). `clip` ma pierwszeństwo przed systemowym `clip.exe` w tej sesji; plik wykonywalny pozostaje dostępny jako `clip.exe`. Do działania skrótów potrzebne są odpowiednio Git i kubectl w PATH. PowerShellowe `gcm`, `gl`, `gp` i `gm` pozostają bez zmian, ponieważ są wbudowanymi aliasami; użyj odpowiednio `git checkout main`, `git pull`, `git push` i `git merge`. Funkcje profilu mogą przesłonić istniejące funkcje o tych samych nazwach — przed podłączeniem porównaj je z własnym profilem Windows.

Aby włączyć ustawienia na Windows, w docelowym PowerShellu sprawdź `$PROFILE` i dodaj do istniejącego profilu poniższą linię, dostosowując ścieżkę, jeśli repozytorium jest w innym miejscu. Jeśli profil jeszcze nie istnieje, utwórz plik i katalog nadrzędny. Nie zastępuj istniejącego profilu.

```powershell
. (Join-Path $HOME 'dotfiles/powershell/profile.ps1')
```

Uruchom nową sesję. PowerShell 7 i Windows PowerShell mogą korzystać z różnych profili; sprawdź `$PROFILE` osobno w każdym używanym środowisku. Uruchamianie profili zależy od obowiązującej polityki wykonywania skryptów.

## Rider na Windows

1. Uruchom Ridera. W **Settings → Plugins** włącz **IdeaVim**. Sprawdź w **Settings → Keymap**, czy jest bazowa mapa **VSCode**. Jeśli jej brakuje, doinstaluj **VSCode Keymap**. Zamknij Ridera.
2. W PowerShellu pobierz repo przez SSH. Jeśli masz już klon, ustaw `$repo` na jego katalog i zamiast klonowania wykonaj `git -C $repo pull --ff-only`.

```powershell
$repo = Join-Path $HOME 'dotfiles'
git clone git@github.com:Jehezkel/dotfiles.git $repo
Get-ChildItem "$env:APPDATA\JetBrains" -Directory -Filter 'Rider*'
```

3. W poniższym bloku zamień **Rider2026.2** na katalog swojej wersji z wyniku ostatniej komendy. Przy niestandardowej konfiguracji wpisz jej pełną ścieżkę w `$config`. W tym samym oknie PowerShella uruchom cały blok. Zachowa istniejące pliki z końcówką `.bak-…`. Jeżeli Windows nie pozwala na symlinki, dostaniesz zwykłą kopię.

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $config = "$env:APPDATA\JetBrains\Rider2026.2"
    $vim = Join-Path $repo 'rider\.ideavimrc'
    $xml = Join-Path $repo 'rider\keymaps\VSCode copy.xml'
    $dest = Join-Path $HOME '.ideavimrc'
    $map = Join-Path $config 'keymaps\VSCode copy.xml'
    if (!(Test-Path $config -PathType Container)) { throw "Sprawdź katalog $config" }
    foreach ($src in @($vim, $xml)) {
        if (!(Test-Path $src -PathType Leaf)) { throw "Brak pliku $src" }
    }
    New-Item -ItemType Directory -Force -Path (Split-Path $map) | Out-Null
    $stamp = Get-Date -Format 'yyyyMMdd-HHmmss-fff'
    foreach ($file in @($dest, $map)) {
        if (Test-Path -LiteralPath $file) {
            Move-Item -LiteralPath $file -Destination "$file.bak-$stamp"
        }
    }
    try {
        New-Item -ItemType SymbolicLink -Path $dest -Target $vim | Out-Null
        Write-Host "IdeaVim korzysta z symlinku do $vim"
    } catch {
        if (Test-Path -LiteralPath $dest) { throw }
        Copy-Item -LiteralPath $vim -Destination $dest
        Write-Host 'IdeaVim korzysta z kopii. Po aktualizacji powtórz instalację.'
    }
    Copy-Item -LiteralPath $xml -Destination $map
    Get-Item -LiteralPath $dest, $map | Select-Object FullName, LinkType, Target
}
```

4. Uruchom Ridera. W **Settings → Keymap** wybierz **VSCode copy** i zatwierdź. W edytorze naciśnij `Esc`, potem kolejno `Space d l`. Powinno otworzyć się okno **Breakpoints**. Zamknij je przez `Esc` i sprawdź `Space m l` (zakładki).

### Debugowanie

W trybie Normal trzymaj Ctrl i wybieraj jeden z trzech sąsiednich klawiszy. Jeśli fokus został w panelu debuggera, wróć do edytora przez Esc.

| Akcja | Skrót | Alternatywa |
| --- | --- | --- |
| Step Out | `Ctrl+,` | `Space d o` |
| Step Over | `Ctrl+.` | `Space d n` |
| Step Into | `Ctrl+/` | `Space d i` |
| Dodaj lub usuń breakpoint | `Space d b` | F9 |
| Edytuj warunek | `Space d B` | |
| Lista breakpointów | `Space d l` | |
| Wycisz lub przywróć breakpointy | `Space d m` | |
| Wznów | `Space d c` | |
| Uruchom debugowanie | `Space r d` | |
| Run to Cursor | `Space r c` | |
| Zatrzymaj sesję | `Space r x` | |

Na Windows **VSCode copy** przypisuje `Ctrl+/` do komentowania. W trybie Normal IdeaVim przejmuje ten skrót dla Step Into, również poza sesją debugowania. Do komentowania linii użyj `gcc` (vim-commentary). W trybach Insert i Visual kombinacje Ctrl z przecinkiem, kropką i ukośnikiem obsługuje Rider.

### Aktualizacje i powrót do poprzednich ustawień

- Wspólny [rider/.ideavimrc](rider/.ideavimrc) rozróżnia macOS i Windows. Do przenoszenia linii służy Cmd+J/K na Macu i Alt+J/K na Windows. Na Macu `~/.ideavimrc` wskazuje na plik w repo przez symlink. Po `git pull --ff-only` przeładuj go w IdeaVim przez `:source ~/.ideavimrc`.
- [Mapy Ridera](rider/keymaps) to kopie zmian względem bazowych map VSCode. Windows używa `VSCode copy.xml`, a macOS używa `VSCode _macOS_ copy.xml`. Zmiany z GUI skopiuj z katalogu `keymaps` swojej wersji Ridera do repo przed commitem. Na Macu znajdziesz go w `~/Library/Application Support/JetBrains/Rider<wersja>/keymaps`.
- Po zmianie XML lub przy instalacji bez symlinku powtórz krok 3 po zamknięciu Ridera i ustawieniu zmiennej `$repo`. Aby cofnąć instalację, zamknij Ridera, przenieś nowe pliki na bok i przywróć oryginalne nazwy kopiom z tego samego uruchomienia.

Dokumentacja [katalogów Ridera](https://www.jetbrains.com/help/rider/Directories_Used_by_the_IDE_to_Store_Settings_Caches_Plugins_and_Logs.html) i [IdeaVim](https://github.com/JetBrains/ideavim).
