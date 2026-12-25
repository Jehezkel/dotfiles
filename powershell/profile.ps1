# Shared command names for Windows PowerShell and PowerShell 7.
# Load this file from $PROFILE using dot sourcing.

# Git shortcuts aligned with the Oh My Zsh git plugin.
function gst { & git status @args }
function gss { & git status --short @args }
function gco { & git checkout @args }
function gd { & git diff @args }
function gds { & git diff --staged @args }
function gcmsg { & git commit --message @args }
function gstl { & git stash list @args }
function gsts { & git stash show --patch @args }
function gstaa { & git stash apply @args }
function gstp { & git stash pop @args }
function gstu { & git stash push --include-untracked @args }
function gmc { & git merge --continue @args }
function gma { & git merge --abort @args }

# First push of the current branch; fail safely for detached HEAD.
function gpsup {
    $branch = & git symbolic-ref --quiet --short HEAD
    if ($LASTEXITCODE -ne 0 -or -not $branch) {
        Write-Error 'Cannot push upstream: no branch is currently checked out.'
        return
    }
    & git push --set-upstream origin $branch @args
}

# Match the Zsh kubectl shortcut. Requires kubectl on PATH.
Set-Alias -Name k -Value kubectl

# Explicitly use the PowerShell clipboard cmdlet instead of clip.exe.
# Supports both pipeline input and a direct string argument.
Set-Alias -Name clip -Value Set-Clipboard
