const hre = require("hardhat");

async function main() {
    const [deployer] = await hre.ethers.getSigners();

    console.log("Deploying contracts with account:", deployer.address);
    console.log("Account balance:", (await hre.ethers.provider.getBalance(deployer.address)).toString());

    // Deploy SimpleNFT
    console.log("\n--- Deploying SimpleNFT ---");
    const SimpleNFT = await hre.ethers.getContractFactory("SimpleNFT");
    const simpleNFT = await SimpleNFT.deploy();
    await simpleNFT.waitForDeployment();
    const simpleNFTAddress = await simpleNFT.getAddress();
    console.log("SimpleNFT deployed to:", simpleNFTAddress);

    // Deploy DynamicMetadata
    console.log("\n--- Deploying DynamicMetadata ---");
    const DynamicMetadata = await hre.ethers.getContractFactory("DynamicMetadata");
    const dynamicMetadata = await DynamicMetadata.deploy();
    await dynamicMetadata.waitForDeployment();
    const dynamicMetadataAddress = await dynamicMetadata.getAddress();
    console.log("DynamicMetadata deployed to:", dynamicMetadataAddress);

    // Deploy PromoCodePattern
    console.log("\n--- Deploying PromoCodePattern ---");
    const PromoCodePattern = await hre.ethers.getContractFactory("PromoCodePattern");
    const promoCodePattern = await PromoCodePattern.deploy();
    await promoCodePattern.waitForDeployment();
    const promoCodePatternAddress = await promoCodePattern.getAddress();
    console.log("PromoCodePattern deployed to:", promoCodePatternAddress);

    console.log("\n=== Deployment Summary ===");
    console.log("SimpleNFT:", simpleNFTAddress);
    console.log("DynamicMetadata:", dynamicMetadataAddress);
    console.log("PromoCodePattern:", promoCodePatternAddress);

    // Verify on Etherscan if not localhost
    if (hre.network.name !== "hardhat" && hre.network.name !== "localhost") {
        console.log("\nWaiting for block confirmations...");
        await new Promise(resolve => setTimeout(resolve, 30000));

        console.log("Verifying contracts on Etherscan...");

        try {
            await hre.run("verify:verify", {
                address: simpleNFTAddress,
                constructorArguments: [],
            });
        } catch (e) {
            console.log("SimpleNFT verification:", e.message);
        }

        try {
            await hre.run("verify:verify", {
                address: dynamicMetadataAddress,
                constructorArguments: [],
            });
        } catch (e) {
            console.log("DynamicMetadata verification:", e.message);
        }

        try {
            await hre.run("verify:verify", {
                address: promoCodePatternAddress,
                constructorArguments: [],
            });
        } catch (e) {
            console.log("PromoCodePattern verification:", e.message);
        }
    }
}

main()
    .then(() => process.exit(0))
    .catch((error) => {
        console.error(error);
        process.exit(1);
    });
