// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title INFTasTab
 * @notice Interface definitions for NFT-as-Tab architecture
 * @dev These interfaces define the contract between layers in the NFT-as-Tab system
 *
 * Architecture Overview:
 * =====================
 *
 * Layer 1: Ethereum Blockchain
 * - Ownership and provenance
 * - Access control
 * - On-chain events for indexing
 *
 * Layer 2: IPFS + CDN
 * - Actual content storage (video, images, 3D models)
 * - Metadata JSON files
 * - Immutable content hashes
 *
 * Layer 3: NEXUS API
 * - Dynamic content control
 * - Unlockable content verification
 * - Analytics and engagement tracking
 *
 * The interfaces below enable this separation of concerns while
 * maintaining security and verifiability.
 */

/**
 * @title IDynamicMetadata
 * @notice Interface for NFTs with updateable metadata
 */
interface IDynamicMetadata {
    /**
     * @notice Emitted when token metadata is updated
     * @param tokenId The token that was updated
     * @param newURI The new metadata URI
     * @param version The new version number
     */
    event MetadataUpdated(uint256 indexed tokenId, string newURI, uint256 version);

    /**
     * @notice Update metadata URI for a token
     * @param tokenId Token to update
     * @param newURI New metadata URI
     */
    function updateMetadata(uint256 tokenId, string memory newURI) external;

    /**
     * @notice Batch update multiple tokens
     * @param tokenIds Array of token IDs
     * @param newURIs Array of new URIs
     */
    function batchUpdateMetadata(uint256[] calldata tokenIds, string[] calldata newURIs) external;

    /**
     * @notice Get metadata version for a token
     * @param tokenId Token to query
     * @return version Current metadata version
     */
    function metadataVersion(uint256 tokenId) external view returns (uint256);
}

/**
 * @title IUnlockableContent
 * @notice Interface for NFTs with private unlockable content
 */
interface IUnlockableContent {
    /**
     * @notice Emitted when unlockable content is set
     */
    event UnlockableContentSet(uint256 indexed tokenId);

    /**
     * @notice Set unlockable content for a token (admin only)
     * @param tokenId Token to set content for
     * @param contentURI Encrypted or access-controlled content URI
     */
    function setUnlockableContent(uint256 tokenId, string memory contentURI) external;

    /**
     * @notice Get unlockable content (owner only)
     * @dev Should verify msg.sender is token owner
     * @param tokenId Token to get content for
     * @return contentURI The unlockable content URI
     */
    function getUnlockableContent(uint256 tokenId) external view returns (string memory);

    /**
     * @notice Check if token has unlockable content
     * @param tokenId Token to check
     * @return hasContent Whether content exists
     */
    function hasUnlockableContent(uint256 tokenId) external view returns (bool);
}

/**
 * @title IPromoCodeNFT
 * @notice Interface for NFTs with promotional code redemption
 */
interface IPromoCodeNFT {
    /**
     * @notice Emitted when a promo code is created
     */
    event PromoCodeCreated(bytes32 indexed codeHash, uint256 expiresAt);

    /**
     * @notice Emitted when a promo code is redeemed
     */
    event PromoCodeRedeemed(bytes32 indexed codeHash, address indexed redeemer, uint256 tokenId);

    /**
     * @notice Create a promo code (admin only)
     * @param codeHash Hash of the promo code
     * @param tokenURI Metadata URI for minted NFT
     * @param expiresAt Expiration timestamp (0 = never)
     */
    function createPromoCode(bytes32 codeHash, string memory tokenURI, uint256 expiresAt) external;

    /**
     * @notice Redeem a promo code
     * @param code Plain-text promo code
     * @return tokenId Minted token ID
     */
    function redeemPromoCode(string memory code) external returns (uint256);

    /**
     * @notice Check if code is valid
     * @param code Plain-text code to check
     * @return valid Whether code exists and is unused
     * @return expired Whether code has expired
     */
    function isPromoCodeValid(string memory code) external view returns (bool valid, bool expired);
}

/**
 * @title ISoulboundToken
 * @notice Interface for non-transferable (soulbound) NFTs
 */
interface ISoulboundToken {
    /**
     * @notice Emitted when a token is bound to a soul
     */
    event TokenBoundToSoul(uint256 indexed tokenId, address indexed owner);

    /**
     * @notice Bind a token to its current owner (makes it non-transferable)
     * @param tokenId Token to bind
     */
    function bindToSoul(uint256 tokenId) external;

    /**
     * @notice Check if a token is soulbound
     * @param tokenId Token to check
     * @return isBound Whether the token is soulbound
     */
    function isSoulbound(uint256 tokenId) external view returns (bool);
}

/**
 * @title INFTasTabController
 * @notice High-level controller interface combining all NFT-as-Tab features
 * @dev Contracts implementing this interface provide full NFT-as-Tab functionality
 */
interface INFTasTabController is
    IDynamicMetadata,
    IUnlockableContent,
    IPromoCodeNFT
{
    /**
     * @notice Get the current content layer endpoint
     * @return endpoint The API endpoint for Layer 3 (NEXUS)
     */
    function getContentLayerEndpoint() external view returns (string memory);

    /**
     * @notice Set the content layer endpoint (admin only)
     * @param endpoint New API endpoint
     */
    function setContentLayerEndpoint(string memory endpoint) external;
}
