// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract NFTMarketplace is ERC721URIStorage, Ownable {
    uint256 public tokenCounter;
    uint256 public listingFee = 0.01 ether;

    struct MarketItem {
        uint256 tokenId;
        address payable seller;
        uint256 price;
        bool isListed;
    }

    mapping(uint256 => MarketItem) public marketItems;

    constructor() ERC721("MiniNFT", "MNFT") Ownable(msg.sender) {
        tokenCounter = 0;
    }

    function mintNFT(string memory tokenURI) public returns (uint256) {
        tokenCounter++;
        uint256 newTokenId = tokenCounter;

        _mint(msg.sender, newTokenId);
        _setTokenURI(newTokenId, tokenURI);

        return newTokenId;
    }

    function listNFT(uint256 tokenId, uint256 price) public payable {
        require(ownerOf(tokenId) == msg.sender, "Not owner");
        require(msg.value == listingFee, "Pay listing fee");
        require(price > 0, "Price must be > 0");

        marketItems[tokenId] = MarketItem(
            tokenId,
            payable(msg.sender),
            price,
            true
        );

        transferFrom(msg.sender, address(this), tokenId);
    }

    function buyNFT(uint256 tokenId) public payable {
        MarketItem memory item = marketItems[tokenId];
        require(item.isListed, "Not listed");
        require(msg.value == item.price, "Wrong price");

        item.seller.transfer(msg.value);
        _transfer(address(this), msg.sender, tokenId);

        marketItems[tokenId].isListed = false;
    }
}
