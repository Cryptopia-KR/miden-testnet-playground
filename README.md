# Miden Testnet Playground ���

Miden v0.12 테스트넷에서 진행한 실험 및 테스트 기록입니다.

## ��� Contents

| 파일 | 설명 |
|------|------|
| [salary_test_report.md](./salary_test_report.md) | 급여 송금 시스템 테스트 (PUBLIC vs PRIVATE Note 비교) |

## ��� 테스트 환경

- **Miden Version**: v0.12.3 (miden-base), v0.12.0 (miden-client)
- **Network**: Testnet (rpc.testnet.miden.io)
- **Rust MSRV**: 1.90

## ��� 테스트 시나리오

### 1. Salary Payment Demo
Boss 계정(Cryptopia)에서 3명의 직원(Kundo, 남킹, N.F.BlackCow)에게 PIA 토큰으로 급여 지급

**핵심 테스트 항목:**
- ✅ 클라이언트 초기화 및 테스트넷 연결
- ✅ 지갑 생성 (Private Storage Mode)
- ✅ 커스텀 Fungible Faucet 생성 (PIA Token)
- ✅ 토큰 발행 (Mint)
- ✅ P2ID 송금 (PUBLIC Note vs PRIVATE Note)
- ✅ 성능 측정 (송금/동기화/수령 시간)

## ��� 주요 결과

| 작업 | PUBLIC Note | PRIVATE Note |
|------|-------------|--------------|
| 송금 (Send) | ~3초 | 3초 |
| 동기화 (Sync) | 2초 | 2초 |
| 수령 (Consume) | 3초 | 3~4초 |

**결론**: PRIVATE Note 사용 시 추가 오버헤드 미미 (~1초), 급여 지급에 적합!

## ��� 참고 링크

- [Miden Documentation](https://docs.polygon.technology/miden/)
- [Miden Base Repository](https://github.com/0xPolygonMiden/miden-base)
- [Miden Client Repository](https://github.com/0xPolygonMiden/miden-client)

---

*이 저장소는 학습 및 테스트 목적으로 작성되었습니다.*
