// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.28;

import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract NFT is ERC721URIStorage, Ownable {
	uint256 private _tokenIdCounter;

	constructor(address initialOwner)
		ERC721("MyNFT", "MNFT")
		Ownable(initialOwner)
	{}

	// 铸造 NFT。只能由合约拥有者调用
	function safeMint(address to, string memory uri) public onlyOwner returns (uint256) {
		uint256 tokenId = _tokenIdCounter++;

		_safeMint(to, tokenId);
		_setTokenURI(tokenId, uri);

		emit Transfer(address(0), to, tokenId);

		return tokenId;
	}
}