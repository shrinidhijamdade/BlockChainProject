// SPDX-License-Identifier: MIT
pragma solidity ^0.5.16;

contract ProductVerification {

    enum State { Manufactured, Distributed, InRetail, Sold }

    struct Product {
        uint productId;
        string name;
        string category;
        address manufacturer;
        address distributor;
        address retailer;
        address customer;
        State state;
        uint timestamp;
        string qrCodeHash;
    }

    mapping(uint => Product) public products;
    mapping(uint => bool) public productExists;

    event ProductAdded(uint productId, string name, address manufacturer);
    event ProductTransferred(uint productId, address from, address to, string stage);
    event ProductVerified(uint productId, bool isValid);

    modifier onlyIfExists(uint productId) {
        require(productExists[productId], "Product does not exist!");
        _;
    }

    function addProduct(
        uint _productId,
        string memory _name,
        string memory _category,
        string memory _qrCodeHash
    ) 
        public 
    {
        require(!productExists[_productId], "Product ID already used!");

        products[_productId] = Product({
            productId: _productId,
            name: _name,
            category: _category,
            manufacturer: msg.sender,
            distributor: address(0),
            retailer: address(0),
            customer: address(0),
            state: State.Manufactured,
            timestamp: block.timestamp,
            qrCodeHash: _qrCodeHash
        });

        productExists[_productId] = true;

        emit ProductAdded(_productId, _name, msg.sender);
    }

    function transferToDistributor(uint productId, address distributor)
        public
        onlyIfExists(productId)
    {
        require(msg.sender == products[productId].manufacturer, "Only manufacturer can transfer!");
        products[productId].distributor = distributor;
        products[productId].state = State.Distributed;

        emit ProductTransferred(productId, msg.sender, distributor, "Distributed");
    }

    function transferToRetailer(uint productId, address retailer)
        public
        onlyIfExists(productId)
    {
        require(msg.sender == products[productId].distributor, "Only distributor can transfer!");
        products[productId].retailer = retailer;
        products[productId].state = State.InRetail;

        emit ProductTransferred(productId, msg.sender, retailer, "Retail");
    }

    function sellToCustomer(uint productId, address customer)
        public
        onlyIfExists(productId)
    {
        require(msg.sender == products[productId].retailer, "Only retailer can sell!");
        products[productId].customer = customer;
        products[productId].state = State.Sold;

        emit ProductTransferred(productId, msg.sender, customer, "Sold");
    }

    function verifyProduct(uint productId)
        public
        view
        returns (bool, string memory, string memory)
    {
        bool valid = productExists[productId];
        return (valid, products[productId].name, products[productId].category);
    }
}

