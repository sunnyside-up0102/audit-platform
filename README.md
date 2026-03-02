AuditLab: Decentralized Audit Escrow System
본 프로젝트는 기업 진단 서비스의 신뢰 문제를 해결하기 위해 이더리움 스마트 컨트랙트 기반의 에스크로 및 자동 정산 로직을 구현한 모델입니다.
수수료 예치부터 전문가의 보고서 제출, 자동 대금 지급까지의 전 과정을 온체인에서 무신뢰 방식으로 처리합니다.

Problem Statement
기존 진단 서비스는 전문가의 보고서 제출 후 수수료 지급 지연이나 미지급, 또는 보고서의 사후 조작과 같은 신뢰 리스크가 존재합니다. AuditLab은 조건 충족 시 즉시 정산이 이뤄지는 원자적 거래를 실현합니다.

핵심 설계

1. 데이터 구조 및 상태 관리
   Audit Struct: 진단 ID, 의뢰 기업, 담당 전문가, 예치 수수료, 보고서 해시, 진행 상태를 하나의 바구니로 관리하여 데이터의 무결성을 보장합니다.
   Mapping Storage: mapping(uint256 => Audit)을 사용하여 수많은 진단 데이터를 효율적으로 저장하고 ID 기반의 빠른 조회를 지원합니다.

2. 보안 및 검증 로직 (Modifiers)
   단순한 함수 실행을 넘어 엄격한 권한 분리를 적용했습니다.

onlyExpert: 매핑된 데이터상의 담당 전문가 주소와 msg.sender를 대조하여 인가되지 않은 제3자의 보고서 제출을 원천 차단합니다.
inStatus: Pending 상태에서만 보고서 제출이 가능하도록 상태 전이 규칙을 강제하여 중복 정산이나 로직 오류를 방지합니다.

3. 에스크로 및 자동 정산
   requestAudit: 기업이 전문가를 지정하며 수수료(ETH)를 송금하면, 해당 자금은 컨트랙트에 안전하게 잠깁니다.
   submitReport: 전문가는 보고서의 지문(Hash)을 제출함과 동시에, 컨트랙트에 예치된 수수료를 즉시 자신의 지갑으로 정산받습니다(call 함수를 통한 이더 전송).

검증 데이터
Hardhat 시뮬레이션을 통해 확인된 결과입니다.
[Case A] 정상 시나리오 (Success)
기업 A가 1 ETH 예치하며 진단 요청 -> 전문가 B가 보고서 제출
결과: 컨트랙트 잔액 0 ETH 확인 및 전문가 B의 잔액이 1 ETH 증가함.

[Case B] 권한 침해 방어 (Defense)
지정되지 않은 주소(해커)가 submitReport 호출 시도
결과: Only the assigned expert... 메시지와 함께 트랜잭션 즉시 되돌림(Revert).

Quick Start

# 의존성 설치 (버전 충돌 방지)

npm install --legacy-peer-deps

# 서버 실행

npx hardhat node

# 컨트랙트 컴파일

npx hardhat compile

# 로직 시뮬레이션 테스트 실행

npx hardhat run scripts/test-audit.js --network localhost
