#!/bin/sh
# macOS: sh scripts/check-iso.sh FILE.iso [EXPECTED_SHA256]
set -eu
message() {
    case "${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}" in
        ko*) printf '%s\n' "$1" ;;
        *)   printf '%s\n' "$2" ;;
    esac
}

if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
    message '사용법: sh scripts/check-iso.sh ISO경로 [공식_SHA256]' \
            'Usage: sh scripts/check-iso.sh FILE.iso [EXPECTED_SHA256]' >&2
    exit 2
fi
if [ ! -f "$1" ] || [ ! -r "$1" ] || [ ! -s "$1" ]; then
    message '파일 경로와 크기, 읽기 권한을 확인하세요.' 'Check file path, size and read access.' >&2
    exit 2
fi
if [ "$#" -eq 2 ]; then
    if [ "${#2}" -ne 64 ] || ! printf '%s\n' "$2" | LC_ALL=C grep -Eq '^[0-9A-Fa-f]{64}$'; then
        message '공식 SHA-256은 64자리 16진수여야 합니다.' 'Expected 64 hexadecimal digits.' >&2
        exit 2
    fi
    expected=$(printf '%s' "$2" | tr 'A-F' 'a-f')
fi

if ! result=$(shasum -a 256 < "$1"); then
    message 'SHA-256 계산 실패' 'Could not calculate SHA-256.' >&2
    exit 2
fi
actual=${result%% *}
printf 'SHA-256  %s\n' "$actual"
if [ "$#" -eq 1 ]; then
    message '계산만 완료했습니다. 공식 값과 대조하세요.' 'Calculated only. Compare with the official value.'
elif [ "$actual" = "$expected" ]; then
    message '일치합니다.' 'Match.'
else
    message '불일치. 릴리스, 언어, 파일을 다시 확인하세요.' 'Mismatch. Check release, language and file.' >&2
    exit 1
fi
