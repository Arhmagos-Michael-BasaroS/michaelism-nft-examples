// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/AccessControl.sol";
import "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";

/**
 * @title PromoCodePattern
 * @notice NFT with promotional code redemption pattern
 * @dev Demonstrates secure promo code implementation using hash-based verification
 *
 * Pattern: Store hashed codes on-chain, verify against plain-text input
 * - Codes are stored as keccak256 hashes (cannot be reversed)
 * - User provides plain-text code, contract hashes and compares
 * - Each code can only be used once
 *
 * Security considerations:
 * - Hash codes before storing to prevent enumeration attacks
 * - Use per-code nonces to prevent replay attacks
 * - Implement rate limiting off-chain via API layer
 */
contract PromoCodePattern is ERC721, ERC721URIStorage, AccessControl {
    using ECDSA for bytes32;

    bytes32 public constant PROMO_ADMIN_ROLE = keccak256("PROMO_ADMIN_ROLE");

    uint256 private _nextTokenId;

    // Promo code data structure
    struct PromoCode {
        bool exists;
        bool used;
        uint256 tokenId;      // 0 if not yet minted
        string tokenURI;      // URI to mint with
        uint256 expiresAt;    // 0 for no expiration
    }

    // Hash of promo code => PromoCode data
    mapping(bytes32 => PromoCode) private _promoCodes;

    // Track which addresses have redeemed codes (optional limit)
    mapping(address => uint256) public redemptionCount;
    uint256 public maxRedemptionsPerAddress;

    // Events
    event PromoCodeCreated(bytes32 indexed codeHash, uint256 expiresAt);
    event PromoCodeRedeemed(bytes32 indexed codeHash, address indexed redeemer, uint256 tokenId);
    event PromoCodeRevoked(bytes32 indexed codeHash);

    constructor() ERC721("Promo NFT", "PNFT") {
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        _grantRole(PROMO_ADMIN_ROLE, msg.sender);
        _nextTokenId = 1;
        maxRedemptionsPerAddress = 10; // Default limit
    }

    /**
     * @notice Create a new promo code (admin only)
     * @dev Code is stored as hash - original code never touches the blockchain
     * @param codeHash keccak256 hash of the promo code
     * @param tokenURI Metadata URI for the NFT to be minted
     * @param expiresAt Unix timestamp when code expires (0 = never)
     */
    function createPromoCode(
        bytes32 codeHash,
        string memory tokenURI,
        uint256 expiresAt
    ) public onlyRole(PROMO_ADMIN_ROLE) {
        require(!_promoCodes[codeHash].exists, "Code already exists");

        _promoCodes[codeHash] = PromoCode({
            exists: true,
            used: false,
            tokenId: 0,
            tokenURI: tokenURI,
            expiresAt: expiresAt
        });

        emit PromoCodeCreated(codeHash, expiresAt);
    }

    /**
     * @notice Batch create promo codes
     * @param codeHashes Array of code hashes
     * @param tokenURIs Array of metadata URIs
     * @param expiresAt Shared expiration timestamp
     */
    function batchCreatePromoCodes(
        bytes32[] calldata codeHashes,
        string[] calldata tokenURIs,
        uint256 expiresAt
    ) public onlyRole(PROMO_ADMIN_ROLE) {
        require(codeHashes.length == tokenURIs.length, "Array length mismatch");

        for (uint256 i = 0; i < codeHashes.length; i++) {
            if (!_promoCodes[codeHashes[i]].exists) {
                _promoCodes[codeHashes[i]] = PromoCode({
                    exists: true,
                    used: false,
                    tokenId: 0,
                    tokenURI: tokenURIs[i],
                    expiresAt: expiresAt
                });
                emit PromoCodeCreated(codeHashes[i], expiresAt);
            }
        }
    }

    /**
     * @notice Redeem a promo code and mint NFT
     * @dev User provides plain-text code, we hash and verify
     * @param code Plain-text promo code
     * @return tokenId The minted token ID
     */
    function redeemPromoCode(string memory code) public returns (uint256) {
        bytes32 codeHash = keccak256(abi.encodePacked(code));
        PromoCode storage promoCode = _promoCodes[codeHash];

        require(promoCode.exists, "Invalid promo code");
        require(!promoCode.used, "Code already used");
        require(
            promoCode.expiresAt == 0 || block.timestamp <= promoCode.expiresAt,
            "Code expired"
        );
        require(
            redemptionCount[msg.sender] < maxRedemptionsPerAddress,
            "Max redemptions reached"
        );

        // Mark as used
        promoCode.used = true;
        redemptionCount[msg.sender]++;

        // Mint NFT
        uint256 tokenId = _nextTokenId++;
        _safeMint(msg.sender, tokenId);
        _setTokenURI(tokenId, promoCode.tokenURI);
        promoCode.tokenId = tokenId;

        emit PromoCodeRedeemed(codeHash, msg.sender, tokenId);
        return tokenId;
    }

    /**
     * @notice Check if a promo code is valid (without revealing hash)
     * @param code Plain-text promo code to check
     * @return valid Whether the code exists and is unused
     * @return expired Whether the code has expired
     */
    function isPromoCodeValid(string memory code) public view returns (bool valid, bool expired) {
        bytes32 codeHash = keccak256(abi.encodePacked(code));
        PromoCode storage promoCode = _promoCodes[codeHash];

        valid = promoCode.exists && !promoCode.used;
        expired = promoCode.expiresAt != 0 && block.timestamp > promoCode.expiresAt;
    }

    /**
     * @notice Revoke a promo code (admin only)
     * @param codeHash Hash of the code to revoke
     */
    function revokePromoCode(bytes32 codeHash) public onlyRole(PROMO_ADMIN_ROLE) {
        require(_promoCodes[codeHash].exists, "Code does not exist");
        require(!_promoCodes[codeHash].used, "Code already used");

        _promoCodes[codeHash].used = true; // Mark as used to prevent redemption
        emit PromoCodeRevoked(codeHash);
    }

    /**
     * @notice Update max redemptions per address
     */
    function setMaxRedemptions(uint256 max) public onlyRole(PROMO_ADMIN_ROLE) {
        maxRedemptionsPerAddress = max;
    }

    /**
     * @notice Helper to hash a code off-chain style
     * @dev Use this to generate hashes for createPromoCode
     */
    function hashCode(string memory code) public pure returns (bytes32) {
        return keccak256(abi.encodePacked(code));
    }

    // Required overrides
    function tokenURI(uint256 tokenId)
        public
        view
        override(ERC721, ERC721URIStorage)
        returns (string memory)
    {
        return super.tokenURI(tokenId);
    }

    function supportsInterface(bytes4 interfaceId)
        public
        view
        override(ERC721, ERC721URIStorage, AccessControl)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }
}
