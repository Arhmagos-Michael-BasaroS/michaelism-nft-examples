// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title SimpleNFT
 * @notice Basic ERC-721 implementation demonstrating standard NFT patterns
 * @dev Example contract from Michaelism Metaverse project
 *
 * This is a simplified example showing:
 * - ERC-721 standard compliance
 * - URI storage for metadata
 * - Basic minting with access control
 */
contract SimpleNFT is ERC721, ERC721URIStorage, Ownable {
    uint256 private _nextTokenId;

    // Events
    event NFTMinted(address indexed to, uint256 indexed tokenId, string tokenURI);

    constructor() ERC721("Simple NFT Example", "SNFT") Ownable(msg.sender) {
        _nextTokenId = 1;
    }

    /**
     * @notice Mint a new NFT with metadata URI
     * @param to Recipient address
     * @param uri Metadata URI (typically IPFS)
     * @return tokenId The ID of the newly minted token
     */
    function mint(address to, string memory uri) public onlyOwner returns (uint256) {
        uint256 tokenId = _nextTokenId++;
        _safeMint(to, tokenId);
        _setTokenURI(tokenId, uri);

        emit NFTMinted(to, tokenId, uri);
        return tokenId;
    }

    /**
     * @notice Get the total number of tokens minted
     * @return Total supply
     */
    function totalSupply() public view returns (uint256) {
        return _nextTokenId - 1;
    }

    // Required overrides for ERC721URIStorage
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
        override(ERC721, ERC721URIStorage)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }
}
