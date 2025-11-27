# Miden v0.12 급여 송금 테스트 리포트

> **테스트 일시**: 2025년 11월
> **Miden 버전**: miden-base v0.12.3, miden-client v0.12.0 (CLI v0.12.4)
> **네트워크**: Testnet (rpc.testnet.miden.io)

---

## 테스트 시나리오

**목적**: Miden의 Private/Public Note를 활용한 급여 송금 시스템 테스트
- Boss (Cryptopia)가 3명의 직원에게 PIA 토큰으로 급여 지급
- 프라이버시 옵션에 따른 송금 시간 비교

---

## 계정 정보

### Boss (발신자)

| 항목 | 값 |
|------|-----|
| 이름 | **Cryptopia** |
| Account ID | `0x3f6de1d90dc5b980094bd751714e91` |
| 주소 | `mtst1aqlkmcwephzmnqqff0t4zu2wjyjy9w9u_qruqqypuyph` |
| Storage Mode | Private |
| 초기 잔액 | 10,000 PIA |
| 최종 잔액 | **9,700 PIA** |

### Employees (수신자)

| 이름 | Account ID | 주소 | 수령액 |
|------|------------|------|--------|
| **Kundo** | `0x24d75a128b5c748071988eb0db88da` | `mtst1aqjdwksj3dw8fqr3nz8tpkugmg9ymddz_qruqqypuyph` | 100 PIA |
| **남킹** | `0xcb11af8f1ee14d800b7611a95c47c5` | `mtst1ar93rtu0rms5mqqtwcg6jhz8c5yl8das_qruqqypuyph` | 100 PIA |
| **N.F.BlackCow** | `0xc98d798b203d8c806cae24948272f1` | `mtst1aryc67vtyq7ceqrv4cjffqnj7yvhksjh_qruqqypuyph` | 100 PIA |

### PIA Token Faucet

| 항목 | 값 |
|------|-----|
| Faucet ID | `0xa975bbd3320e95205148aa6dcb8d6c` |
| 토큰 심볼 | PIA |
| Decimals | 8 |
| Max Supply | 1,000,000,000,000,000 |

---

## 성능 측정 결과

### 1. 송금 (Send) 시간

| 수신자 | Note Type | 금액 | 소요 시간 | Transaction ID |
|--------|-----------|------|-----------|----------------|
| Kundo | **PUBLIC** | 100 PIA | ~3초 | `0x0e1a0bf52feef4bb...` |
| 남킹 | **PRIVATE** | 100 PIA | **3초** | `0xaa09f6cb08d5c1c6...` |
| N.F.BlackCow | **PRIVATE** | 100 PIA | **3초** | `0xfd1af60c60ddbb2d...` |

### 2. 동기화 (Sync) 시간

| 작업 | 소요 시간 |
|------|-----------|
| 테스트넷 동기화 | **2초** |

### 3. Note 수령 (Consume) 시간

| 수신자 | Note Type | 소요 시간 | Transaction ID |
|--------|-----------|-----------|----------------|
| Kundo | PUBLIC | **3초** | `0x7724eddcf8cbfbdc...` |
| 남킹 | PRIVATE | **4초** | `0xeaf5d56e0a652fb1...` |
| N.F.BlackCow | PRIVATE | **3초** | `0x330f46a0a9995432...` |

---

## 성능 요약

### 전체 프로세스 시간

```
+---------------------------+---------------+------------------+
|  작업                     |  PUBLIC Note  |  PRIVATE Note    |
+---------------------------+---------------+------------------+
|  송금 (Send)              |     ~3초      |     3초          |
|  동기화 (Sync)            |          2초 (공통)               |
|  수령 (Consume)           |     3초       |     3~4초        |
+---------------------------+---------------+------------------+
|  총 end-to-end            |     ~8초      |     ~9초         |
+---------------------------+---------------+------------------+
```

### 핵심 인사이트

1. **송금 속도**: PUBLIC과 PRIVATE Note 간 송금 시간 차이 거의 없음 (~3초)
2. **수령 시간**: PRIVATE Note가 약간 더 소요될 수 있음 (3-4초)
3. **전체 처리 시간**: 급여 1건당 약 8-9초 소요
4. **프라이버시 비용**: 추가적인 프라이버시 보장에 ~1초 정도 오버헤드

---

## 프라이버시 비교

### PUBLIC Note
- 모든 네트워크 참여자가 Note 내용 확인 가능
- 투명한 거래 기록
- 급여 금액이 공개됨
- 사용 사례: 공개 보조금, 기부금, 감사가 필요한 거래

### PRIVATE Note
- 송신자와 수신자만 Note 내용 확인 가능
- 급여 금액 비공개
- 직원 프라이버시 보호
- 사용 사례: **급여 지급**, 개인 거래, 민감한 결제

---

## 결론

Miden v0.12의 급여 지급 시스템 테스트 결과:

1. **속도**: 거래당 약 3초의 빠른 처리 속도
2. **프라이버시**: PRIVATE Note로 급여 정보 완벽 보호
3. **비용**: 프라이버시를 위한 추가 시간 오버헤드 미미 (~1초)
4. **신뢰성**: 3건 모두 성공적으로 처리됨

### 권장사항

급여 지급 시 **PRIVATE Note** 사용을 권장합니다.
- 직원 간 급여 비교 방지
- 외부 관찰자로부터 회사 급여 체계 보호
- 추가 비용 최소화

---

## 테스트 명령어 기록

```bash
# 클라이언트 초기화
miden-client init --rpc-url https://rpc.testnet.miden.io

# 지갑 생성
miden-client new-wallet --name "Cryptopia"
miden-client new-wallet --name "Kundo"
miden-client new-wallet --name "남킹"
miden-client new-wallet --name "N.F.BlackCow"

# Faucet 생성 (PIA 토큰)
miden-client new-account faucet -i ~/.miden/faucet-init.toml

# 토큰 발행
miden-client mint 0xa975bbd3320e95205148aa6dcb8d6c 0x3f6de1d90dc5b980094bd751714e91 1000000000000

# PUBLIC 송금
miden-client send 0x3f6de1d90dc5b980094bd751714e91 0x24d75a128b5c748071988eb0db88da 0xa975bbd3320e95205148aa6dcb8d6c 10000000000 public

# PRIVATE 송금
miden-client send 0x3f6de1d90dc5b980094bd751714e91 0xcb11af8f1ee14d800b7611a95c47c5 0xa975bbd3320e95205148aa6dcb8d6c 10000000000 private
miden-client send 0x3f6de1d90dc5b980094bd751714e91 0xc98d798b203d8c806cae24948272f1 0xa975bbd3320e95205148aa6dcb8d6c 10000000000 private

# 동기화 및 수령
miden-client sync
miden-client consume-notes 0x24d75a128b5c748071988eb0db88da
miden-client consume-notes 0xcb11af8f1ee14d800b7611a95c47c5
miden-client consume-notes 0xc98d798b203d8c806cae24948272f1
```

---

*이 리포트는 Miden v0.12 테스트넷에서 수행된 테스트 결과입니다.*
*실제 메인넷 환경에서는 성능이 다를 수 있습니다.*
