const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("SimpleNFT", function () {
    let simpleNFT;
    let owner;
    let addr1;
    let addr2;

    beforeEach(async function () {
        [owner, addr1, addr2] = await ethers.getSigners();
        const SimpleNFT = await ethers.getContractFactory("SimpleNFT");
        simpleNFT = await SimpleNFT.deploy();
        await simpleNFT.waitForDeployment();
    });

    describe("Deployment", function () {
        it("Should set the right owner", async function () {
            expect(await simpleNFT.owner()).to.equal(owner.address);
        });

        it("Should have correct name and symbol", async function () {
            expect(await simpleNFT.name()).to.equal("Simple NFT Example");
            expect(await simpleNFT.symbol()).to.equal("SNFT");
        });

        it("Should start with 0 total supply", async function () {
            expect(await simpleNFT.totalSupply()).to.equal(0);
        });
    });

    describe("Minting", function () {
        it("Should mint NFT to specified address", async function () {
            const uri = "ipfs://QmTest123";
            await simpleNFT.mint(addr1.address, uri);

            expect(await simpleNFT.ownerOf(1)).to.equal(addr1.address);
            expect(await simpleNFT.tokenURI(1)).to.equal(uri);
            expect(await simpleNFT.totalSupply()).to.equal(1);
        });

        it("Should emit NFTMinted event", async function () {
            const uri = "ipfs://QmTest456";
            await expect(simpleNFT.mint(addr1.address, uri))
                .to.emit(simpleNFT, "NFTMinted")
                .withArgs(addr1.address, 1, uri);
        });

        it("Should only allow owner to mint", async function () {
            await expect(
                simpleNFT.connect(addr1).mint(addr2.address, "ipfs://test")
            ).to.be.revertedWithCustomError(simpleNFT, "OwnableUnauthorizedAccount");
        });
    });
});

describe("DynamicMetadata", function () {
    let dynamicNFT;
    let owner;
    let addr1;

    beforeEach(async function () {
        [owner, addr1] = await ethers.getSigners();
        const DynamicMetadata = await ethers.getContractFactory("DynamicMetadata");
        dynamicNFT = await DynamicMetadata.deploy();
        await dynamicNFT.waitForDeployment();
    });

    describe("Metadata Updates", function () {
        it("Should update metadata URI", async function () {
            const initialURI = "ipfs://initial";
            const newURI = "ipfs://updated";

            await dynamicNFT.mint(addr1.address, initialURI);
            expect(await dynamicNFT.tokenURI(1)).to.equal(initialURI);
            expect(await dynamicNFT.metadataVersion(1)).to.equal(1);

            await dynamicNFT.updateMetadata(1, newURI);
            expect(await dynamicNFT.tokenURI(1)).to.equal(newURI);
            expect(await dynamicNFT.metadataVersion(1)).to.equal(2);
        });

        it("Should emit MetadataUpdated event", async function () {
            await dynamicNFT.mint(addr1.address, "ipfs://initial");

            await expect(dynamicNFT.updateMetadata(1, "ipfs://new"))
                .to.emit(dynamicNFT, "MetadataUpdated")
                .withArgs(1, "ipfs://new", 2);
        });

        it("Should batch update metadata", async function () {
            await dynamicNFT.mint(addr1.address, "ipfs://1");
            await dynamicNFT.mint(addr1.address, "ipfs://2");

            await dynamicNFT.batchUpdateMetadata(
                [1, 2],
                ["ipfs://new1", "ipfs://new2"]
            );

            expect(await dynamicNFT.tokenURI(1)).to.equal("ipfs://new1");
            expect(await dynamicNFT.tokenURI(2)).to.equal("ipfs://new2");
        });
    });
});

describe("PromoCodePattern", function () {
    let promoNFT;
    let owner;
    let addr1;
    let addr2;

    const TEST_CODE = "PROMO-TEST-123";
    const TEST_URI = "ipfs://promo-nft-metadata";

    beforeEach(async function () {
        [owner, addr1, addr2] = await ethers.getSigners();
        const PromoCodePattern = await ethers.getContractFactory("PromoCodePattern");
        promoNFT = await PromoCodePattern.deploy();
        await promoNFT.waitForDeployment();
    });

    describe("Promo Code Creation", function () {
        it("Should create promo code with hash", async function () {
            const codeHash = ethers.keccak256(ethers.toUtf8Bytes(TEST_CODE));

            await expect(promoNFT.createPromoCode(codeHash, TEST_URI, 0))
                .to.emit(promoNFT, "PromoCodeCreated")
                .withArgs(codeHash, 0);
        });

        it("Should verify code using hashCode helper", async function () {
            const calculatedHash = await promoNFT.hashCode(TEST_CODE);
            const expectedHash = ethers.keccak256(ethers.toUtf8Bytes(TEST_CODE));
            expect(calculatedHash).to.equal(expectedHash);
        });
    });

    describe("Promo Code Redemption", function () {
        beforeEach(async function () {
            const codeHash = await promoNFT.hashCode(TEST_CODE);
            await promoNFT.createPromoCode(codeHash, TEST_URI, 0);
        });

        it("Should redeem valid promo code", async function () {
            const [valid, expired] = await promoNFT.isPromoCodeValid(TEST_CODE);
            expect(valid).to.be.true;
            expect(expired).to.be.false;

            await expect(promoNFT.connect(addr1).redeemPromoCode(TEST_CODE))
                .to.emit(promoNFT, "PromoCodeRedeemed");

            expect(await promoNFT.ownerOf(1)).to.equal(addr1.address);
            expect(await promoNFT.tokenURI(1)).to.equal(TEST_URI);
        });

        it("Should not allow double redemption", async function () {
            await promoNFT.connect(addr1).redeemPromoCode(TEST_CODE);

            await expect(
                promoNFT.connect(addr2).redeemPromoCode(TEST_CODE)
            ).to.be.revertedWith("Code already used");
        });

        it("Should reject invalid code", async function () {
            await expect(
                promoNFT.redeemPromoCode("INVALID-CODE")
            ).to.be.revertedWith("Invalid promo code");
        });

        it("Should track redemption count", async function () {
            // Create multiple codes
            for (let i = 0; i < 3; i++) {
                const code = `CODE-${i}`;
                const hash = await promoNFT.hashCode(code);
                await promoNFT.createPromoCode(hash, TEST_URI, 0);
            }

            // Redeem codes
            await promoNFT.connect(addr1).redeemPromoCode("CODE-0");
            await promoNFT.connect(addr1).redeemPromoCode("CODE-1");

            expect(await promoNFT.redemptionCount(addr1.address)).to.equal(2);
        });
    });

    describe("Promo Code Expiration", function () {
        it("Should reject expired code", async function () {
            const codeHash = await promoNFT.hashCode("EXPIRED-CODE");
            const pastTimestamp = Math.floor(Date.now() / 1000) - 3600; // 1 hour ago

            await promoNFT.createPromoCode(codeHash, TEST_URI, pastTimestamp);

            const [valid, expired] = await promoNFT.isPromoCodeValid("EXPIRED-CODE");
            expect(valid).to.be.true; // exists and unused
            expect(expired).to.be.true; // but expired

            await expect(
                promoNFT.redeemPromoCode("EXPIRED-CODE")
            ).to.be.revertedWith("Code expired");
        });
    });
});
