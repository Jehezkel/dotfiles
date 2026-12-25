# File location:
# C:\Users\Public\Documents\SharedPowerShell\profile.ps1'
## Federated proxy problem 

$browser = New-Object System.Net.WebClient
$browser.Proxy.Credentials =[System.Net.CredentialCache]::DefaultNetworkCredentials

## Posh
##[console]::InputEncoding = [console]::OutputEncoding = New-Object System.Text.UTF8Encoding
##$omp_config = Join-Path $PSScriptRoot ".\posh-settings.json"
##oh-my-posh --init --shell pwsh --config $omp_config | Invoke-Expression

## Line command prediction mode
Set-PSReadLineOption -PredictionViewStyle ListView

## init z and alias to cd
##Invoke-Expression (& { (zoxide init powershell --cmd cd | Out-String) })

## alias to fzf
##Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+f'



function gocode(){
    set-location c:\code
}

Set-Alias -name 'gcd' -value gocode



function gcAndll($path='.'){
    Set-Location $path && Get-ChildItem
}

Set-Alias -name 'gcl' -Value gcAndll
function getBranchName(){
    git rev-parse --abbrev-ref HEAD
}
## Push to review - if no parameters 
function gitReview($branchName=$(getBranchName)){
    &git push origin HEAD:refs/for/$branchName
}
Set-Alias -name grev -value gitReview

function gitHooks(){
	$gitdir=$(git rev-parse --git-dir); scp -p -O -P 29418 sbanasiewicz@gerrit.luxmed.pl:hooks/commit-msg $gitdir/hooks/
}
Set-Alias -name 'ghook' -value gitHooks
function newGBranch($branchName, $remote='origin'){
	Write-Host "Creating local branch $branchName"
	&git checkout -b $branchName
	Write-Host "Create upstream branch on remote: $remote, branch: $branchName"
	&git push -u $remote $branchName
}
Set-Alias -name 'New-GBranch' -value newGBranch
Set-Alias -name 'less' -value 'C:\Program Files\Git\Usr\bin\less.exe'
Set-Alias -name 'tig' -value 'C:\Program Files\Git\Usr\bin\tig.exe'
Set-Alias -name 'g' -value git
Set-Alias -name 'grep' -value findstr
Set-Alias -name 'll' -value "gci"

function getCurrentPath(){
	pwd | Select -expandProperty Path
}

function vsLaunch () {
[CmdletBinding()]
	param([switch]$use2022, [string] $path = $(getCurrentPath))
    $slnPath = gci -path $path -filter *.sln | select -first 1 -expandProperty FullName
    Write-Debug "Path received: $path - sln path: $slnPath"

    if (!$slnPath) { return Write-Error "Sln not found in path $path" }
  	$vs2022='C:\Program Files\Microsoft Visual Studio\2022\Professional\Common7\IDE\devenv.exe'
	$vs2026 = 'C:\Program Files\Microsoft Visual Studio\18\Professional\Common7\IDE\devenv.exe'
	$vs=$vs2026
	if($use2022 -eq $true){
		$vs = $vs2022
	}
    elevatedRunas "'$vs' -ArgumentList '$slnPath'"
}
set-alias -name 'vs' -value vsLaunch


function gstate(){
    &git status
}

Set-alias -name 'gst' -value gstate

function riderLunch($path = $(getCurrentPath)){
    $riderPath = "C:\Program Files\JetBrains\JetBrains Rider 2025.3.0.2\bin\rider64.exe"
    $slnPath = gci -path $path -filter *.sln | select -first 1 -expandProperty FullName
    $argumentPath =  $slnPath ?? $path
    write-host "$path"
    elevatedRunas "'$riderPath' -argumentlist '$argumentPath'"
}

set-alias -name rd -value riderLunch

function getGroups($accountName) {
	(New-Object System.DirectoryServices.DirectorySearcher("(&(objectCategory=User)(samAccountName=$($accountName)))")).FindOne().GetDirectoryEntry().memberOf
}
set-alias -name Get-AdGroups -value getGroups
function execSqlFromFolder($filePath){
	gci $filePath | Select -ExpandProperty FullName | % {sqlcmd -S m000w00sql014\DD01 -i $_ -I}
}

set-alias -name Start-SqlMigrations -value execSqlFromFolder

