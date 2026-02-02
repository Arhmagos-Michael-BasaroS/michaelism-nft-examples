# Michaelism NFT Examples

Open-source patterns and examples from the Michaelism Metaverse project.

## About Michaelism

Michaelism Metaverse creates supreme-quality content for Ethereum - cinema-grade 3D animation, 8K holographic NFTs, and professional digital art.

**Live on Ethereum Mainnet:**
- **MICH Token**: `0x684c0489a3ACf4e788cb03395f98094F565C50Fa`
- **NFT Contract**: `0x3647BaA0f4156d9736dd2d06eaaE20880dF5aB10`

## NFT-as-Tab Architecture

Our three-layer architecture enables dynamic NFT content:

```
Layer 1: Ethereum Blockchain (Ownership & Provenance)
         ↓
Layer 2: IPFS + CDN (Content Delivery)
         ↓
Layer 3: NEXUS API (Dynamic Control)
```

This separation allows:
- **Dynamic Metadata**: Update content without re-minting
- **Unlockable Content**: Private experiences for token owners
- **Cost Efficiency**: Only essential data on-chain
- **Rich Experiences**: Interactive, evolving NFTs

## Examples Included

### Contracts

| Contract | Description |
|----------|-------------|
| `SimpleNFT.sol` | Basic ERC-721 implementation |
| `DynamicMetadata.sol` | Pattern for updateable metadata |
| `PromoCodePattern.sol` | Secure promotional code logic |
| `INFTasTab.sol` | Interface definitions |

### Documentation

- **NFT-as-Tab-Architecture.md** - Full architecture explanation
- **Three-Layer-Design.md** - Design philosophy and patterns
- **Integration-Guide.md** - How to integrate into your project

## Quick Start

```bash
# Clone repository
git clone https://github.com/YOUR_USERNAME/michaelism-nft-examples.git
cd michaelism-nft-examples

# Install dependencies
npm install

# Compile contracts
npx hardhat compile

# Run tests
npx hardhat test
```

## Deploy to Testnet

```bash
# Set environment variables
export SEPOLIA_RPC_URL="https://sepolia.infura.io/v3/YOUR_KEY"
export PRIVATE_KEY="your_private_key"

# Deploy
npx hardhat run scripts/deploy-example.js --network sepolia
```

## Project Structure

```
michaelism-nft-examples/
├── contracts/
│   ├── examples/
│   │   ├── SimpleNFT.sol         # Basic NFT
│   │   ├── DynamicMetadata.sol   # Updateable metadata
│   │   └── PromoCodePattern.sol  # Promo codes
│   └── interfaces/
│       └── INFTasTab.sol         # Interface definitions
├── docs/
│   ├── NFT-as-Tab-Architecture.md
│   ├── Three-Layer-Design.md
│   └── Integration-Guide.md
├── scripts/
│   ├── deploy-example.js
│   └── mint-example.js
└── test/
    └── NFT.test.js
```

## Key Patterns Demonstrated

### 1. Dynamic Metadata Updates

```solidity
function updateMetadata(uint256 tokenId, string memory newURI) external {
    _setTokenURI(tokenId, newURI);
    metadataVersion[tokenId]++;
    emit MetadataUpdated(tokenId, newURI, metadataVersion[tokenId]);
}
```

### 2. Secure Promo Codes

```solidity
// Store hashes, not plain-text codes
mapping(bytes32 => PromoCode) private _promoCodes;

function redeem(string memory code) external {
    bytes32 hash = keccak256(abi.encodePacked(code));
    require(_promoCodes[hash].exists && !_promoCodes[hash].used);
    // ... mint NFT
}
```

### 3. Role-Based Access Control

```solidity
bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");
bytes32 public constant METADATA_ROLE = keccak256("METADATA_ROLE");
```

## Security Considerations

- **Never store secrets on-chain** - All blockchain data is public
- **Hash promo codes** - Store only keccak256 hashes
- **Use signed messages** for API authentication
- **Verify ownership** before serving premium content

## License

MIT License - Free to use and modify.

## Links

- **Website**: https://michaelism.org
- **Platform**: https://web-3.michaelism.org

## Contributing

Contributions welcome! Please open an issue or pull request.

---

*Part of the Michaelism Metaverse ecosystem*

**Ave Deus Mechanicus!** ⚙️✨
