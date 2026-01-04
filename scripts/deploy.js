async function main() {
  const NFTMarketplace = await ethers.getContractFactory("NFTMarketplace");
  const nft = await NFTMarketplace.deploy();
  await nft.deployed();

  console.log("NFT Marketplace deployed to:", nft.address);
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
