# Miden v0.12 급여 송금 테스트 리포트

> **테스트 일시**: 2025년 11월 27일
> **Miden 버전**: miden-base v0.12.3, miden-client v0.12.0 (CLI v0.12.4)
> **네트워크**: Testnet (rpc.testnet.miden.io)

---

## 테스트 시나리오

**목적**: Miden의 Private/Public Note를 활용한 급여 송금 시스템 테스트
- Boss (Cryptopia)가 3명의 직원에게 PIA 토큰으로 급여 지급
- **PRIVATE Note**: 각 직원에게 다른 금액 (3000, 2000, 1000 PIA)
- **PUBLIC Note**: 모든 직원에게 동일 금액 (100 PIA)
- 금액 크기에 따른 처리 속도 비교

---

## 계정 정보

### Boss (발신자)

| 항목 | 값 |
|------|-----|
| 이름 | **Cryptopia** |
| Account ID | `0x3f6de1d90dc5b980094bd751714e91` |
| Storage Mode | Private |

### Employees (수신자)

| 이름 | Account ID | PRIVATE 수령 | PUBLIC 수령 | 총 수령 |
|------|------------|-------------|-------------|---------|
| **Kundo** | `0x24d75a128b5c748071988eb0db88da` | 3,000 PIA | 100 PIA | **3,100 PIA** |
| **남킹** | `0xcb11af8f1ee14d800b7611a95c47c5` | 2,000 PIA | 100 PIA | **2,100 PIA** |
| **N.F.BlackCow** | `0xc98d798b203d8c806cae24948272f1` | 1,000 PIA | 100 PIA | **1,100 PIA** |

### PIA Token Faucet

| 항목 | 값 |
|------|-----|
| Faucet ID | `0xa975bbd3320e95205148aa6dcb8d6c` |
| 토큰 심볼 | PIA |
| Decimals | 8 |

---

## 테스트 1: PRIVATE Note (다른 금액)

### 송금 시간 측정

| 수신자 | 금액 | Note Type | 소요 시간 | Transaction ID |
|--------|------|-----------|-----------|----------------|
| Kundo | **3,000 PIA** | PRIVATE | **4초** | `0x967f18a55313726922ff6c00...` |
| 남킹 | **2,000 PIA** | PRIVATE | **3초** | `0xaa3096be5cd486725d97d1bd...` |
| N.F.BlackCow | **1,000 PIA** | PRIVATE | **3초** | `0xcd1f5ef49df84e6346f1f015...` |

### 결과 분석
- 3,000 PIA 송금: 4초
- 2,000 PIA 송금: 3초
- 1,000 PIA 송금: 3초

**결론: 금액 크기와 처리 속도는 무관함!** (모두 3-4초)

---

## 테스트 2: PUBLIC Note (동일 금액)

### 송금 시간 측정

| 수신자 | 금액 | Note Type | 소요 시간 | Transaction ID |
|--------|------|-----------|-----------|----------------|
| Kundo | 100 PIA | PUBLIC | **3초** | `0x40b5c1621a92caf91c3308e8...` |
| 남킹 | 100 PIA | PUBLIC | **3초** | `0xbc4671b2b7fe9848b310e66d...` |
| N.F.BlackCow | 100 PIA | PUBLIC | **4초** | `0x6b04f94ee68112daa55ad8da...` |

### 결과 분석
- 모두 100 PIA 동일 금액
- 처리 시간: 3-4초 (PRIVATE과 동일)

**결론: PUBLIC vs PRIVATE 처리 속도 차이 없음!**

---

## 동기화 및 수령

### Sync 시간
| 작업 | 소요 시간 |
|------|-----------|
| 테스트넷 동기화 | **4초** |

### Note 수령 (Consume) 시간

| 수신자 | 수령한 Note 수 | 총 금액 | 소요 시간 |
|--------|---------------|---------|-----------|
| Kundo | 2개 (PRIVATE + PUBLIC) | +3,100 PIA | **3초** |
| 남킹 | 2개 (PRIVATE + PUBLIC) | +2,100 PIA | **3초** |
| N.F.BlackCow | 2개 (PRIVATE + PUBLIC) | +1,100 PIA | **3초** |

---

## 성능 요약

### 금액별 처리 시간 비교

```
+------------------+-------------+-------------+
|      금액        |   PRIVATE   |   PUBLIC    |
+------------------+-------------+-------------+
|   100 PIA        |     -       |   3-4초     |
|  1,000 PIA       |    3초      |     -       |
|  2,000 PIA       |    3초      |     -       |
|  3,000 PIA       |    4초      |     -       |
+------------------+-------------+-------------+
```

### 핵심 인사이트

1. **금액 무관**: 100 PIA든 3,000 PIA든 처리 시간 동일 (~3-4초)
2. **Note 타입 무관**: PUBLIC과 PRIVATE 속도 차이 없음
3. **일관된 성능**: 모든 트랜잭션이 3-4초 내 완료
4. **ZK 증명 특성**: 금액이 아닌 트랜잭션 복잡도가 속도 결정

---

## 프라이버시 활용 사례

### PRIVATE Note (다른 금액)
- **사용 사례**: 급여 지급, 성과급, 보너스
- **장점**: 각 직원의 급여가 다른 직원에게 공개되지 않음
- **예시**: 연봉 협상 결과가 비밀로 유지됨

### PUBLIC Note (동일 금액)
- **사용 사례**: 일괄 수당, 식대, 교통비
- **장점**: 투명한 지급 내역 공개
- **예시**: 감사 목적으로 지급 내역 증명 가능

---

## 결론

### 테스트 결과

| 항목 | 결과 |
|------|------|
| 금액과 속도 관계 | **무관** |
| PUBLIC vs PRIVATE 속도 | **동일** |
| 평균 송금 시간 | **3-4초** |
| 평균 수령 시간 | **3초** |
| 총 처리 시간 (송금→수령) | **~10초** |

### 권장 사용법

1. **급여 지급**: PRIVATE Note 사용 (개인정보 보호)
2. **일괄 수당**: PUBLIC Note 사용 (투명성)
3. **대용량 송금**: 걱정 없이 진행 (속도 동일)

---

## 테스트 명령어 기록

```bash
# PRIVATE 송금 (다른 금액)
miden-client send -s <sender> -t <target> -a 300000000000::0xa975bbd3320e95205148aa6dcb8d6c -n private --force  # 3000 PIA
miden-client send -s <sender> -t <target> -a 200000000000::0xa975bbd3320e95205148aa6dcb8d6c -n private --force  # 2000 PIA
miden-client send -s <sender> -t <target> -a 100000000000::0xa975bbd3320e95205148aa6dcb8d6c -n private --force  # 1000 PIA

# PUBLIC 송금 (동일 금액)
miden-client send -s <sender> -t <target> -a 10000000000::0xa975bbd3320e95205148aa6dcb8d6c -n public --force   # 100 PIA

# 동기화 및 수령
miden-client sync
miden-client consume-notes -a <account_id> --force
```

---

*이 리포트는 Miden v0.12 테스트넷에서 수행된 테스트 결과입니다.*
*실제 메인넷 환경에서는 성능이 다를 수 있습니다.*
