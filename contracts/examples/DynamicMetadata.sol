// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/AccessControl.sol";

/**
 * @title DynamicMetadata
 * @notice NFT with updateable metadata - core pattern for NFT-as-Tab architecture
 * @dev Demonstrates how to create NFTs with dynamic, updateable content
 *
 * Key pattern: Separate content delivery from ownership
 * - Layer 1: Ethereum (ownership, provenance)
 * - Layer 2: IPFS/CDN (actual content)
 * - Layer 3: API (dynamic control)
 *
 * The metadata URI can be updated to point to new content while
 * maintaining the same token ID and ownership on-chain.
 */
contract DynamicMetadata is ERC721, ERC721URIStorage, AccessControl {
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");
    bytes32 public constant METADATA_ROLE = keccak256("METADATA_ROLE");

    uint256 private _nextTokenId;

    // Track metadata version for each token
    mapping(uint256 => uint256) public metadataVersion;

    // Events
    event TokenMinted(address indexed to, uint256 indexed tokenId);
    event MetadataUpdated(uint256 indexed tokenId, string newURI, uint256 version);
    event BaseURIUpdated(string newBaseURI);

    // Base URI for all tokens (optional pattern)
    string private _baseTokenURI;

    constructor() ERC721("Dynamic Metadata NFT", "DMNFT") {
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        _grantRole(MINTER_ROLE, msg.sender);
        _grantRole(METADATA_ROLE, msg.sender);
        _nextTokenId = 1;
    }

    /**
     * @notice Mint a new token with initial metadata
     * @param to Recipient address
     * @param uri Initial metadata URI
     */
    function mint(address to, string memory uri) public onlyRole(MINTER_ROLE) returns (uint256) {
        uint256 tokenId = _nextTokenId++;
        _safeMint(to, tokenId);
        _setTokenURI(tokenId, uri);
        metadataVersion[tokenId] = 1;

        emit TokenMinted(to, tokenId);
        return tokenId;
    }

    /**
     * @notice Update the metadata URI for a token
     * @dev This is the key function enabling dynamic NFT content
     * @param tokenId Token to update
     * @param newURI New metadata URI
     */
    function updateMetadata(uint256 tokenId, string memory newURI)
        public
        onlyRole(METADATA_ROLE)
    {
        require(_ownerOf(tokenId) != address(0), "Token does not exist");

        _setTokenURI(tokenId, newURI);
        metadataVersion[tokenId]++;

        emit MetadataUpdated(tokenId, newURI, metadataVersion[tokenId]);
    }

    /**
     * @notice Batch update metadata for multiple tokens
     * @param tokenIds Array of token IDs
     * @param newURIs Array of new metadata URIs
     */
    function batchUpdateMetadata(uint256[] calldata tokenIds, string[] calldata newURIs)
        public
        onlyRole(METADATA_ROLE)
    {
        require(tokenIds.length == newURIs.length, "Array length mismatch");

        for (uint256 i = 0; i < tokenIds.length; i++) {
            require(_ownerOf(tokenIds[i]) != address(0), "Token does not exist");
            _setTokenURI(tokenIds[i], newURIs[i]);
            metadataVersion[tokenIds[i]]++;

            emit MetadataUpdated(tokenIds[i], newURIs[i], metadataVersion[tokenIds[i]]);
        }
    }

    /**
     * @notice Set base URI for all tokens
     * @param baseURI New base URI
     */
    function setBaseURI(string memory baseURI) public onlyRole(METADATA_ROLE) {
        _baseTokenURI = baseURI;
        emit BaseURIUpdated(baseURI);
    }

    function _baseURI() internal view override returns (string memory) {
        return _baseTokenURI;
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
