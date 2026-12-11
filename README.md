# 토스 프론트 1.5 (PLF02WH) 리니지OS 18.1 설치 기록 · 체크리스트

토스 프론트 1.5세대(**PLF02WH**, 순정 빌드 **799**)에 LineageOS 18.1을 쓰고, 카드 리더(IC)와 무선 adb까지 살린 과정을 단계별로 정리한 문서입니다.
실제로 한 대를 처음부터 끝까지 진행하면서 막힌 곳과 해결 방법을 그대로 적었습니다.

> ⚠️ 비공식 개조입니다. 순정 기능(결제)은 사라지고, 잘못 쓰면 부팅이 안 될 수 있습니다. 모든 단계는 본인 책임으로 진행하세요.
> 막히면 다음 단계로 넘어가지 말고 멈추세요. 이 문서의 주소 값은 **PLF02WH / 799 한 대에서 확인한 값**입니다.

---

## 0. 전체 흐름

```
모델·펌웨어 확인 → 준비물 → MaskROM 진입 → Loader를 RAM에 올림 → 순정 백업
→ 이미지 빌드 → 4개 이미지 쓰기(Write) → userdata 지우기 → 첫 부팅
→ (선택) 카드 리더 stty 보정 → (선택) 무선 adb
```

## 1. 체크리스트

### 받자마자
- [ ] 바닥 라벨 모델명이 **PLF02WH**인가 (PLF01WH, 2세대면 멈추고 확인)
- [ ] 순정 상태로 **인터넷(와이파이·유선)에 연결하지 않았는가** (업데이트로 막힐 수 있다는 보고)
- [ ] 펌웨어 빌드 번호 확인: 설정 → 태블릿 정보 (와이파이 화면에서 상단바를 내리면 설정 진입)

### PC 준비
- [ ] DriverAssistant v5.14 설치
- [ ] RKDevTool v2.96 압축 해제 (ZIP 안에서 실행 금지)
- [ ] Loader `rk3399_loader_v1.30.130.bin` (454,990바이트)
- [ ] 빌더(kei9327 `799` 브랜치)를 **영문 경로**에 풀기 (예: `D:\toss-builder`), 여유 공간 25GiB+
- [ ] 백업 공간 20~40GB (NTFS/exFAT)
- [ ] Android Platform-Tools(adb)

### 물건
- [ ] 12V 전용 어댑터(동봉품 권장)
- [ ] **데이터 전송되는** 마이크로 5핀 케이블, PC 본체 포트에 직결(허브 X)
- [ ] 끝이 가는 금속 핀셋

### 작업 중
- [ ] MASKROM 표시 확인 후 **바로 핀셋 뗌**
- [ ] `TestDevice` 성공, `ReadCapability`에서 `ReadLBA: Enable`
- [ ] 백업 크기 확인 + super 두 번 읽어 SHA-256 비교 + 빌더 검사 통과
- [ ] 쓰기 화면에서 **Loader 행 체크 해제**, 4개 행만
- [ ] userdata는 **EraseLBA**로만 (EraseAll 금지)
- [ ] 첫 부팅 후 화면·터치·와이파이·소리·카메라 확인

---

## 2. 모델과 펌웨어 확인 (가장 먼저)

### 모델: PLF01WH vs PLF02WH
| 모델 | 내용 |
|---|---|
| PLF00WH | 1세대. 이 문서 대상 아님 |
| PLF01WH | 겉모습은 1.5세대지만 내부는 1세대 기반이라는 보고. 접점 쇼트가 안 먹고 그냥 부팅됐다는 사례와, 02와 같다는 사례가 엇갈림. super 내용이 달라 빌드 스크립트 수정이 필요했다는 사례도 있음 |
| **PLF02WH** | 이 문서 대상. 799 빌더가 지원하는 모델 |

1.5세대를 주문했는데 01이나 2세대가 왔다는 후기가 있으니 받자마자 라벨부터 확인하세요. (출처: 디시인사이드 SUNMI 마이너 갤러리 후기 모음)

