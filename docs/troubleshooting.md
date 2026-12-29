# Windows 11 ARM64 설치와 로그인 문제

[설치 환경 및 확인 명령](../README.md) · UTM 5.0.9 · Windows 11 26H2

## 설치 화면 대신 UEFI 셸이 열릴 때

2026년 12월 17일, UTM이 가상 CD를 인식했는데도 부팅하면 `Shell>`이 표시됐다.

- [UTM의 Windows 설치 안내](https://docs.getutm.app/guides/windows/)에 따라 가상 CD에 Windows **ARM64** 설치 ISO가 연결돼 있는지 확인한다.
- 설치를 시작할 때 CD에서 부팅하려면 아무 키나 누르라는 문구가 잠깐 나타난다. 이때 가상 머신 창에서 키를 누른다.

## 설치 도중 멈출 때

2026년 12월 17일, 설치 도중 **‘Windows 11을 설치하지 못했습니다’**가 표시됐다.

- **디스크 변경** — NVMe에서는 설치 도중 멈췄다. VirtIO로 바꾸자 설치할 파티션이 보이지 않았다.
- **로그 확인** — 설치 로그에 파일 손상 경고가 있었다.
- **ISO 교체** — UTM 설정을 그대로 두고 Microsoft에서 ISO를 다시 받아 연결하자 이전에 멈추던 단계를 통과했다.

두 파일의 크기는 같았다. 처음 받은 파일의 해시를 남기지 않아 실제로 두 파일의 내용이 달랐는지는 확인하지 못했다.

### 재부팅 전에 설치 로그 확인하기

1. Windows 설치 화면에서 `Shift + F10`으로 명령 프롬프트를 연다. 맥 키보드로 단축키가 전달되지 않아 UTM의 **Send Key**를 사용했다.
2. [설치 단계별 로그 위치](https://learn.microsoft.com/ko-kr/windows-hardware/manufacture/desktop/deployment-troubleshooting-and-log-files?view=windows-11)를 확인한다. `setuperr.log`에서 오류가 발생한 시각을 찾고 `setupact.log`에서 해당 시각 전후에 진행한 작업을 확인한다.

작업 로그가 `X:\Windows\Panther`에 있는 경우 다음 명령으로 연다.

```cmd
notepad X:\Windows\Panther\setupact.log
```

파일 손상 경고가 있다면 맥에서 **실제로 UTM에 연결할 ISO**의 SHA-256을 [Microsoft에서 제공하는 같은 릴리스·언어의 값](https://www.microsoft.com/ko-kr/software-download/windows11arm64)과 대조한다.

## 로그인 버튼만 남았을 때

- **증상** — 2026년 12월 29일, 암호와 PIN 입력란이 사라졌다. ‘로그인’을 눌러도 같은 화면으로 돌아왔다.
- **시도** — Windows를 다시 시작해도 증상이 반복됐다. 마지막 정상 로그인 시점을 몰라 시스템 복원에 쓸 지점을 고르기 어려웠다.
- **결과** — Windows 재설치를 완료했다. 기존 가상 머신에서 입력란이 사라진 원인은 확인하지 못했다.

기존 설치를 유지하려면 먼저 로그인 화면에서 네트워크 연결과 다른 계정으로 로그인할 수 있는지 확인한다. [Microsoft의 로그인 문제 해결 안내](https://support.microsoft.com/ko-kr/windows/security/identity-signin/troubleshoot-problems-signing-in-to-windows)에 따르면 안전 모드에서는 계정 암호가 필요하고 PIN은 사용할 수 없다.

## 복구 환경에서 BitLocker 키를 요구할 때

기존 가상 머신은 로그인에 실패한 뒤 **Windows 복구 환경에 들어갔을 때** 키를 요구했다. 재설치 후 확인한 디스크 상태로는 당시의 암호화 상태를 판단할 수 없다.

- 조건을 충족하는 기기는 Microsoft 계정으로 처음 설정할 때 [장치 암호화가 자동으로 켜질 수 있다](https://support.microsoft.com/ko-kr/windows/security/encryption/device-encryption-in-windows).
- 개인 Microsoft 계정에 키를 보관했다면 다른 기기에서 [복구 키 목록](https://aka.ms/myrecoverykey)을 연다. 복구 화면의 **키 ID 앞 8자리**와 일치하는 항목을 찾아 [48자리 복구 키](https://support.microsoft.com/ko-kr/windows/security/encryption/find-your-bitlocker-recovery-key)를 확인한다.
- 가상 TPM은 그대로 둔다. [TPM을 끄거나 초기화하는 것 자체가 복구 키를 요구하는 원인](https://learn.microsoft.com/ko-kr/windows/security/operating-system-security/data-protection/bitlocker/recovery-overview)이 될 수 있다.

## 이미 해독된 드라이브에서 0x80310008이 나올 때

12월 29일 **재설치한 Windows**에서 `manage-bde -status C:`로 확인한 결과다.

```text
변환 상태:       완전 암호 해독됨
암호화된 비율:   0.0%
보호 상태:       보호 해제
키 보호기:       없음
```

이전 스크립트는 상태 조회에 성공하면 항상 해제 여부를 물었다. 여기서 `Y`를 입력하자 이미 해독된 드라이브에 해제를 요청해 [`0x80310008`(BitLocker가 활성화되지 않음)](https://learn.microsoft.com/en-us/windows/win32/com/com-error-codes-6)이 나왔다. 이 상태에서는 다시 켜거나 해제할 필요가 없다.

현재 [스크립트](../scripts/WindowsSetup.ps1)는 [Windows의 변환 상태 코드](https://learn.microsoft.com/en-us/windows/win32/secprov/getconversionstatus-win32-encryptablevolume)로 판단한다. 한국어의 ‘완전 암호 해독됨’과 영어의 ‘Fully Decrypted’는 모두 코드 `0`이다.

[처음 설치한 뒤 계정과 백업 확인하기](../README.md#첫-바탕-화면에서-할-일)
