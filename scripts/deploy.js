import hre from "hardhat";

async function main() {
  const AuditLab = await hre.ethers.getContractFactory("AuditLab");
  const auditLab = await AuditLab.deploy();

  await auditLab.deployed();

  console.log(`✅ AuditLab 컨트랙트가 배포되었습니다!`);
  console.log(`📍 주소: ${auditLab.address}`);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
