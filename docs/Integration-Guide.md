# Integration Guide

## Quick Start

This guide helps you integrate NFT-as-Tab patterns into your own project.

## Prerequisites

- Node.js v18+
- Hardhat development environment
- OpenZeppelin Contracts v5.x
- Ethereum wallet with testnet ETH

## Installation

```bash
# Clone the examples repository
git clone https://github.com/YOUR_USERNAME/michaelism-nft-examples.git
cd michaelism-nft-examples

# Install dependencies
npm install

# Compile contracts
npx hardhat compile

# Run tests
npx hardhat test
```

## Contract Integration

### 1. Simple NFT

The most basic implementation:

```solidity
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract MyNFT is ERC721URIStorage, Ownable {
    uint256 private _nextTokenId;

    constructor() ERC721("My NFT", "MNFT") Ownable(msg.sender) {}

    function mint(address to, string memory uri) public onlyOwner returns (uint256) {
        uint256 tokenId = _nextTokenId++;
        _safeMint(to, tokenId);
        _setTokenURI(tokenId, uri);
        return tokenId;
    }
}
```

### 2. Dynamic Metadata

Add updateable metadata capability:

```solidity
import "@openzeppelin/contracts/access/AccessControl.sol";

contract DynamicNFT is ERC721URIStorage, AccessControl {
    bytes32 public constant METADATA_ROLE = keccak256("METADATA_ROLE");

    // Track versions for caching
    mapping(uint256 => uint256) public metadataVersion;

    function updateMetadata(uint256 tokenId, string memory newURI)
        public
        onlyRole(METADATA_ROLE)
    {
        _setTokenURI(tokenId, newURI);
        metadataVersion[tokenId]++;
        emit MetadataUpdated(tokenId, newURI, metadataVersion[tokenId]);
    }
}
```

### 3. Promo Code Pattern

Implement secure promotional codes:

```solidity
contract PromoNFT is ERC721URIStorage, AccessControl {
    struct PromoCode {
        bool exists;
        bool used;
        string tokenURI;
        uint256 expiresAt;
    }

    mapping(bytes32 => PromoCode) private _promoCodes;

    // Admin creates code with HASH (not plain text)
    function createPromoCode(
        bytes32 codeHash,
        string memory uri,
        uint256 expiresAt
    ) public onlyRole(PROMO_ADMIN_ROLE) {
        _promoCodes[codeHash] = PromoCode(true, false, uri, expiresAt);
    }

    // User redeems with plain text code
    function redeem(string memory code) public returns (uint256) {
        bytes32 hash = keccak256(abi.encodePacked(code));
        PromoCode storage promo = _promoCodes[hash];

        require(promo.exists && !promo.used, "Invalid code");
        require(promo.expiresAt == 0 || block.timestamp <= promo.expiresAt, "Expired");

        promo.used = true;
        uint256 tokenId = _nextTokenId++;
        _safeMint(msg.sender, tokenId);
        _setTokenURI(tokenId, promo.tokenURI);

        return tokenId;
    }
}
```

## Frontend Integration

### Connecting to Contract

```javascript
import { ethers } from 'ethers';
import NFTAbi from './abis/SimpleNFT.json';

const CONTRACT_ADDRESS = '0x...';

async function connectContract() {
    const provider = new ethers.BrowserProvider(window.ethereum);
    const signer = await provider.getSigner();
    return new ethers.Contract(CONTRACT_ADDRESS, NFTAbi, signer);
}
```

### Minting NFT

```javascript
async function mintNFT(to, metadataURI) {
    const contract = await connectContract();
    const tx = await contract.mint(to, metadataURI);
    const receipt = await tx.wait();

    // Get token ID from event
    const event = receipt.logs.find(log =>
        log.topics[0] === ethers.id("NFTMinted(address,uint256,string)")
    );
    return parseInt(event.topics[2], 16);
}
```

### Redeeming Promo Code

```javascript
async function redeemPromoCode(code) {
    const contract = await connectContract();

    // Check validity first
    const [valid, expired] = await contract.isPromoCodeValid(code);
    if (!valid) throw new Error("Invalid code");
    if (expired) throw new Error("Code expired");

    // Redeem
    const tx = await contract.redeemPromoCode(code);
    const receipt = await tx.wait();

    return receipt;
}
```

## API Layer Integration

### Ownership Verification

```javascript
// Express.js middleware
async function verifyOwnership(req, res, next) {
    const { tokenId, signature, message } = req.body;

    // Verify signature
    const signerAddress = ethers.verifyMessage(message, signature);

    // Check ownership on-chain
    const owner = await contract.ownerOf(tokenId);

    if (signerAddress.toLowerCase() !== owner.toLowerCase()) {
        return res.status(403).json({ error: "Not token owner" });
    }

    req.tokenId = tokenId;
    req.ownerAddress = owner;
    next();
}
```

### Serving Unlockable Content

```javascript
app.post('/api/unlockable/:tokenId', verifyOwnership, async (req, res) => {
    const { tokenId } = req.params;

    // Fetch unlockable content from storage
    const content = await getUnlockableContent(tokenId);

    res.json({
        success: true,
        content: content.url,
        expiresIn: 3600 // Signed URL expiration
    });
});
```

## Metadata Standards

### ERC-721 Metadata JSON

```json
{
    "name": "Artwork #1",
    "description": "Description of the artwork",
    "image": "ipfs://QmXxx.../image.png",
    "animation_url": "ipfs://QmXxx.../video.mp4",
    "external_url": "https://yoursite.com/nft/1",
    "attributes": [
        {
            "trait_type": "Tier",
            "value": "Legendary"
        },
        {
            "trait_type": "Collection",
            "value": "Genesis"
        },
        {
            "display_type": "number",
            "trait_type": "Edition",
            "value": 1,
            "max_value": 100
        }
    ]
}
```

## Deployment

### Local Development

```bash
# Start local node
npx hardhat node

# Deploy to local
npx hardhat run scripts/deploy-example.js --network localhost
```

### Testnet (Sepolia)

```bash
# Set environment variables
export SEPOLIA_RPC_URL="https://sepolia.infura.io/v3/YOUR_KEY"
export PRIVATE_KEY="your_private_key"

# Deploy
npx hardhat run scripts/deploy-example.js --network sepolia
```

### Mainnet

```bash
# Use separate wallet for mainnet
export MAINNET_RPC_URL="https://mainnet.infura.io/v3/YOUR_KEY"
export MAINNET_PRIVATE_KEY="your_secure_key"

# Deploy with verification
npx hardhat run scripts/deploy-example.js --network mainnet
npx hardhat verify --network mainnet DEPLOYED_ADDRESS
```

## Security Checklist

- [ ] Audit smart contracts before mainnet deployment
- [ ] Use multi-sig for admin functions
- [ ] Implement rate limiting on API
- [ ] Store promo codes as hashes only
- [ ] Verify signatures on all API requests
- [ ] Use HTTPS for all communications
- [ ] Monitor for suspicious activity

## Support

- **Documentation**: https://michaelism.org/docs
- **Examples**: This repository
- **Issues**: Open a GitHub issue

---

*Part of the Michaelism Metaverse open-source documentation*
