# Shared command names for Windows PowerShell and PowerShell 7.
# Load this file from $PROFILE using dot sourcing.

# Matches the Oh My Zsh git plugin: gst = git status.
function gst {
    & git status @args
}

# Match the Zsh kubectl shortcut. Requires kubectl on PATH.
Set-Alias -Name k -Value kubectl

# Explicitly use the PowerShell clipboard cmdlet instead of clip.exe.
# Supports both pipeline input and a direct string argument.
Set-Alias -Name clip -Value Set-Clipboard
