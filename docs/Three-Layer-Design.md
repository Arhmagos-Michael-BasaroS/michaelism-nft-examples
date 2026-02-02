# Three-Layer Design Pattern

## Design Philosophy

The Three-Layer Design separates concerns to maximize flexibility, security, and user experience while maintaining decentralization where it matters most.

## Layer Responsibilities

| Layer | Responsibility | Technology | Mutability |
|-------|---------------|------------|------------|
| 1 | Ownership | Ethereum | Immutable |
| 2 | Content | IPFS/CDN | Content-addressed |
| 3 | Control | API/Server | Dynamic |

## Why Three Layers?

### Problem: Traditional NFT Limitations

Traditional NFTs face several challenges:

1. **Static Content**: Once minted, content cannot change
2. **High Gas Costs**: Storing data on-chain is expensive
3. **Limited Interactivity**: No dynamic experiences
4. **No Privacy**: All data is publicly visible

### Solution: Separation of Concerns

By separating ownership from content and control:

1. **Dynamic Content**: Update experiences without re-minting
2. **Cost Efficient**: Only essential data on-chain
3. **Rich Experiences**: Interactive, evolving content
4. **Unlockable Content**: Private experiences for owners

## Data Flow

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│   User      │────▶│  Frontend   │────▶│    API      │
│   Wallet    │     │   (dApp)    │     │  (NEXUS)    │
└─────────────┘     └─────────────┘     └──────┬──────┘
                                               │
                    ┌──────────────────────────┼───────────────────────────┐
                    │                          ▼                           │
                    │     ┌─────────────────────────────────────────┐     │
                    │     │         Ethereum Blockchain              │     │
                    │     │  • ownerOf(tokenId) → address           │     │
                    │     │  • tokenURI(tokenId) → string           │     │
                    │     └─────────────────────────────────────────┘     │
                    │                          │                           │
                    │                          ▼                           │
                    │     ┌─────────────────────────────────────────┐     │
                    │     │              IPFS / CDN                  │     │
                    │     │  • metadata.json                         │     │
                    │     │  • image.png, video.mp4                  │     │
                    │     └─────────────────────────────────────────┘     │
                    │                                                      │
                    └──────────────────────────────────────────────────────┘
```

## Implementation Patterns

### Pattern 1: Dynamic Metadata Updates

```solidity
// Contract stores URI pointer
mapping(uint256 => string) private _tokenURIs;

function updateMetadata(uint256 tokenId, string memory newURI) external {
    require(hasRole(METADATA_ROLE, msg.sender));
    _tokenURIs[tokenId] = newURI;
    emit MetadataUpdated(tokenId, newURI);
}
```

**Use Case**: Evolving artwork, seasonal updates, content expansions

### Pattern 2: Unlockable Content

```solidity
// On-chain: Mark that content exists
mapping(uint256 => bool) public hasUnlockable;

// Off-chain: API verifies ownership and delivers content
// Content itself never touches the blockchain
```

**Use Case**: Bonus content, private downloads, exclusive access

### Pattern 3: Promo Code Redemption

```solidity
// Store only hashes on-chain
mapping(bytes32 => bool) private codeUsed;

function redeem(string memory code) external {
    bytes32 hash = keccak256(abi.encodePacked(code));
    require(codeExists[hash] && !codeUsed[hash]);
    codeUsed[hash] = true;
    _mint(msg.sender, nextTokenId++);
}
```

**Use Case**: Marketing campaigns, partnerships, community rewards

## Comparison with Alternatives

### Fully On-Chain NFTs

| Aspect | On-Chain | Three-Layer |
|--------|----------|-------------|
| Gas Cost | Very High | Low |
| Content Size | Limited | Unlimited |
| Updatability | None | Full |
| Decentralization | Maximum | Hybrid |

### Traditional Web2 + NFT

| Aspect | Web2 + NFT | Three-Layer |
|--------|------------|-------------|
| Ownership Proof | NFT | NFT |
| Content Control | Centralized | Hybrid |
| Content Permanence | Server-dependent | IPFS-backed |
| User Experience | High | High |

## Best Practices

### Security

1. **Sign all API requests** with wallet signatures
2. **Verify ownership** before serving any gated content
3. **Use HTTPS** for all API communications
4. **Rate limit** to prevent abuse

### Performance

1. **Cache aggressively** at CDN layer
2. **Use indexed events** for off-chain queries
3. **Batch operations** where possible
4. **Lazy load** content on frontend

### User Experience

1. **Progressive loading** - show what's available immediately
2. **Clear feedback** on ownership verification
3. **Graceful degradation** if Layer 3 is unavailable
4. **Mobile-first** design

## Migration Path

If starting with simple NFTs:

1. **Phase 1**: Basic ERC-721 with IPFS metadata
2. **Phase 2**: Add metadata update capability
3. **Phase 3**: Implement API layer for dynamic features
4. **Phase 4**: Add unlockable content and analytics

## Real-World Example

Michaelism Metaverse implements all three layers:

- **Layer 1**: Smart contracts on Ethereum mainnet
- **Layer 2**: Content on IPFS with Cloudflare CDN
- **Layer 3**: NEXUS API for dynamic features

This enables cinema-grade 8K holographic NFTs with evolving content and exclusive unlockables.

---

*Part of the Michaelism Metaverse open-source documentation*
