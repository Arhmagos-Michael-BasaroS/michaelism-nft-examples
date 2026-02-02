const hre = require("hardhat");

// Configuration - update these values
const CONFIG = {
    // Contract address (update after deployment)
    contractAddress: process.env.CONTRACT_ADDRESS || "0x...",

    // Metadata URI (typically IPFS)
    metadataURI: "ipfs://QmExample.../metadata.json",

    // Recipient address (defaults to deployer)
    recipient: process.env.RECIPIENT_ADDRESS || null,
};

async function main() {
    const [signer] = await hre.ethers.getSigners();
    const recipient = CONFIG.recipient || signer.address;

    console.log("Minting NFT...");
    console.log("Signer:", signer.address);
    console.log("Recipient:", recipient);
    console.log("Contract:", CONFIG.contractAddress);

    // Connect to SimpleNFT contract
    const SimpleNFT = await hre.ethers.getContractFactory("SimpleNFT");
    const contract = SimpleNFT.attach(CONFIG.contractAddress);

    // Mint NFT
    console.log("\nMinting NFT with URI:", CONFIG.metadataURI);
    const tx = await contract.mint(recipient, CONFIG.metadataURI);
    console.log("Transaction hash:", tx.hash);

    // Wait for confirmation
    const receipt = await tx.wait();
    console.log("Confirmed in block:", receipt.blockNumber);

    // Get token ID from event
    const mintEvent = receipt.logs.find(log => {
        try {
            return contract.interface.parseLog(log)?.name === "NFTMinted";
        } catch {
            return false;
        }
    });

    if (mintEvent) {
        const parsed = contract.interface.parseLog(mintEvent);
        console.log("\n=== Minting Complete ===");
        console.log("Token ID:", parsed.args.tokenId.toString());
        console.log("Owner:", parsed.args.to);
        console.log("Token URI:", parsed.args.tokenURI);
    }
}

// Promo code redemption example
async function redeemPromoCode() {
    const [signer] = await hre.ethers.getSigners();
    const promoCode = process.env.PROMO_CODE || "YOUR-PROMO-CODE";

    console.log("Redeeming promo code...");
    console.log("Signer:", signer.address);

    const PromoCodePattern = await hre.ethers.getContractFactory("PromoCodePattern");
    const contract = PromoCodePattern.attach(CONFIG.contractAddress);

    // Check if code is valid
    const [valid, expired] = await contract.isPromoCodeValid(promoCode);
    console.log("Code valid:", valid);
    console.log("Code expired:", expired);

    if (!valid) {
        console.log("Invalid promo code!");
        return;
    }

    if (expired) {
        console.log("Promo code has expired!");
        return;
    }

    // Redeem
    const tx = await contract.redeemPromoCode(promoCode);
    console.log("Transaction hash:", tx.hash);

    const receipt = await tx.wait();
    console.log("Redeemed! Block:", receipt.blockNumber);
}

// Run the appropriate function based on arguments
const action = process.argv[2] || "mint";

if (action === "redeem") {
    redeemPromoCode()
        .then(() => process.exit(0))
        .catch(error => {
            console.error(error);
            process.exit(1);
        });
} else {
    main()
        .then(() => process.exit(0))
        .catch(error => {
            console.error(error);
            process.exit(1);
        });
}
