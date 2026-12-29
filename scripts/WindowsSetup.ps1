#Requires -Version 5.1
#Requires -RunAsAdministrator
# 기본 실행은 상태 조회만 한다. -Setup은 계정 설정을 열고, 복호화 전에는 별도로 확인한다.
param([switch]$Setup)

$ErrorActionPreference = 'Stop'
$ko = (Get-UICulture).TwoLetterISOLanguageName -eq 'ko'
function Get-SetupText($Korean, $English) {
    if ($ko) { $Korean } else { $English }
}

$drive = $env:SystemDrive
if ($env:OS -ne 'Windows_NT' -or $drive -notmatch '^[A-Z]:$') {
    throw (Get-SetupText 'Windows 안에서 실행하세요.' 'Run inside Windows.')
}

# 표시 문구와 암호화 비율은 판정에 쓰지 않는다.
$bde = Join-Path $env:SystemRoot 'System32\manage-bde.exe'
try {
    & $bde -status $drive
    if ($LASTEXITCODE -ne 0) { throw "manage-bde: $LASTEXITCODE" }
    $volume = Get-CimInstance -Namespace 'root\CIMV2\Security\MicrosoftVolumeEncryption' `
        -ClassName Win32_EncryptableVolume -Filter "DriveLetter='$drive'"
    $result = Invoke-CimMethod -InputObject $volume -MethodName GetConversionStatus -Arguments @{ PrecisionFactor = [uint32]0 }
    if ($result.ReturnValue -ne 0 -or $null -eq $result.ConversionStatus) {
        throw 'GetConversionStatus'
    }
    $state = $result.ConversionStatus
} catch {
    $state = $null
    Write-Warning (Get-SetupText '상태 조회 실패. 복호화를 건너뜁니다.' 'Status unavailable. Skipping decryption.')
}

if ($state -eq 0) {
    Write-Host (Get-SetupText '이미 완전 암호 해독됨. 조치 불필요.' 'Already fully decrypted. No action needed.')
} elseif ($state -eq 3) {
    Write-Host (Get-SetupText '복호화 진행 중. 나중에 다시 확인하세요.' 'Decryption in progress. Check again later.')
} elseif ($state -in 4, 5) {
    Write-Host (Get-SetupText '변환이 일시 중지되어 변경하지 않았습니다.' 'Conversion paused. No changes made.')
} elseif ($Setup -and $state -in 1, 2) {
    Write-Warning (Get-SetupText "$drive 복호화 후에는 BitLocker가 데이터를 보호하지 않습니다." "Decrypting $drive removes BitLocker protection.")
    $answer = Read-Host (Get-SetupText '복호화를 시작할까요? [y/N]' 'Start decryption? [y/N]')
    if ($answer -eq 'Y') {
        & $bde -off $drive
        if ($LASTEXITCODE -eq 0) {
            Write-Host (Get-SetupText '요청 처리됨. 나중에 변환 상태를 확인하세요.' 'Request accepted. Recheck conversion status later.')
        } else {
            Write-Warning (Get-SetupText '요청 실패. 위 오류를 확인하세요.' 'Request failed. See the error above.')
        }
    }
}

if ($Setup) { Start-Process 'ms-settings:yourinfo' }
