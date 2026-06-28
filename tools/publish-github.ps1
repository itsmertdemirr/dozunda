[CmdletBinding()]
param(
    [string]$Owner = 'itsmertdemirr',
    [string]$RepositoryName = 'dozunda',
    [ValidateSet('public', 'private')]
    [string]$Visibility = 'public',
    [string]$Description = 'Dozunda - Flutter ile gelistirilmis, offline-first ilac takip ve hatirlatma uygulamasi.',
    [switch]$SkipValidation,
    [switch]$ForceExistingRepository,
    [switch]$CreateRelease
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Write-Step {
    param([string]$Message)
    Write-Host "`n==> $Message" -ForegroundColor Cyan
}

function Write-Success {
    param([string]$Message)
    Write-Host "[OK] $Message" -ForegroundColor Green
}

function Refresh-ProcessPath {
    $machine = [Environment]::GetEnvironmentVariable('Path', 'Machine')
    $user = [Environment]::GetEnvironmentVariable('Path', 'User')
    $env:Path = "$machine;$user"

    $commonPaths = @(
        "$env:ProgramFiles\Git\cmd",
        "$env:ProgramFiles\GitHub CLI",
        "${env:ProgramFiles(x86)}\Git\cmd",
        "${env:ProgramFiles(x86)}\GitHub CLI"
    )
    foreach ($path in $commonPaths) {
        if ($path -and (Test-Path $path) -and -not (($env:Path -split ';') -contains $path)) {
            $env:Path = "$env:Path;$path"
        }
    }
}

function Ensure-WindowsCommand {
    param(
        [Parameter(Mandatory = $true)][string]$CommandName,
        [Parameter(Mandatory = $true)][string]$WingetId,
        [Parameter(Mandatory = $true)][string]$DisplayName
    )

    if (Get-Command $CommandName -ErrorAction SilentlyContinue) {
        Write-Success "$DisplayName bulundu."
        return
    }

    $winget = Get-Command winget -ErrorAction SilentlyContinue
    if (-not $winget) {
        throw "$DisplayName bulunamadi ve WinGet kullanilamiyor. Once $DisplayName kurun, sonra scripti yeniden calistirin."
    }

    Write-Step "$DisplayName kuruluyor"
    & winget install --id $WingetId --source winget --accept-package-agreements --accept-source-agreements
    if ($LASTEXITCODE -ne 0) {
        throw "$DisplayName kurulumu basarisiz oldu. WinGet cikis kodu: $LASTEXITCODE"
    }

    Refresh-ProcessPath
    if (-not (Get-Command $CommandName -ErrorAction SilentlyContinue)) {
        throw "$DisplayName kuruldu ancak bu terminal PATH degisikligini goremedi. Pencereyi kapatip GITHUBA_YAYINLA.cmd dosyasini yeniden acin."
    }
    Write-Success "$DisplayName kuruldu."
}

function Invoke-Checked {
    param(
        [Parameter(Mandatory = $true)][string]$Command,
        [Parameter(ValueFromRemainingArguments = $true)][string[]]$Arguments
    )

    # Windows PowerShell, yerel programlar stderr'e yazi yazdiginda
    # ErrorActionPreference=Stop nedeniyle komutun cikis kodunu kontrol etmeden
    # NativeCommandError firlatabilir. Cikis kodunu kendimiz yonetiyoruz.
    $previousPreference = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        & $Command @Arguments
        $exitCode = $LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = $previousPreference
    }

    if ($exitCode -ne 0) {
        throw "Komut basarisiz oldu: $Command $($Arguments -join ' ') (cikis kodu: $exitCode)"
    }
}

function Invoke-Probe {
    param(
        [Parameter(Mandatory = $true)][string]$Command,
        [Parameter(ValueFromRemainingArguments = $true)][string[]]$Arguments
    )

    $previousPreference = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $output = @(& $Command @Arguments 2>&1)
        $exitCode = $LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = $previousPreference
    }

    return [PSCustomObject]@{
        ExitCode = $exitCode
        Output = $output
    }
}

function Test-AllowedRepositoryPath {
    param([string]$Path)

    # Sadece gercek './' yol on ekini kaldir. TrimStart('./') kullanmak
    # .gitignore, .github ve .fvmrc gibi nokta ile baslayan guvenli
    # dosya adlarindaki noktayi da silerek yanlis pozitif uretir.
    $normalized = $Path.Replace('\\', '/')
    while ($normalized.StartsWith('./')) {
        $normalized = $normalized.Substring(2)
    }
    $normalized = $normalized.TrimStart('/')
    $allowedDirectories = @(
        'lib', 'android', 'ios', 'test', '.github', 'docs', 'tools'
    )
    $allowedFiles = @(
        'pubspec.yaml', 'pubspec.lock', 'analysis_options.yaml', '.metadata',
        '.gitignore', '.gitattributes', '.fvmrc', 'README.md', 'CHANGELOG.md',
        'PRIVACY.md', 'SECURITY.md', 'LICENSE', 'CONTRIBUTING.md',
        'GITHUBA_YAYINLA.cmd'
    )

    if ($allowedFiles -contains $normalized) {
        return $true
    }
    foreach ($directory in $allowedDirectories) {
        if ($normalized -eq $directory -or $normalized.StartsWith("$directory/")) {
            return $true
        }
    }
    return $false
}

