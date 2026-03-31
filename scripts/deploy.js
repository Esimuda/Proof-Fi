import snarkjs from "snarkjs";
import fs from "fs";

async function generateProof(score) {
  const input = {
    score: score,
    threshold: 70
  };

  const { proof, publicSignals } = await snarkjs.groth16.fullProve(
    input,
    "circuits/creditScore_js/creditScore.wasm",
    "circuits/creditScore_final.zkey"
  );

  console.log("Proof generated!");
  console.log("Public signals:", publicSignals);

  const calldata = await snarkjs.groth16.exportSolidityCallData(proof, publicSignals);
  console.log("\nCalldata for smart contract:");
  console.log(calldata);

  fs.writeFileSync("circuits/proof.json", JSON.stringify({ proof, publicSignals }, null, 2));
  console.log("\nProof saved to circuits/proof.json");
}

// Test with score of 75 (should pass, >= 70)
generateProof(75).catch(console.error);