# Miden Testnet Playground

Miden v0.12 테스트넷에서 진행한 실험 및 테스트 기록입니다.

## 빠른 시작

### 1. 환경 설정

```bash
# 저장소 클론
git clone https://github.com/Cryptopia-KR/miden-testnet-playground.git
cd miden-testnet-playground

# 환경 설정 (miden-client 빌드 포함)
chmod +x scripts/*.sh
./scripts/setup.sh
```

### 2. 급여 데모 실행

```bash
./scripts/demo-salary.sh
```

## 필수 요구사항

- **Rust** 1.90+ ([설치](https://rustup.rs/))
- **Git**
- 인터넷 연결 (테스트넷 접속용)

## 테스트 환경

| 항목 | 값 |
|------|-----|
| Miden Version | v0.12.3 (miden-base), v0.12.0 (miden-client) |
| Network | Testnet (rpc.testnet.miden.io) |
| Rust MSRV | 1.90 |

## 프로젝트 구조

```
miden-testnet-playground/
├── README.md                 # 이 파일
├── salary_test_report.md     # 급여 송금 테스트 상세 리포트
├── scripts/
│   ├── setup.sh              # 환경 설정 스크립트
│   └── demo-salary.sh        # 급여 데모 스크립트
└── configs/
    └── faucet-init.toml      # Faucet 설정 샘플
```

## 테스트 시나리오

### Salary Payment Demo

Boss 계정에서 직원들에게 토큰으로 급여를 지급하는 시나리오입니다.

**테스트 항목:**
- 클라이언트 초기화 및 테스트넷 연결
- 지갑 생성 (Private Storage Mode)
- 커스텀 Fungible Faucet 생성
- 토큰 발행 (Mint)
- P2ID 송금 (PUBLIC Note vs PRIVATE Note)
- 성능 측정 (송금/동기화/수령 시간)

## 주요 결과

| 작업 | PUBLIC Note | PRIVATE Note |
|------|-------------|--------------|
| 송금 (Send) | ~3초 | 3초 |
| 동기화 (Sync) | 2초 | 2초 |
| 수령 (Consume) | 3초 | 3~4초 |

**결론**: PRIVATE Note 사용 시 추가 오버헤드 미미 (~1초), 급여 지급에 PRIVATE Note 권장!

## Miden CLI 주요 명령어

```bash
# 계정 관리
miden-client account                      # 계정 목록
miden-client new-wallet --name "Name"     # 지갑 생성
miden-client account --show <ID>          # 계정 상세 (잔액 포함)

# Faucet & 토큰
miden-client new-account faucet -i <file> # Faucet 생성
miden-client mint <faucet> <target> <amt> # 토큰 발행

# 송금
miden-client send <from> <to> <faucet> <amount> public   # PUBLIC 송금
miden-client send <from> <to> <faucet> <amount> private  # PRIVATE 송금

# 동기화 & 수령
miden-client sync                         # 테스트넷 동기화
miden-client consume-notes <account>      # Note 수령
```

## PUBLIC vs PRIVATE Note

| 특성 | PUBLIC | PRIVATE |
|------|--------|---------|
| 가시성 | 모든 참여자 | 송신자/수신자만 |
| 금액 공개 | O | X |
| 사용 사례 | 투명한 거래 | 급여, 민감한 결제 |
| 속도 | 빠름 | 약간 느림 (~1초) |

## 참고 링크

- [Miden Documentation](https://docs.polygon.technology/miden/)
- [Miden Base Repository](https://github.com/0xPolygonMiden/miden-base)
- [Miden Client Repository](https://github.com/0xPolygonMiden/miden-client)

## License

MIT

---

*이 저장소는 학습 및 테스트 목적으로 작성되었습니다.*
