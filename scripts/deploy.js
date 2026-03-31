const hre = require("hardhat");

async function main() {
  console.log("Deploying ProofFi Protocol...\n");

  // Deploy Verifier
  const Verifier = await hre.ethers.getContractFactory("Groth16Verifier");
  const verifier = await Verifier.deploy();
  await verifier.waitForDeployment();
  console.log("Verifier deployed to:", await verifier.getAddress());

  // Deploy CreditScore
  const CreditScore = await hre.ethers.getContractFactory("CreditScore");
  const creditScore = await CreditScore.deploy();
  await creditScore.waitForDeployment();
  console.log("CreditScore deployed to:", await creditScore.getAddress());

  // Deploy ReputationNFT
  const ReputationNFT = await hre.ethers.getContractFactory("ReputationNFT");
  const reputationNFT = await ReputationNFT.deploy();
  await reputationNFT.waitForDeployment();
  console.log("ReputationNFT deployed to:", await reputationNFT.getAddress());

  // Deploy InterestRateModel
  const InterestRateModel = await hre.ethers.getContractFactory("InterestRateModel");
  const interestRateModel = await InterestRateModel.deploy();
  await interestRateModel.waitForDeployment();
  console.log("InterestRateModel deployed to:", await interestRateModel.getAddress());

  // Deploy Liquidator
  const Liquidator = await hre.ethers.getContractFactory("Liquidator");
  const liquidator = await Liquidator.deploy();
  await liquidator.waitForDeployment();
  console.log("Liquidator deployed to:", await liquidator.getAddress());

  // Deploy LendingPool with all addresses
  const LendingPool = await hre.ethers.getContractFactory("LendingPool");
  const lendingPool = await LendingPool.deploy(
    await creditScore.getAddress(),
    await verifier.getAddress()
  );
  await lendingPool.waitForDeployment();
  console.log("LendingPool deployed to:", await lendingPool.getAddress());

  console.log("\n=== ProofFi Deployment Complete ===");
  console.log({
    verifier: await verifier.getAddress(),
    creditScore: await creditScore.getAddress(),
    reputationNFT: await reputationNFT.getAddress(),
    interestRateModel: await interestRateModel.getAddress(),
    liquidator: await liquidator.getAddress(),
    lendingPool: await lendingPool.getAddress(),
  });
}

main().catch(console.error);