const hre = require("hardhat");

async function main() {
  const [deployer] = await hre.ethers.getSigners();
  console.log("Deploying with account:", deployer.address);

  // Using same address for testing — replace with your MetaMask address
  const SELLER  = "0xAe556479F0478e45525eE9Fc956Cb495C25c3AAE"; // Account 2
  const ARBITER = "0x54F50b4580e5176b595DCA3fED40aD3F2277Ee43"; // Account 3

  const Escrow = await hre.ethers.getContractFactory("Escrow");
  const escrow = await Escrow.deploy(SELLER, ARBITER);
  await escrow.waitForDeployment();

  console.log("✅ Escrow deployed to:", await escrow.getAddress());
}

main().catch((e) => { console.error(e); process.exit(1); });