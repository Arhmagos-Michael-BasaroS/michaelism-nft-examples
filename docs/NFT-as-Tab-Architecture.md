# NFT-as-Tab Architecture

## Overview

NFT-as-Tab is a three-layer architecture that separates ownership (blockchain) from content delivery (IPFS/CDN) and dynamic control (API). This enables rich, updateable NFT experiences while maintaining decentralization and security.

## The Three Layers

```
┌─────────────────────────────────────────────────────────────┐
│                    Layer 3: NEXUS API                       │
│              (Dynamic Control & Analytics)                  │
│  • Content access verification                              │
│  • Dynamic metadata updates                                 │
│  • User engagement tracking                                 │
│  • Unlockable content delivery                             │
└────────────────────────┬────────────────────────────────────┘
                         │
┌────────────────────────▼────────────────────────────────────┐
│                  Layer 2: IPFS + CDN                        │
│              (Content Storage & Delivery)                   │
│  • Video, images, 3D models                                │
│  • Metadata JSON files                                      │
│  • Immutable content hashes                                 │
│  • Global distribution                                      │
└────────────────────────┬────────────────────────────────────┘
                         │
┌────────────────────────▼────────────────────────────────────┐
│              Layer 1: Ethereum Blockchain                   │
│              (Ownership & Provenance)                       │
│  • ERC-721 token ownership                                  │
│  • Access control roles                                     │
│  • Immutable transaction history                           │
│  • On-chain events for indexing                            │
└─────────────────────────────────────────────────────────────┘
```

## Layer 1: Ethereum Blockchain

The foundation layer handles ownership and provenance:

- **Token Ownership**: ERC-721 standard compliance
- **Access Control**: Role-based permissions (MINTER, METADATA_ADMIN)
- **Event Emission**: Indexed events for off-chain tracking
- **Immutable History**: Full transaction provenance

### Key Contracts

```solidity
// Ownership verification
function ownerOf(uint256 tokenId) external view returns (address);

// Role management
function grantRole(bytes32 role, address account) external;

// Metadata pointer
function tokenURI(uint256 tokenId) external view returns (string memory);
```

## Layer 2: IPFS + CDN

Content storage and delivery layer:

- **IPFS**: Decentralized, content-addressed storage
- **CDN**: Fast global delivery via pinning services
- **Metadata**: JSON files following ERC-721 metadata standard

### Metadata Structure

```json
{
  "name": "Artwork Title",
  "description": "Artwork description",
  "image": "ipfs://QmXxx.../image.png",
  "animation_url": "ipfs://QmXxx.../video.mp4",
  "attributes": [
    { "trait_type": "Tier", "value": "Transcendent" },
    { "trait_type": "Collection", "value": "Genesis" }
  ],
  "external_url": "https://michaelism.org/nft/1"
}
```

## Layer 3: NEXUS API

Dynamic control layer enabling rich experiences:

- **Content Verification**: Verify ownership before serving premium content
- **Unlockable Content**: Private content only accessible to token owners
- **Dynamic Updates**: Update metadata URIs for evolving content
- **Analytics**: Track engagement and content access

### API Flow

```
1. User connects wallet
2. API verifies token ownership via Layer 1
3. On verification, delivers content from Layer 2
4. Logs engagement for analytics
```

## Benefits

### For Creators
- Update content without re-minting
- Add unlockable bonus content
- Track engagement metrics
- Control content access

### For Collectors
- Ownership verified on-chain
- Access evolving content
- Exclusive unlockable experiences
- Provable provenance

### For Developers
- Clear separation of concerns
- Scalable architecture
- Standard interfaces
- Easy integration

## Implementation Example

```solidity
// Layer 1: Update metadata pointer
function updateMetadata(uint256 tokenId, string memory newURI) external {
    require(hasRole(METADATA_ROLE, msg.sender), "Not authorized");
    _setTokenURI(tokenId, newURI);
    emit MetadataUpdated(tokenId, newURI, ++metadataVersion[tokenId]);
}
```

```javascript
// Layer 3: Verify and serve content
async function getUnlockableContent(tokenId, walletAddress) {
    const owner = await contract.ownerOf(tokenId);
    if (owner.toLowerCase() !== walletAddress.toLowerCase()) {
        throw new Error("Not token owner");
    }
    return await fetchFromIPFS(unlockableContentCID[tokenId]);
}
```

## Security Considerations

1. **Never store secrets on-chain** - All data is public
2. **Use signed messages** for API authentication
3. **Verify ownership** before serving premium content
4. **Hash promo codes** - Store only keccak256 hashes
5. **Rate limit** API endpoints to prevent abuse

## Live Implementation

Michaelism Metaverse uses this architecture on Ethereum Mainnet:

- **MICH Token**: `0x684c0489a3ACf4e788cb03395f98094F565C50Fa`
- **NFT Contract**: `0x3647BaA0f4156d9736dd2d06eaaE20880dF5aB10`
- **Platform**: https://web-3.michaelism.org

---

*Part of the Michaelism Metaverse open-source documentation*
