const hre = require("hardhat");
const snarkjs = require("snarkjs");

async function main() {
  const [owner, borrower] = await hre.ethers.getSigners();

  // Attach to deployed contracts
  const verifier = await hre.ethers.getContractAt("Groth16Verifier", "0x5FbDB2315678afecb367f032d93F642f64180aa3");
  const creditScore = await hre.ethers.getContractAt("CreditScore", "0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512");
  const lendingPool = await hre.ethers.getContractAt("LendingPool", "0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0");

  console.log("=== ZK Credit Lending Flow ===\n");

  // Step 1: Deposit ETH into pool as owner (liquidity)
  console.log("1. Owner adding liquidity...");
  await lendingPool.connect(owner).deposit({ value: hre.ethers.parseEther("10") });
  console.log("   Pool balance:", hre.ethers.formatEther(await lendingPool.poolBalance()), "ETH");

  // Step 2: Borrower deposits collateral
  console.log("\n2. Borrower depositing 1 ETH collateral...");
  await lendingPool.connect(borrower).deposit({ value: hre.ethers.parseEther("1") });
  console.log("   Borrower deposit recorded.");

  // Step 3: Generate ZK proof for borrower
  console.log("\n3. Generating ZK proof (score=75, threshold=70)...");
  const { proof, publicSignals } = await snarkjs.groth16.fullProve(
    { score: 75, threshold: 70 },
    "circuits/creditScore_js/creditScore.wasm",
    "circuits/creditScore_final.zkey"
  );
  const calldata = await snarkjs.groth16.exportSolidityCallData(proof, publicSignals);
  const args = JSON.parse("[" + calldata + "]");
  console.log("   Proof generated!");

  // Step 4: Submit proof on-chain
  console.log("\n4. Submitting proof to smart contract...");
  await lendingPool.connect(borrower).submitProof(args[0], args[1], args[2], args[3]);
  console.log("   Proof accepted! Borrower is now verified.");

  // Step 5: Borrow 2x collateral (only possible with valid proof)
  console.log("\n5. Borrowing 1.5 ETH (1.5x collateral, allowed because verified)...");
  await lendingPool.connect(borrower).borrow(hre.ethers.parseEther("1.5"));
  console.log("   Borrow successful!");

  console.log("\n=== Flow Complete ===");
  console.log("Pool balance:", hre.ethers.formatEther(await lendingPool.poolBalance()), "ETH");
}

main().catch(console.error);