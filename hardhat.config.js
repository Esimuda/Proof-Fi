require("@nomicfoundation/hardhat-toolbox");

module.exports = {
  solidity: {
    version: "0.8.24",
    settings: {
      evmVersion: "cancun"
    }
  },
  networks: {
    hashkey_testnet: {
      url: "https://testnet.hsk.xyz",
      chainId: 133,
      accounts: ["dbf9be6fb392293653357e5946f56c25b1a9921be9e3bb2eb272696beb3a4e2d"]
    }
  }
};