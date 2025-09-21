// SPDX-License-Identifier: Unlicense
pragma solidity ^0.8.13;
import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract StakingContract { 
    mapping(address => uint) balances;
    mapping(address => uint) unclaimedRewards;
    mapping(address => uint) lastUpdatedTime;


    function stake() public  {
        require(msg.value > 0);
        if(!lastUpdatedTime[msg.sender]){
            lastUpdatedTime[msg.sender] = block.timestamp;
        } else{
            unclaimedRewards[msg.sender] = (block.timestamp - lastUpdatedTime[msg.sender]) * balances[msg.sender];
            lastUpdatedTime[msg.sender] = block.timestamp
        }
        balances[msg.sender] += msg.value;
    } 


    function unstake(uint _amount) public payable {
        require(_amount <= balances[msg.sender]);
        unclaimedRewards[msg.sender] = (block.timestamp - lastUpdatedTime[msg.sender]) * balances[msg.sender];
        lastUpdatedTime[msg.sender] = block.timestamp

        payable(msg.sender).transfer(_amount);
        balances[msg.sender] -= _amount;
    }

    function getRewards(address _address) public view {
        uint currentReward = unclaimedRewards[_address];
        uint updateTime = lastUpdatedTime[_address];
        uint newReward = (block.timestamp - updateTime) * balances[_address] ;
        return newReward + currentReward;

    }


    function claimRewards() public payable{
        uint currentReward = unclaimedRewards[msg.sender];
        uint updateTime = lastUpdatedTime[msg.sender];
        uint newReward = (block.timestamp - updateTime) * balances[msg.sender] * 0.07;
        payable(msg.sender).transfer(newReward + currentReward);
        unclaimedRewards[msg.sender] = 0;
        lastUpdatedTime[msg.sender] = block.timestamp;
    }

    function balanceOf(address account) public view returns(uint){
        return balances[account];
    }

}