import hre from "hardhat";

async function main() {
  // 1. 테스트용 계정 가져오기 (기업 주소, 전문가 주소)
  const [client, expert] = await hre.ethers.getSigners();

  console.log("🚀 AuditLab 테스트 시작...");

  // 2. 컨트랙트 배포
  const AuditLab = await hre.ethers.getContractFactory("AuditLab");
  const auditLab = await AuditLab.deploy();
  await auditLab.deployed();
  console.log(`✅ 컨트랙트 배포 완료: ${auditLab.address}`);

  // -----------------------------------------------------------
  // 3. 진단 요청 테스트 (requestAudit)
  // -----------------------------------------------------------
  console.log("\n[단계 1] 기업이 진단을 요청하며 1 ETH를 예치합니다...");
  const fee = hre.ethers.utils.parseEther("1.0"); // 1 ETH

  // 기업(client)의 지갑으로 함수 호출
  const requestTx = await auditLab
    .connect(client)
    .requestAudit(expert.address, { value: fee });
  await requestTx.wait();

  let auditData = await auditLab.getAudit(1);
  console.log(
    `📌 진단 생성됨 - ID: ${auditData.id}, 상태: ${auditData.status} (0: Pending)`,
  );

  // -----------------------------------------------------------
  // 4. 보고서 제출 및 정산 테스트 (submitReport)
  // -----------------------------------------------------------
  console.log("\n[단계 2] 전문가가 보고서를 제출하고 정산을 받습니다...");
  const reportHash = "IPFS_HASH_ABC_123_XYZ"; // 가짜 보고서 지문

  // 전문가(expert)의 지갑으로 함수 호출
  const submitTx = await auditLab.connect(expert).submitReport(1, reportHash);
  await submitTx.wait();

  auditData = await auditLab.getAudit(1);
  console.log(`📌 진단 완료 - 상태: ${auditData.status} (2: Completed)`);
  console.log(`📌 저장된 보고서 해시: ${auditData.reportHash}`);

  // -----------------------------------------------------------
  // 5. 결과 확인
  // -----------------------------------------------------------
  const expertBalance = await hre.ethers.provider.getBalance(expert.address);
  console.log(
    `\n💰 전문가의 최종 잔액: ${hre.ethers.utils.formatEther(
      expertBalance,
    )} ETH`,
  );
  console.log("\n✨ 모든 로직이 정상 작동합니다!");
}

main().catch((error) => {
  console.error("❌ 테스트 중 에러 발생:", error);
  process.exitCode = 1;
});