## g branchstack
## Value can be
## null
## single element
## multi element
function getBranchStackArray(){
	[OutputType([string[]])]
	$c_separator=":"
	$branchStackValue = $env:GIT_BRANCH_STACK 
	
	$resultArray = $branchStackValue -eq $null ? 
		@() :
		$branchStackValue.Contains($c_separator) ? $branchStackValue -split $c_separator : 
		$branchStackValue
	return @($resultArray)
}
function setBranchStack($resultArray){
	$env:GIT_BRANCH_STACK = $resultArray -join $c_separator
}
function pushBranchToStack($currentBranch){
	$currArray = getBranchStackArray
	Write-host "DEBUG:"+$currArray.Count
	$currArray +=$currentBranch
	setBranchStack($currArray)
}
function popBranchStack(){
	$currArray = getBranchStackArray
	$poppedItem = $currArray[-1]
	$currArray = $currArray[0..($currArray.Count-2)]
	setBranchStack($currArray)
	return $poppedItem
}


set-alias -name 'gco' -value '&git checkout'

function packNuget($nugetCsDir = ".") {
    $csProjPath = Get-ChildItem -Path $nugetCsDir -Filter "*.csproj" | Select-Object -First 1 -ExpandProperty FullName
    $nuspecPath= Get-ChildItem -Path $nugetCsDir -Filter "*.nuspec" | Select-Object -First 1 -ExpandProperty FullName
    if (-not $nuspecPath) {
        Write-Host "Nie znaleziono pliku .csproj"
        return
    }

    $csprojContent = Get-Content $csProjPath -TotalCount 10
    $isSdkStyle = $csprojContent -match '<Project Sdk='

    $localNugetSource = "C:\LocalNugetSource"
    if (-not (Test-Path -Path $localNugetSource)) {
        New-Item -ItemType Directory -Path $localNugetSource | Out-Null
    }

    if ($isSdkStyle) {
	write-Host "Its sdkstyle using dotnet pack"
        dotnet pack $csProjPath -o $localNugetSource --configuration Release
    } else {
	Write-Host "its aspnet - using msbuild & nuget"
	&msbuild $csProjPath /t:Rebuild /p:Configuration=Debug /p:Platform=AnyCPU /p:Optimize=false /p:DebugSymbols=true /p:DebugType=full /m /v:minimal
        &nuget pack $csProjPath -OutputDirectory $localNugetSource -Properties "Configuration=Debug;Optimize=false;DebugSymbols=true;DebugType=full" -Symbols

    }

    Write-Host "Pakiet został przeniesiony do lokalnego źródła NuGet: $localNugetSource"
}


set-alias -name 'Pack-Nuget' -value packNuget
function setCredentials(){
	$Global:20creds= $(Get-Credential -username luxmed\20sbanasiewicz)
}
function getCredentials(){
	if($Global:20creds -eq $null){
		setCredentials
	}
	return $Global:20creds
}
function elevatedRunas($cmd){
	Write-host $cmd
	Start-Process -Credential $(getCredentials) powershell -ArgumentList "/c start-process -verb runas $cmd"
}
function runIIS(){
	elevatedRunas "C:\windows\system32\inetsrv\InetMgr.exe"
}
function Get-LatestPowerShellStableVersion {
    $release = Invoke-RestMethod -Uri "https://api.github.com/repos/PowerShell/PowerShell/releases/latest"
    return $release.tag_name.TrimStart('v')
}

function Update-PowerShell {
    param(
        [string]$Version
    )

    $ErrorActionPreference = 'Stop'
    $repo = 'PowerShell/PowerShell'

    if (-not $Version) {
        $Version = (gh release view --repo $repo --json tagName --jq '.tagName').TrimStart('v')
        if ($LASTEXITCODE -ne 0) {
            throw 'Nie udało się pobrać wersji.'
        }
    }

    $Version = $Version.TrimStart('v')
    $file = "PowerShell-$Version-win-x64.zip"
    $dir = Join-Path $env:TEMP "pwsh-update-$Version"
    $target = Join-Path $env:ProgramFiles "\PowerShell\7"


    New-Item -ItemType Directory -Force -Path $dir | Out-Null

    gh release download "v$Version" `
        --repo $repo `
        --pattern $file `
        --dir $dir `
        --clobber

    if ($LASTEXITCODE -ne 0) {
        throw 'Pobieranie ZIP nie powiodło się.'
    }

    $archive = Join-Path $dir $file

    New-Item -ItemType Directory -Force -Path $target | Out-Null
    Expand-Archive -Path $archive -DestinationPath $target -Force

    Write-Host "PowerShell $Version zainstalowany w $target" -ForegroundColor Green
    Write-Host "Uruchom: `"$target\pwsh.exe`""
}

Set-Alias -Name Update-PwshToStable -Value Update-PowerShell
Set-Alias -Name Get-PwshLatest -Value Get-LatestPowerShellStableVersion
set-alias -name iis -value runIIS
Set-Alias -name 'k' -value kubectl 
Write-Host "Loaded public profile" -Foreground Red
