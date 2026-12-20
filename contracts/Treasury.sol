// SPDX-License-Identifier: Apache-2.0
pragma solidity ^0.8.24;
/// @title Treasury - multisig propose/approve/execute. No single-owner release.
contract Treasury {
    address[] public owners; uint256 public required;
    mapping(address=>bool) public isOwner;
    struct Proposal { address to; uint256 amount; uint256 approvals; bool executed; }
    Proposal[] public proposals;
    mapping(uint256=>mapping(address=>bool)) public hasApproved;
    uint256 private _lock;
    event Proposed(uint256 indexed id,address indexed to,uint256 amount);
    event Approval(uint256 indexed id,address indexed owner);
    event FundsReleased(uint256 indexed id,address indexed to,uint256 amount);
    modifier onlyOwner(){ require(isOwner[msg.sender],"Not an owner"); _; }
    modifier nonReentrant(){ require(_lock==0,"reentrant"); _lock=1; _; _lock=0; }
    constructor(address[] memory _owners,uint256 _required){
        require(_owners.length>0,"no owners");
        require(_required>=1 && _required<=_owners.length,"bad required");
        for(uint256 i=0;i<_owners.length;i++){
            require(_owners[i]!=address(0),"zero owner");
            require(!isOwner[_owners[i]],"duplicate owner");
            isOwner[_owners[i]]=true; owners.push(_owners[i]);
        }
        required=_required;
    }
    function propose(address to,uint256 amount) external onlyOwner returns(uint256 id){
        require(to!=address(0),"zero recipient"); require(amount>0,"zero amount");
        id=proposals.length; proposals.push(Proposal(to,amount,0,false));
        emit Proposed(id,to,amount);
    }
    function approve(uint256 id) external onlyOwner {
        require(id<proposals.length,"no proposal");
        Proposal storage p=proposals[id];
        require(!p.executed,"executed"); require(!hasApproved[id][msg.sender],"already approved");
        hasApproved[id][msg.sender]=true; p.approvals++; emit Approval(id,msg.sender);
    }
    function execute(uint256 id) external onlyOwner nonReentrant {
        require(id<proposals.length,"no proposal");
        Proposal storage p=proposals[id];
        require(!p.executed,"executed");
        require(p.approvals>=required,"insufficient approvals");
        require(address(this).balance>=p.amount,"Insufficient balance");
        p.executed=true;
        (bool ok,)=p.to.call{value:p.amount}(""); require(ok,"transfer failed");
        emit FundsReleased(id,p.to,p.amount);
    }
    receive() external payable {}
}