try {
    $projectRoot = Split-Path -Parent $PSScriptRoot
    Set-Location $projectRoot

    Write-Host 'Dozunda GitHub yayinlama araci' -ForegroundColor Magenta
    Write-Host "Proje: $projectRoot"
    Write-Host "Hedef:  https://github.com/$Owner/$RepositoryName"

    Refresh-ProcessPath
    Ensure-WindowsCommand -CommandName 'git' -WingetId 'Git.Git' -DisplayName 'Git'
    Ensure-WindowsCommand -CommandName 'gh' -WingetId 'GitHub.cli' -DisplayName 'GitHub CLI'

    if (-not $SkipValidation) {
        if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
            throw 'Flutter PATH uzerinde bulunamadi. Flutter terminal komutlarinda calisir hale geldikten sonra yeniden deneyin veya -SkipValidation kullanin.'
        }

        Write-Step 'Flutter bagimliliklari cozuluyor'
        Invoke-Checked flutter pub get

        Write-Step 'Statik analiz calistiriliyor'
        Invoke-Checked flutter analyze --no-fatal-infos

        Write-Step 'Testler calistiriliyor'
        Invoke-Checked flutter test
        Write-Success 'Flutter kalite kontrolleri tamamlandi.'
    }
    else {
        Write-Host '[UYARI] Flutter analiz ve testleri atlandi.' -ForegroundColor Yellow
    }

    Write-Step 'GitHub hesabi dogrulaniyor'

    # GH_TOKEN/GITHUB_TOKEN, GitHub CLI'nin Windows kimlik kasasinda saklanan
    # tarayici oturumundan daha onceliklidir. Sinirli bir PAT depo olusturma
    # yetkisini engelleyebilecegi icin bu interaktif yayin aracinda yalnizca
    # proses kapsaminda temizlenir; kullanicinin kalici ayarlari degistirilmez.
    $clearedTokenNames = @()
    foreach ($tokenName in @('GH_TOKEN', 'GITHUB_TOKEN')) {
        if (Test-Path "Env:$tokenName") {
            Remove-Item "Env:$tokenName" -ErrorAction SilentlyContinue
            $clearedTokenNames += $tokenName
        }
    }
    if ($clearedTokenNames.Count -gt 0) {
        Write-Host "[UYARI] Ortam tokenlari bu yayin islemi icin devre disi birakildi: $($clearedTokenNames -join ', ')" -ForegroundColor Yellow
        Write-Host '[BILGI] GitHub CLI kimlik kasasindaki tarayici oturumu kullanilacak.' -ForegroundColor DarkGray
    }

    # Yalnizca aktif hesabi kontrol et. Gecersiz, pasif eski hesaplar bu
    # kontrolun basarisiz sayilmasina neden olmamali.
    $authStatus = Invoke-Probe gh auth status --active --hostname github.com
    if ($authStatus.ExitCode -ne 0) {
        Write-Host 'GitHub CLI oturumu bulunamadi veya gecersiz. Tarayici ile giris baslatiliyor.' -ForegroundColor Yellow
        Write-Host 'Tarayicida itsmertdemirr hesabini secin ve yetkilendirmeyi tamamlayin.' -ForegroundColor Yellow
        Invoke-Checked gh auth login --hostname github.com --git-protocol https --web --scopes repo,workflow
        $authStatus = Invoke-Probe gh auth status --active --hostname github.com
    }

    # CI dosyasi .github/workflows altinda oldugu icin kayitli OAuth
    # oturumunda workflow kapsamini garanti et.
    $authText = (($authStatus.Output | ForEach-Object { $_.ToString() }) -join "`n")
    if ($authText -notmatch '(?i)(^|[^a-z])workflow([^a-z]|$)') {
        Write-Host 'GitHub Actions dosyasini yayinlamak icin workflow yetkisi ekleniyor.' -ForegroundColor Yellow
        Invoke-Checked gh auth refresh --hostname github.com --scopes workflow --clipboard
    }

    Invoke-Checked gh auth setup-git

    $userProbe = Invoke-Probe gh api user --jq .login
    if ($userProbe.ExitCode -ne 0) {
        Write-Host 'Kayitli GitHub oturumu API erisimi saglamiyor. Yeniden giris yapiliyor.' -ForegroundColor Yellow
        Invoke-Checked gh auth login --hostname github.com --git-protocol https --web
        Invoke-Checked gh auth setup-git
        $userProbe = Invoke-Probe gh api user --jq .login
    }

    $authenticatedOwner = (($userProbe.Output | ForEach-Object { $_.ToString() }) -join '').Trim()
    if ($userProbe.ExitCode -ne 0 -or [string]::IsNullOrWhiteSpace($authenticatedOwner)) {
        $details = (($userProbe.Output | ForEach-Object { $_.ToString() }) -join "`n").Trim()
        throw "GitHub kullanici adi okunamadi. GitHub CLI girisini kontrol edin.`n$details"
    }

    if ($authenticatedOwner -ine $Owner) {
        $switchProbe = Invoke-Probe gh auth switch --hostname github.com --user $Owner
        if ($switchProbe.ExitCode -eq 0) {
            $userProbe = Invoke-Probe gh api user --jq .login
            $authenticatedOwner = (($userProbe.Output | ForEach-Object { $_.ToString() }) -join '').Trim()
        }
    }

    if ($authenticatedOwner -ine $Owner) {
        throw "Aktif GitHub hesabi '$authenticatedOwner'. Hedef hesap '$Owner'. Komut satirinda 'gh auth login --hostname github.com --web' calistirip $Owner hesabi ile giris yapin."
    }
    Write-Success "GitHub hesabi: $authenticatedOwner"

    Write-Step 'Yerel Git deposu hazirlaniyor'
    if (-not (Test-Path '.git')) {
        Invoke-Checked git init
    }
    Invoke-Checked git branch -M main

    $gitNameProbe = Invoke-Probe git config user.name
    $gitName = (($gitNameProbe.Output | ForEach-Object { $_.ToString() }) -join '').Trim()
    if ($gitNameProbe.ExitCode -ne 0 -or [string]::IsNullOrWhiteSpace($gitName)) {
        Invoke-Checked git config user.name 'Mert Demir'
    }

    $gitEmailProbe = Invoke-Probe git config user.email
    $gitEmail = (($gitEmailProbe.Output | ForEach-Object { $_.ToString() }) -join '').Trim()
    if ($gitEmailProbe.ExitCode -ne 0 -or [string]::IsNullOrWhiteSpace($gitEmail)) {
        Invoke-Checked git config user.email 'itsmertdemirr@users.noreply.github.com'
    }

    # Onceki index durumunu temizle; yalnizca guvenli yayin listesi eklenir.
    $resetProbe = Invoke-Probe git reset --mixed
    if ($resetProbe.ExitCode -ne 0) {
        $resetDetails = (($resetProbe.Output | ForEach-Object { $_.ToString() }) -join "`n").Trim()
        throw "Git indexi hazirlanamadi.`n$resetDetails"
    }

    $publishPaths = @(
        'lib', 'android', 'ios', 'test', '.github', 'docs', 'tools',
        'pubspec.yaml', 'pubspec.lock', 'analysis_options.yaml', '.metadata',
        '.gitignore', '.gitattributes', '.fvmrc', 'README.md', 'CHANGELOG.md',
        'PRIVACY.md', 'SECURITY.md', 'LICENSE', 'CONTRIBUTING.md',
        'GITHUBA_YAYINLA.cmd'
    )

    foreach ($path in $publishPaths) {
        if (Test-Path $path) {
            Invoke-Checked git add -- $path
        }
    }

    $trackedFiles = @(& git ls-files)
    $unexpectedFiles = @($trackedFiles | Where-Object { -not (Test-AllowedRepositoryPath $_) })
    if ($unexpectedFiles.Count -gt 0) {
        $list = $unexpectedFiles -join "`n - "
        throw "Yayin listesi disinda Git tarafindan izlenen dosyalar bulundu:`n - $list`nGuvenlik icin yayinlama durduruldu."
    }

    $stagedFiles = @(& git diff --cached --name-only)
    if ($stagedFiles.Count -eq 0) {
        Write-Host 'Yeni commit gerektiren degisiklik bulunmadi.' -ForegroundColor Yellow
    }
    else {
        $versionMatch = Select-String -Path 'pubspec.yaml' -Pattern '^version:\s*([^+\s]+)' | Select-Object -First 1
        if (-not $versionMatch -or $versionMatch.Matches.Count -eq 0) {
            throw 'pubspec.yaml icindeki surum okunamadi.'
        }
        $version = $versionMatch.Matches[0].Groups[1].Value
        Invoke-Checked git commit -m "release: Dozunda v$version"
        Write-Success "Commit olusturuldu: Dozunda v$version"
    }

    $fullRepository = "$Owner/$RepositoryName"
    $remoteUrl = "https://github.com/$fullRepository.git"

    Write-Step 'GitHub deposu kontrol ediliyor'
    $repositoryProbe = Invoke-Probe gh repo view $fullRepository --json name
    $repositoryExists = $repositoryProbe.ExitCode -eq 0

    if (-not $repositoryExists) {
        $visibilityFlag = if ($Visibility -eq 'private') { '--private' } else { '--public' }
        Write-Step "GitHub deposu olusturuluyor: $fullRepository"
        $createProbe = Invoke-Probe gh repo create $fullRepository $visibilityFlag --source=. --remote=origin --description $Description --push
        if ($createProbe.ExitCode -ne 0) {
            $createDetails = (($createProbe.Output | ForEach-Object { $_.ToString() }) -join "`n").Trim()
            if ($createDetails -match 'Resource not accessible by personal access token|createRepository') {
                throw "GitHub depo olusturma istegi sinirli bir token tarafindan reddedildi. Script ortam tokenlarini temizlemis olsa da aktif GitHub CLI oturumunun 'repo' yetkisini yenilemesi gerekiyor. 'gh auth refresh -h github.com -s repo,workflow --clipboard' komutunu calistirip yeniden deneyin.`n$createDetails"
            }
            throw "GitHub deposu olusturulamadi.`n$createDetails"
        }
        $createProbe.Output | ForEach-Object { Write-Host $_ }
    }
    else {
        Write-Host "Depo zaten var; mevcut depo guncellenecek: $fullRepository" -ForegroundColor Yellow

        $remoteProbe = Invoke-Probe git remote get-url origin
        if ($remoteProbe.ExitCode -eq 0) {
            Invoke-Checked git remote set-url origin $remoteUrl
        }
        else {
            Invoke-Checked git remote add origin $remoteUrl
        }

        if ($ForceExistingRepository) {
            $fetchProbe = Invoke-Probe git fetch origin main --prune
            if ($fetchProbe.ExitCode -ne 0) {
                Write-Host '[UYARI] Uzak main dali henuz bulunamadi; ilk push olarak devam ediliyor.' -ForegroundColor Yellow
            }
            Invoke-Checked git push --force-with-lease -u origin main
        }
        else {
            $pushProbe = Invoke-Probe git push -u origin main
            if ($pushProbe.ExitCode -ne 0) {
                $pushDetails = (($pushProbe.Output | ForEach-Object { $_.ToString() }) -join "`n").Trim()
                throw "Mevcut depoya normal push reddedildi. Depoda farkli bir gecmis olabilir. Yeni bir depo adi kullanin veya bilincli olarak -ForceExistingRepository parametresini calistirin.`n$pushDetails"
            }
            $pushProbe.Output | ForEach-Object { Write-Host $_ }
        }
    }

    # Depo vitrini icin temel etiketler. Yetki veya API degisikligi nedeniyle basarisiz olursa yayinlamayi bozmaz.
    $topicProbe = Invoke-Probe gh repo edit $fullRepository --add-topic flutter --add-topic dart --add-topic medication-reminder --add-topic android --add-topic ios
    if ($topicProbe.ExitCode -ne 0) {
        Write-Host '[UYARI] Depo etiketleri eklenemedi; yayinlama devam ediyor.' -ForegroundColor Yellow
    }

    if ($CreateRelease) {
        $releaseMatch = Select-String -Path 'pubspec.yaml' -Pattern '^version:\s*([^+\s]+)' | Select-Object -First 1
        if (-not $releaseMatch -or $releaseMatch.Matches.Count -eq 0) {
            throw 'pubspec.yaml icindeki release surumu okunamadi.'
        }
        $releaseVersion = $releaseMatch.Matches[0].Groups[1].Value
        $tag = "v$releaseVersion"
        $releaseProbe = Invoke-Probe gh release view $tag --repo $fullRepository
        if ($releaseProbe.ExitCode -ne 0) {
            Invoke-Checked gh release create $tag --repo $fullRepository --title "Dozunda $tag" --generate-notes
            Write-Success "GitHub Release olusturuldu: $tag"
        }
    }

    Write-Success "Yayinlama tamamlandi: https://github.com/$fullRepository"
    Write-Step 'GitHub deposu tarayicida aciliyor'
    $webProbe = Invoke-Probe gh repo view $fullRepository --web
    if ($webProbe.ExitCode -ne 0) {
        Start-Process "https://github.com/$fullRepository"
    }

    exit 0
}
catch {
    Write-Host "`n[HATA] $($_.Exception.Message)" -ForegroundColor Red
    Write-Host 'Dosyalariniz silinmedi. Sorunu giderdikten sonra scripti yeniden calistirabilirsiniz.' -ForegroundColor Yellow
    exit 1
}
