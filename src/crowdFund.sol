// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract CrowdFund {

    /* =============================================================
                            STEP 1
       Create the Campaign struct.
       It must store:
       - owner (address)
       - goal (uint256)
       - pledged amount (uint256)
       - start time (uint256)
       - end time (uint256)
       - claimed status (bool)
    ============================================================= */
    
    // TODO: Define struct here
    struct Campaign{
        address owner;
        uint256 goal;
        uint256 pledged;
        uint256 startAt;
        uint256 endAt;
        bool claimed;
    }



    /* =============================================================
                            STEP 2
       Create state variables:
       - campaignCount (uint256)
       - mapping from campaignId to Campaign
       - nested mapping to track how much each address pledged
    ============================================================= */
    
    // TODO: Declare campaignCount
    uint256 campaignCount;
    
    // TODO: Declare campaigns mapping
    mapping(uint256 => Campaign) public campaigns;
    
    // TODO: Declare pledgedAmount nested mapping
    mapping(address => mapping(uint256 => uint256)) public pledgedAmount;



    /* =============================================================
                            STEP 3
       Create the create() function.
       It should:
       - Accept goal and duration
       - Increment campaignCount
       - Create a new Campaign struct
       - Set owner to msg.sender
       - Set pledged to 0
       - Set startAt to current block.timestamp
       - Set endAt to block.timestamp + duration
       - Set claimed to false
    ============================================================= */
    
    // TODO: Implement create()
    function create(uint256 _goal, uint256 _duration)external{
        require(_goal > 0, "Goal must be greater than 0");
        require(_duration > 0, "Duration must be greater than 0");

        campaignCount++;

        Campaign storage newCampaign = campaigns[campaignCount];
        newCampaign.owner = msg.sender;
        newCampaign.goal = _goal;
        newCampaign.pledged = 0;
        newCampaign.startAt = block.timestamp;
        newCampaign.endAt = block.timestamp + _duration;
        newCampaign.claimed = false;

    }



    /* =============================================================
                            STEP 4
       Create the pledge() function.
       It should:
       - Be payable
       - Take campaign ID
       - Check campaign has not ended
       - Increase total pledged
       - Increase user’s pledged amount
    ============================================================= */
    
    // TODO: Implement pledge()
    function pledge(uint256 _campaignId) payable external{
        require(_campaignId > 0 && _campaignId <= campaignCount, "Invalid campaign ID");
        
        Campaign storage campaign = campaigns[_campaignId];
        require(block.timestamp < campaign.endAt, "Campaign has ended");
        require(msg.value > 0, "pledge amount must be greater than 0");

        campaign.pledged += msg.value;
        pledgedAmount[msg.sender][_campaignId]+= msg.value;
    }



    /* =============================================================
                            STEP 5
       Create the claim() function.
       It should:
       - Allow only campaign owner
       - Require campaign ended
       - Require goal reached
       - Require not already claimed
       - Mark claimed = true
       - Transfer total pledged to owner
    ============================================================= */
    
    // TODO: Implement claim()

    function claim(uint256 _campaignId)external{
        require(_campaignId > 0 && _campaignId<= campaignCount, "Invalid campaign ID");
        Campaign storage campaign = campaigns[_campaignId];
        require(msg.sender == campaign.owner, "allowed to campaign owner only");
        require(block.timestamp > campaigns[_campaignId].endAt, "Campaign has ended");
        require(!campaign.claimed, "Already claimed");

        campaign.claimed = true;

        (bool success,) = payable(campaign.owner).call{value: campaign.pledged}("");
        require(success, "Transfer failed");
    }

    /* =============================================================
                            STEP 6
       Create the refund() function.
       It should:
       - Require campaign ended
       - Require goal NOT reached
       - Get user pledged amount
       - Set user pledged amount to 0
       - Transfer ETH back to user
    ============================================================= */
    
    // TODO: Implement refund()
    function refund(uint256 _campaignId)external {
        require(_campaignId > 0 && _campaignId<= campaignCount, "Invalid. campaign ID");
        Campaign storage campaign = campaigns[_campaignId];
        require(block.timestamp > campaign.endAt, "Campaign has not ended");
        require(campaign.pledged < campaign.goal, "Goal reached");

        uint256 userPledgedAmount = pledgedAmount[msg.sender][_campaignId];
        require(userPledgedAmount > 0, "Nothing to refund");
        
        pledgedAmount[msg.sender][_campaignId] = 0;
        
        (bool success,) = payable(msg.sender).call{value: userPledgedAmount}("");
        require(success, "Transfer failed");
    }

}