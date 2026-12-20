const {expect}=require("chai"); const {ethers}=require("hardhat");
describe("Treasury",function(){
 it("single owner cannot drain; threshold execute pays explicit recipient once",async function(){
  const [a,b,recipient]=await ethers.getSigners();
  const C=await ethers.getContractFactory("Treasury"); const c=await C.deploy([a.address,b.address],2);
  await a.sendTransaction({to:await c.getAddress(),value:ethers.parseEther("2")});
  expect(c.releaseFunds).to.equal(undefined);
  await c.connect(a).propose(recipient.address,ethers.parseEther("1"));
  await c.connect(a).approve(0);
  await expect(c.connect(a).execute(0)).to.be.revertedWith("insufficient approvals");
  await expect(c.connect(a).approve(0)).to.be.revertedWith("already approved");
  await c.connect(b).approve(0);
  const before=await ethers.provider.getBalance(recipient.address);
  await c.connect(b).execute(0);
  expect(await ethers.provider.getBalance(recipient.address)-before).to.equal(ethers.parseEther("1"));
  await expect(c.connect(b).execute(0)).to.be.revertedWith("executed");
 });
 it("rejects bad constructor sets",async function(){
  const [a]=await ethers.getSigners(); const C=await ethers.getContractFactory("Treasury");
  await expect(C.deploy([a.address],0)).to.be.revertedWith("bad required");
  await expect(C.deploy([a.address,a.address],1)).to.be.revertedWith("duplicate owner");
  await expect(C.deploy([ethers.ZeroAddress],1)).to.be.revertedWith("zero owner");
 });
});
