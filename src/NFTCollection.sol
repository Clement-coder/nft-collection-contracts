// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

contract NFTCollection {
    string public name;
    string public symbol;
    uint256 public totalSupply;
    uint256 public maxSupply;
    uint256 public mintPrice;
    address public owner;
    
    enum Rarity { Common, Rare, Epic, Legendary }
    
    struct TokenMetadata {
        string name;
        string description;
        string imageURI;
        Rarity rarity;
        uint256 mintedAt;
    }
    
    mapping(uint256 => address) public ownerOf;
    mapping(address => uint256) public balanceOf;
    mapping(uint256 => address) public getApproved;
    mapping(address => mapping(address => bool)) public isApprovedForAll;
    mapping(uint256 => TokenMetadata) public tokenMetadata;
    mapping(Rarity => uint256) public rarityCount;
    
    event Transfer(address indexed from, address indexed to, uint256 indexed tokenId);
    event Approval(address indexed owner, address indexed approved, uint256 indexed tokenId);
    event ApprovalForAll(address indexed owner, address indexed operator, bool approved);
    event TokenMinted(address indexed to, uint256 indexed tokenId, Rarity rarity);
    
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner");
        _;
    }
    
    modifier tokenExists(uint256 tokenId) {
        require(ownerOf[tokenId] != address(0), "Token does not exist");
        _;
    }
    
    constructor(
        string memory _name,
        string memory _symbol,
        uint256 _maxSupply,
        uint256 _mintPrice
    ) {
        name = _name;
        symbol = _symbol;
        maxSupply = _maxSupply;
        mintPrice = _mintPrice;
        owner = msg.sender;
    }
    
    function mint(
        address _to,
        string memory _name,
        string memory _description,
        string memory _imageURI
    ) external payable {
        require(totalSupply < maxSupply, "Max supply reached");
        require(msg.value >= mintPrice, "Insufficient payment");
        
        uint256 tokenId = totalSupply;
        Rarity rarity = _determineRarity(tokenId);
        
        ownerOf[tokenId] = _to;
        balanceOf[_to]++;
        totalSupply++;
        rarityCount[rarity]++;
        
        tokenMetadata[tokenId] = TokenMetadata(
            _name,
            _description,
            _imageURI,
            rarity,
            block.timestamp
        );
        
        emit Transfer(address(0), _to, tokenId);
        emit TokenMinted(_to, tokenId, rarity);
        
        // Refund excess payment
        if (msg.value > mintPrice) {
            payable(msg.sender).transfer(msg.value - mintPrice);
        }
    }
    
    function _determineRarity(uint256 tokenId) internal view returns (Rarity) {
        uint256 rand = uint256(keccak256(abi.encodePacked(tokenId, block.timestamp))) % 100;
        
        if (rand < 50) return Rarity.Common;      // 50%
        if (rand < 80) return Rarity.Rare;       // 30%
        if (rand < 95) return Rarity.Epic;       // 15%
        return Rarity.Legendary;                 // 5%
    }
    
    function approve(address _approved, uint256 _tokenId) external tokenExists(_tokenId) {
        address tokenOwner = ownerOf[_tokenId];
        require(msg.sender == tokenOwner || isApprovedForAll[tokenOwner][msg.sender], "Not authorized");
        
        getApproved[_tokenId] = _approved;
        emit Approval(tokenOwner, _approved, _tokenId);
    }
    
    function setApprovalForAll(address _operator, bool _approved) external {
        isApprovedForAll[msg.sender][_operator] = _approved;
        emit ApprovalForAll(msg.sender, _operator, _approved);
    }
    
    function transferFrom(address _from, address _to, uint256 _tokenId) external tokenExists(_tokenId) {
        require(_from == ownerOf[_tokenId], "From address is not owner");
        require(_to != address(0), "Cannot transfer to zero address");
        require(
            msg.sender == _from ||
            msg.sender == getApproved[_tokenId] ||
            isApprovedForAll[_from][msg.sender],
            "Not authorized"
        );
        
        balanceOf[_from]--;
        balanceOf[_to]++;
        ownerOf[_tokenId] = _to;
        getApproved[_tokenId] = address(0);
        
        emit Transfer(_from, _to, _tokenId);
    }
    
    function safeTransferFrom(address _from, address _to, uint256 _tokenId) external {
        this.transferFrom(_from, _to, _tokenId);
    }
    
    function tokenURI(uint256 _tokenId) external view tokenExists(_tokenId) returns (string memory) {
        TokenMetadata memory metadata = tokenMetadata[_tokenId];
        return string(abi.encodePacked(
            '{"name":"', metadata.name,
            '","description":"', metadata.description,
            '","image":"', metadata.imageURI,
            '","attributes":[{"trait_type":"Rarity","value":"', _rarityToString(metadata.rarity),
            '"},{"trait_type":"Minted At","value":"', _toString(metadata.mintedAt), '"}]}'
        ));
    }
    
    function _rarityToString(Rarity _rarity) internal pure returns (string memory) {
        if (_rarity == Rarity.Common) return "Common";
        if (_rarity == Rarity.Rare) return "Rare";
        if (_rarity == Rarity.Epic) return "Epic";
        return "Legendary";
    }
    
    function _toString(uint256 value) internal pure returns (string memory) {
        if (value == 0) return "0";
        uint256 temp = value;
        uint256 digits;
        while (temp != 0) {
            digits++;
            temp /= 10;
        }
        bytes memory buffer = new bytes(digits);
        while (value != 0) {
            digits -= 1;
            buffer[digits] = bytes1(uint8(48 + uint256(value % 10)));
            value /= 10;
        }
        return string(buffer);
    }
    
    function setMintPrice(uint256 _newPrice) external onlyOwner {
        mintPrice = _newPrice;
    }
    
    function withdraw() external onlyOwner {
        payable(owner).transfer(address(this).balance);
    }
    
    function getRarityStats() external view returns (uint256, uint256, uint256, uint256) {
        return (
            rarityCount[Rarity.Common],
            rarityCount[Rarity.Rare],
            rarityCount[Rarity.Epic],
            rarityCount[Rarity.Legendary]
        );
    }
}
