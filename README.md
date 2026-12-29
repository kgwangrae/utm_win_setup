# UTM에서 Windows 11 ARM64 설치하기

[새로 설치](#새로-설치하거나-설치-도중-멈췄을-때) · [첫 로그인](#첫-바탕-화면에서-할-일) · [BitLocker](#bitlocker-상태-확인) · [클립보드](#맥에서-복사한-글이-붙지-않을-때)

- **Mac** · Mac Studio, M5 Max, 통합 메모리 128GB
- **가상 머신** · UTM 5.0.9, Windows 11 26H2 한국어판(ARM64, 빌드 26300 계열)
- **설치 기록** · [2026년 12월 17일 설치 실패와 ISO 교체](docs/troubleshooting.md#설치-도중-멈출-때) · [12월 29일 로그인 반복과 재설치](docs/troubleshooting.md#로그인-버튼만-남았을-때)

## 첫 바탕 화면에서 할 일

**맥에서 복사한 글이 아직 붙지 않아도 1~2단계는 Windows 설정에서 바로 할 수 있다.**

1. **디스크 암호화 확인** — 설정 → 개인 정보 및 보안 → 장치 암호화
   - 켜져 있으면 가상 머신 밖에서도 [복구 키를 찾을 수 있는지](docs/troubleshooting.md#복구-환경에서-bitlocker-키를-요구할-때) 확인한다.
   - 항목이 없거나 상태가 불분명하면 아래 [한 줄 명령](#bitlocker-상태-확인)으로 확인한다.
2. **로컬 계정으로 쓸 경우** — 설정 → 계정 → 사용자 정보 → [대신 로컬 계정으로 로그인](https://support.microsoft.com/ko-kr/accounts-billing/manage/change-from-a-local-account-to-a-microsoft-account-in-windows)
   - 기존 인증 수단으로 본인 확인을 마치고 로컬 암호를 정한다. 전환을 위해 [PIN을 새로 만들 필요는 없다](https://www.samsungsvc.co.kr/solution/1361233).
   - **대신 Microsoft 계정으로 로그인**이 보이면 이미 로컬 계정이다. 계정 전환과 디스크 암호화 해제는 별개다.
   - 전환 과정에서 로그아웃하면 새 로컬 암호로 다시 로그인한다.
3. **복사·붙여넣기 확인** — 맥에서 짧은 문장을 복사해 Windows 메모장에 붙여 넣는다.
   - 안 되면 UTM의 [클립보드 공유 설정](https://docs.getutm.app/settings-qemu/sharing/)과 [Guest Tools 설치](#맥에서-복사한-글이-붙지-않을-때)를 확인한다.
4. **재로그인과 백업** — Windows를 다시 시작해 원하는 계정으로 로그인한다. 성공하면 Windows를 완전히 종료하고 UTM의 [내보내기](https://docs.getutm.app/basics/actions/)로 `.utm` 복사본을 보관한다.

## BitLocker 상태 확인

Windows에서 **관리자 권한으로 PowerShell**을 열고 실행한다. 다른 드라이브에 설치했다면 `C:`를 해당 드라이브 문자로 바꾼다.

```powershell
manage-bde -status C:
```

**변환 상태**를 읽는다. `보호 해제`나 `0.0%`만으로는 복호화가 끝났는지 알 수 없다.

| 변환 상태 | 다음 조치 |
| --- | --- |
| 완전 암호 해독됨 · Fully Decrypted | 이미 꺼져 있다. 추가 조치가 필요 없다. |
| 암호 해독 중 · Decryption in Progress | 나중에 같은 명령으로 완료 여부를 확인한다. |
| 암호화됨 또는 암호화 중 | 복구 키를 확보한다. 중요한 자료가 있다면 암호화를 유지한다. |

이미 해독된 드라이브에서 해제를 다시 시도해 [오류 `0x80310008`이 나온 경우](docs/troubleshooting.md#이미-해독된-드라이브에서-0x80310008이-나올-때)에도 추가 조치는 필요 없다.

<details>
<summary>선택 사항 · PowerShell 파일로 상태 확인과 계정 설정 열기</summary>

[WindowsSetup.ps1](scripts/WindowsSetup.ps1)은 Windows 표시 언어에 따라 한국어 또는 영어로 안내한다. 저장소를 내려받고 최상위 폴더에서 관리자 PowerShell로 실행한다. 실행 정책으로 파일이 차단되면 위의 한 줄 명령과 Windows 설정을 사용한다.

```powershell
.\scripts\WindowsSetup.ps1
```

기본 실행은 Windows가 설치된 드라이브의 상태만 조회한다. **계정 설정도 열려면** 다음 명령을 쓴다.

```powershell
.\scripts\WindowsSetup.ps1 -Setup
```

- 암호화가 완료됐거나 진행 중일 때만 복호화 여부를 묻는다. **Enter를 누르면 유지**한다.
- `Y`를 입력하면 복호화를 요청한다. 완료되면 BitLocker의 디스크 보호가 사라진다. 보호를 복원하려면 암호화를 다시 켜고 복구 키를 새로 보관한다.
- 이미 해독됐거나 해독 중이면 묻지 않는다. 일시 중지 상태이거나 조회에 실패해도 변경하지 않는다. 계정 전환은 열린 설정 화면에서 직접 한다.

</details>

## 맥에서 복사한 글이 붙지 않을 때

1. UTM의 가상 머신 설정 → 공유에서 **클립보드 공유**가 켜져 있는지 확인한다.
2. Windows의 **내 PC**에서 UTM CD를 찾는다. 없으면 UTM 도구 막대의 CD 메뉴에서 **Install Windows Guest Tools**를 선택한다.
3. CD 안의 [`spice-guest-tools-xxx.exe`](https://docs.getutm.app/guest-support/windows/)를 실행한다. `xxx`는 버전 번호다. 설치 안내에 따라 재시작한 뒤 메모장에서 다시 확인한다.

## 새로 설치하거나 설치 도중 멈췄을 때

[Microsoft에서 ARM64 ISO](https://www.microsoft.com/ko-kr/software-download/windows11arm64)를 받는다. 맥 터미널에서 아래 경로를 실제 파일로 바꿔 실행한다.

```sh
shasum -a 256 "$HOME/Downloads/Windows.iso"
```

출력된 SHA-256을 다운로드 페이지의 **같은 릴리스·언어**에 해당하는 값과 비교한다. 다르면 설치를 멈추고 파일을 다시 확인한다.

[check-iso.sh](scripts/check-iso.sh)로 비교하려면 저장소 최상위 폴더에서 두 번째 인수를 공식 해시 64자리로 바꿔 실행한다.

```sh
sh scripts/check-iso.sh "$HOME/Downloads/Windows.iso" "공식_SHA256"
```

- **가상 머신 생성** — [UTM → 가상화 → Windows](https://docs.getutm.app/guides/windows/)에서 Windows 10 이상 설치와 드라이버 및 SPICE 도구 설치를 선택하고 ISO를 연결한다.
- **부팅·설치 실패** — [`Shell>`에서 멈출 때](docs/troubleshooting.md#설치-화면-대신-uefi-셸이-열릴-때) · [재부팅 전에 설치 로그 확인하기](docs/troubleshooting.md#재부팅-전에-설치-로그-확인하기)