### 펌웨어: 761 이하 vs 799
| 순정 빌드 | 진입 방법 | 쓰는 이미지 | 빌더 |
|---|---|---|---|
| 761 이하 | 초기화 버튼을 누른 채 전원 → **LOADER 모드** | super 1개 | [kyseong00 빌더](https://github.com/kyseong00/toss-front-lineageos-builder) |
| **799** | 초기화 버튼 = **공장 초기화**로 바뀜 → 하단 접점 쇼트로 **MaskROM** 진입 | super, boot, vbmeta, uboot **4개** | [kei9327 빌더 `799`](https://github.com/kei9327/toss-front-lineageos-builder/tree/799) |

761보다 새 펌웨어에서는 초기화 버튼이 LOADER 진입이 아니라 기기 초기화로 동작한다고 알려져 있습니다(우리 799 기기에서는 버튼을 눌러 확인하지 않고 바로 MaskROM으로 진입했습니다). 그래서 799는 MaskROM으로 들어갑니다. MaskROM 진입 뒤 순정을 761로 내려서 기존 빌더를 쓰는 방법도 알려져 있지만(FLOVER124 가이드), 이 문서는 799 그대로 4개 이미지를 쓰는 방법만 다룹니다. 761과 799 사이 빌드(767 등)는 확인된 사례를 찾지 못했습니다.

---

## 3. 다운로드

| 항목 | 링크 |
|---|---|
| RKDevTool v2.96 | https://dl.radxa.com/tools/windows/RKDevTool_Release_v2.96_zh.zip |
| DriverAssistant v5.14 | https://dl.radxa.com/tools/windows/DriverAssitant_v5.14.zip |
| Loader v1.30.130 | https://raw.githubusercontent.com/radxa/rkbin/b25a6c897f863525bab41f8b963a615faa0d2ec1/bin/rk33/rk3399_loader_v1.30.130.bin |
| 799 빌더 | https://github.com/kei9327/toss-front-lineageos-builder/tree/799 (백업 방법: 저장소의 `BACKUP.md`) |
| Platform-Tools(adb) | https://developer.android.com/tools/releases/platform-tools |
| 카드 리더 앱 | https://github.com/AkaKSR/Toss-CardReader |
| 카드 리더 서비스 | https://github.com/AkaKSR/Toss-CardReader-Service |
| 참고 작업기 | Asata https://asata.pe.kr/912/toss-front-plf02wh-lineageos-18-1-install/ · FLOVER124 https://github.com/FLOVER124/toss-front-plf02wh-lineageos-guide |

RKDevTool이 중국어로 뜨면: 프로그램 종료 → `config.ini`의 `[Language]` 아래 `Selected=1`을 `2`로. 이 파일은 UTF-16 LE라서 메모장에서 형식을 바꾸지 말고 저장하세요.

---

## 4. STEP 1 — MaskROM 진입

1. 전원·USB를 모두 뺀 상태에서 바닥 덮개를 엽니다.
2. 기판에서 **`BOOT`** 와 **`VCC_1V8`** 표시가 있는 금색 원형 접점 두 개를 찾습니다(마이크로 5핀 포트 아래).
   - 일부 문서에는 `VCC_1V5`로 적혀 있습니다. 우리 기기 실물 표기는 **VCC_1V8**이었습니다. **기판에 적힌 글씨를 기준으로** 하세요.
3. 마이크로 5핀으로 PC와 연결합니다.
4. 핀셋으로 두 접점을 이은 **상태에서** 12V 전원을 꽂습니다. 전원은 USB-C 모양 포트, PC 통신은 마이크로 5핀 포트로 서로 다릅니다.
5. RKDevTool 하단에 **`发现一个MASKROM设备`**(영문판: `Found One MASKROM Device`), 오른쪽 칸에 `MASKROM`이 뜨면 성공 → **즉시 핀셋을 뗍니다.**
6. `LOADER`로 뜨거나 화면이 켜지면 실패입니다. 전원·USB를 모두 빼고 다시 시도합니다.

## 5. STEP 2 — Loader를 RAM에 올리기

MaskROM 인식만으로는 저장장치를 읽을 수 없습니다.

1. `高级功能`(Advanced Function) 탭 → `Boot` 칸에 `rk3399_loader_v1.30.130.bin` 지정 → `下载`(Download)
2. `测试设备`(TestDevice) 성공 확인
3. `读取Capability`(ReadCapability) → **`ReadLBA: Enable`** 확인

하단 문구가 계속 MASKROM으로 남아 있어도 `ReadLBA: Enable`이면 정상입니다. 이 Download는 RAM에만 올라가며 기기에 쓰는 작업이 아닙니다.

## 6. STEP 3 — 순정 백업 (절대 생략 금지)

`起始扇区`(Start)·`扇区数`(Count)에 값을 넣고 `导出镜像`(ExportImage)으로 하나씩 읽습니다. 읽을 때마다 `Output` 폴더의 파일을 다른 이름으로 옮겨 둡니다. 단위는 512바이트 섹터입니다.

| 파일 | Start | Count | 크기 |
|---|---|---|---|
| bootchain | `0x00000000` | `0x00008000` | 16 MiB |
| security | `0x00002000` | `0x00002000` | 4 MiB |
| uboot | `0x00004000` | `0x00002000` | 4 MiB |
| trust | `0x00006000` | `0x00002000` | 4 MiB |
| misc | `0x00008000` | `0x00002000` | 4 MiB |
| dtbo | `0x0000A000` | `0x00002000` | 4 MiB |
| vbmeta | `0x0000C000` | `0x00000800` | 1 MiB |
| boot | `0x0000C800` | `0x00014000` | 40 MiB |
| recovery | `0x00020800` | `0x0003C000` | 120 MiB |
| backup | `0x0005C800` | `0x000C0000` | 384 MiB |
| cache | `0x0011C800` | `0x000C0000` | 384 MiB |
| metadata | `0x001DC800` | `0x00008000` | 16 MiB |
| baseparameter | `0x001E4800` | `0x00000800` | 1 MiB |
| super | `0x001E5000` | `0x00400000` | 2 GiB |
| userdata | `0x005E5000` | `0x0173AFC0` | 약 11.6 GiB (개인정보, 보통 백업 안 함) |

빌더에 필요한 것: `super, boot, vbmeta, uboot, trust, bootchain` 6개. 나머지도 받아 두면 복구할 때 살 길이 됩니다(실제로 그랬습니다, 9장).

검증:
```powershell
Get-FileHash .\super.img -Algorithm SHA256
Get-FileHash .\super_verify.img -Algorithm SHA256   # 같은 값으로 한 번 더 읽은 파일
```
크기·해시가 같아도 **파일 전체가 0xCC로 찬 불량 백업** 사례가 있습니다. 빌더 검사 통과까지 확인하세요. 백업은 다른 드라이브에 사본을 둡니다.

## 7. STEP 4 — 이미지 빌드 (kei9327 빌더 `799` 브랜치)

`Build.bat`은 **kei9327/toss-front-lineageos-builder 저장소의 `799` 브랜치**에 들어 있습니다.

1. https://github.com/kei9327/toss-front-lineageos-builder 접속 → 왼쪽 위 브랜치 선택을 **`799`** 로 바꿈 → `Code` → `Download ZIP`
   - 바로 받기: https://github.com/kei9327/toss-front-lineageos-builder/archive/refs/heads/799.zip
   - 기본 브랜치나 원본 kyseong00 빌더는 super 1개만 만들어서 **799에는 맞지 않습니다.**
2. **영문 경로**에 압축 해제 (예: `D:\toss-builder`). 경로에 한글 등 영문이 아닌 글자가 있으면 빌드가 멈춥니다(백업 폴더 이름은 한글이어도 됩니다). 빌드 드라이브 여유 25GiB 이상.
3. 백업 6개(`super, boot, vbmeta, uboot, trust, bootchain`)를 `input\device799\`에 넣거나, 아무 폴더에 둔 채 4번에서 끌어다 놓습니다.
4. `Build.bat` 더블클릭 → 백업 폴더를 창에 끌어다 놓고 Enter → Google 앱 개인 사용 조건에 `Y`
5. 자동 진행 내용
   - 첫 실행 때 파이썬 3.12와 빌드 도구(avb, mkbootimg, lpunpack/lpmake 등)를 프로젝트 안 `.tools`에 받고, LineageOS 18.1 GSI(AndyYan 20240121 `arm64_bvS`)와 OpenGApps pico도 자동으로 받습니다. 따로 설치할 것 없습니다.
   - 백업이 **799 순정과 일치하는지** 검사합니다(boot·vbmeta·uboot·trust 해시, super 안 system·vendor·odm 구성). 다르면 멈춥니다. 0xCC 불량 백업도 여기서 걸립니다.
   - 이미지 생성 → 결과 검증
6. 결과: `output\build799\`
   - `super-lineage18.1-799.img`, `boot-lineage18.1-799.img`, `vbmeta-lineage18.1-799.img`, `uboot-signed-673.img`
   - `FLASHING.md`(이 기기 값으로 채운 쓰기 주소와 userdata 지우기 값), `rollback\`(되돌리기용 순정 이미지)
   - 다시 실행하면 이전 결과를 덮어쓰지 않고 새 폴더를 만듭니다. 로그는 `output\build-….log`

빌더는 PC에서 이미지만 만들고 **기기에 쓰거나 지우는 일은 하지 않습니다.** 쓰기와 userdata 지우기는 8·9장처럼 RKDevTool에서 직접 합니다.

## 8. STEP 5 — 이미지 쓰기 (Write)

`下载镜像`(Download Image) 탭 → **`强制按地址写`(Write by Address) 체크** → Loader 행은 **체크 해제** → 아래 4행만 선택 → `设备分区表`(Dev Partition)로 주소 확인 → `执行`(Run)

| 이름 | 주소(LBA) | 파일 |
|---|---|---|
| uboot | `0x00004000` | `uboot-signed-673.img` |
| vbmeta | `0x0000C000` | `vbmeta-lineage18.1-799.img` |
| boot | `0x0000C800` | `boot-lineage18.1-799.img` |
| super | `0x001E5000` | `super-lineage18.1-799.img` |

쓰는 중에는 케이블·전원을 절대 빼지 않습니다.

## 9. STEP 6 — 첫 부팅 전 userdata 지우기 (필수)

이 빌더 구성은 userdata 암호화를 쓰지 않습니다. 순정에서 쓰던 userdata가 그대로 남아 있으면 부팅이 넘어가지 않으므로, 첫 부팅 전에 userdata만 지웁니다. 쓰기 직후 기기가 재부팅됐다면:

1. 전원을 뺍니다.
2. **4장처럼 다시 쇼트해서 MaskROM 진입** → 5장처럼 Loader를 RAM에 올리고 `ReadLBA: Enable` 확인
3. `高级功能`에서 Start(`起始扇区`) `0x005E5000`, Count(`扇区数`) `0x0173AFC0` 입력 (Dev Partition에서 userdata 값을 한 번 더 확인)
4. **`擦除扇区`(영문판 `EraseLBA`)** 실행 → 성공 로그 확인
5. 전원을 다시 넣어 부팅. 첫 부팅은 오래 걸릴 수 있습니다.

> ⚠️ 바로 옆의 **`擦除所有`(EraseAll)** 은 eMMC 전체(부트 영역 포함)를 지웁니다. 우리 작업 중 실제로 이게 눌려서 기기가 MaskROM 말고는 반응이 없어졌고, 6장에서 받아 둔 **bootchain과 파티션들을 원래 주소에 다시 써서** 살렸습니다. 백업이 없었다면 끝이었습니다.

## 10. STEP 7 — 첫 부팅 후

- 설정 앱이 멍하거나 무한 루프: `adb shell cmd package compile -f -m verify com.android.settings`
- 기본 키보드에 한글 없음 → 한글 지원 키보드 APK 설치
- 구글 계정 로그인 안 함(기기 관리자/키오스크 앱을 쓸 계획이면 계정이 0개여야 함)
- Play 프로텍트가 며칠 뒤 스토어를 막는다는 보고 → 앱은 adb로 설치
- 2.4GHz 와이파이에서 블루투스가 끊긴다는 보고 → 5GHz 권장

---

## 10-1. 알려진 문제 (Known issues)

| 항목 | 증상 | 상태 |
|---|---|---|
| 카드 리더 | 카드 앱이 "리더 서비스에 연결하는 중"에서 멈춤 | 직접 겪음 · 해결 (11장) |
| 한글 키보드 | 기본 키보드에 한글 없음 | 직접 겪음 · 한글 키보드 APK adb 설치 |
| 무선 디버깅 | 개발자 옵션 무선 디버깅이 저절로 꺼짐 | 직접 겪음 · TCP 포트 고정으로 해결 (12장) |
| USB 분리 시 adb 멈춤 | 케이블을 꽂았다 빼면 adbd가 멈춰 무선도 끊김 | 직접 겪음 · 재부팅으로 우회, 근본 해결 미정 |
| 시간 | 날짜·시각이 실제와 다르게 표시 | 직접 겪음 · 수동 설정 |
| 블루투스 | 잘 못 잡고, 2.4GHz 와이파이와 같이 쓰면 끊긴다는 보고 | 미확인 · 추후 정리 (갤러리에 순정 `audio.a2dp.default.so` 이식 + 설정 패치로 고친 사례) |
| 설정 앱 | 첫 설정에서 멈추거나 반복된다는 보고 | 우리 기기는 문제없음 · 보고된 해결 명령: `adb shell cmd package compile -f -m verify com.android.settings` |
| 소리 | 설치 뒤 소리가 안 난다는 보고 | 우리 기기는 문제없음 |
| Play 스토어 | 며칠 뒤 Play 프로텍트가 스토어를 막는다는 보고 | 앱은 adb 설치 |

블루투스를 쓸 계획이면 순정 super 백업을 지우지 말고 보관하세요.

## 11. 카드 리더가 "리더 서비스에 연결하는 중"에서 멈출 때

### 증상
[AkaKSR/Toss-CardReader](https://github.com/AkaKSR/Toss-CardReader) 앱 1.3.0 + [서비스](https://github.com/AkaKSR/Toss-CardReader-Service) 1.0.2 설치 후, 화면이 "리더 서비스에 연결하는 중이에요"에서 멈춤. logcat에 `reader disconnected`가 3초마다 반복.

### 시도한 순서
1. **logcat 확인**: `ReaderService: reader disconnected`가 3초마다 반복. 앱은 계속 재연결만 시도하는 상태.
2. **포트를 오가는 바이트 기록**: 앱이 보내는 `Q`와 보안칩(SP) 응답을 로그로 받아 비교. 처음엔 로그가 멈춘 것처럼 보였는데, 같은 줄을 합쳐 주는 `uniq` 때문에 생긴 착시였습니다. 걸러내지 않고 다시 보니 **SP는 매번 응답하고 있었고, 값이 바뀌어 있었습니다.**
3. **포트 설정 확인**: 앱과 같은 `stty ... raw` 명령을 직접 실행한 뒤 `stty -a`로 보니 꺼져 있어야 할 옵션이 켜져 있었습니다. → 원인 확정.

### 원인
앱은 `/dev/ttyS3`(921600bps)를 `stty ... raw`로 설정한 뒤 SP에 `Q`를 보내고 `A`(0x41)를 기다립니다. 이 GSI에 든 **toybox 0.8.3의 stty는 `raw`를 줘도 `iuclc icrnl ixon`을 켠 채로 둡니다.** 그래서

- `41`(A) → `61`(a), 프레임 표시 `DE` → `FE`, `D1` → `F1`

로 바뀌어 들어오고, 앱은 응답이 틀렸다고 보고 연결을 끊습니다. 하드웨어 문제가 아닙니다.

확인 명령 (adb root):
```sh
am force-stop com.toss.cardapp; am force-stop com.toss.cardreader.service
/system/bin/stty -F /dev/ttyS3 921600 raw cs8 -parenb -cstopb -crtscts clocal cread -echo min 0 time 0
stty -F /dev/ttyS3 -a | grep -o "[-]*iuclc"   # "iuclc"(앞에 - 없음)가 나오면 이 버그
```

### 해결: `/system/bin/stty`를 보정 스크립트로 교체
`stty-wrapper.sh`:
```sh
#!/system/bin/sh
# toybox 0.8.3 stty "raw" turns ON iuclc/icrnl/ixon; turn them off again after a raw call.
/system/bin/toybox stty "$@"
rc=$?
dev=""; prev=""
for a in "$@"; do [ "$prev" = "-F" ] && dev="$a"; prev="$a"; done
case " $* " in
  *" raw "*)
    if [ -n "$dev" ]; then /system/bin/toybox stty -F "$dev" -iuclc -icrnl -ixon -ixoff -istrip -inlcr -igncr
    else /system/bin/toybox stty -iuclc -icrnl -ixon -ixoff -istrip -inlcr -igncr; fi ;;
esac
exit $rc
```
> 이 스크립트는 줄바꿈이 **LF**여야 합니다. Windows에서 `git clone`으로 받으면 설정에 따라 CRLF로 바뀌어 기기에서 실행되지 않을 수 있습니다. 이 저장소는 `.gitattributes`로 LF를 고정해 두었고, `Code → Download ZIP`으로 받아도 됩니다.

설치 (userdebug 빌드):
```sh
adb root
adb remount        # "Now reboot your device"가 나오면 adb reboot 후 adb root; adb remount 한 번 더
adb push stty-wrapper.sh /data/local/tmp/
adb shell "rm /system/bin/stty && cp /data/local/tmp/stty-wrapper.sh /system/bin/stty && chmod 755 /system/bin/stty && chown root:shell /system/bin/stty && chcon u:object_r:system_file:s0 /system/bin/stty"
```
카드 리더 앱을 다시 켜면 바로 연결됩니다. 재부팅해도 유지됩니다.

되돌리기: `adb root; adb remount; adb shell "rm /system/bin/stty && ln -s toybox /system/bin/stty"`

결과: 롯데·신한 VISA·유니온페이 IC 카드 읽기 성공. 유효기간이 지난 카드는 GPO가 거절돼 번호 없이 AID까지만 읽힘(카드 쪽 응답).

---

## 12. 무선 adb (케이블 없이 관리)

개발자 옵션의 "무선 디버깅"은 페어링 방식이고, 우리 기기에서는 **자동으로 꺼졌습니다.** 대신 TCP 포트를 고정했습니다.

1. USB로 먼저 연결: 개발자 옵션 → USB 디버깅 켜기 → `adb devices`
2. 포트 고정 (재부팅해도 유지):
   ```sh
   adb root
   adb shell setprop persist.adb.tcp.port 5555
   adb tcpip 5555
   ```
3. 와이파이 절전 끄기: `adb shell settings put global wifi_sleep_policy 2`
4. 기기 IP 확인: `adb shell ip addr show wlan0` → PC에서 `adb connect <IP>:5555`
5. 공유기에서 기기 IP를 DHCP 고정(예약)해 두면 편합니다.

주의
- **USB 케이블을 꽂았다 빼면 adbd가 멈춰** 무선 접속도 끊겼습니다. 케이블 없이 부팅하고, 꽂았다 뺐다면 기기를 재부팅하세요.
- `adb remount` overlay에 넣은 `/system/etc/init/*.rc`는 부팅 때 읽히지 않았습니다. 자동 실행은 init 스크립트 대신 위 `persist` 속성으로 해결했습니다.
- userdebug 빌드는 adb 인증이 꺼져 있을 수 있습니다(`ro.adb.secure=0`). **같은 와이파이의 누구나 접속 가능**하니, 설정이 끝나면 인증을 켜거나 포트를 닫으세요.

---

## 확인 환경
- 기기: 토스 프론트 1.5 PLF02WH, 순정 빌드 799
- 빌더: kei9327/toss-front-lineageos-builder `799` (커밋 276416f)
- ROM: AndyYan LineageOS 18.1 GSI 20240121 `arm64_bvS` (기기 표시 `lineage_arm64_bvS`, userdebug), toybox 0.8.3
- 작업: 2026-12, Claude(Anthropic)와 함께 진행. 하드웨어 작업은 사람이, PC 원격 조작·스크립트·원인 분석은 Claude가 맡음

## 참고·감사
- 빌더: [kyseong00](https://github.com/kyseong00/toss-front-lineageos-builder), [kei9327 799](https://github.com/kei9327/toss-front-lineageos-builder/tree/799)
- 카드 리더: [AkaKSR/Toss-CardReader](https://github.com/AkaKSR/Toss-CardReader), [Toss-CardReader-Service](https://github.com/AkaKSR/Toss-CardReader-Service)
- 작업기: [Asata](https://asata.pe.kr/912/toss-front-plf02wh-lineageos-18-1-install/), [FLOVER124](https://github.com/FLOVER124/toss-front-plf02wh-lineageos-guide), 디시인사이드 SUNMI 마이너 갤러리
