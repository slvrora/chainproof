// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;


contract ChainProof {

    /// The address that deployed this contract. Only this address may issue
    /// credentials.
    address private immutable admin;

   
    /** 
     * NON-TRANSFERABILITY DESIGN
     * Credentials are stored inside a mapping keyed by the RECIPIENT'S wallet
     * address (`credentials[address]`). There is no transfer function, no
     * approval mechanism, and no way for any external caller, including the
     * admin, to move a credential from one address to another after it has
     * been written.
     */
    struct Credential {
        string  title;
        uint8   level;      
        uint256 issuedAt;   
    }

   
    ///      credentials[wallet] => ordered list of all credentials ever issued to that wallet.
    ///      Members can accumulate an unbounded number of credentials over time.
    mapping(address => Credential[]) private credentials;

    /**
     *      Duplicate-prevention index.
     *      credentialExists[wallet][title] => true if that title has already
     *      been issued to that wallet.
     *
     *      DUPLICATE HANDLING DECISION: REJECT
     *      If the admin attempts to issue a credential with a title that has
     *      already been recorded for the same address, the transaction reverts.
     *
     *      Reasoning: a credential title represents a unique achievement
     *      (e.g. "Completed BlockBase").  Issuing the same achievement twice
     *      would silently inflate the recipient's trust score without any real
     *      additional contribution, which is exactly the kind of quiet gaming
     *      we want to prevent.  Rejecting duplicates forces the admin to create
     *      meaningfully distinct titles (e.g. "Completed BlockBase 2.0") if the
     *      same member genuinely repeats a programme, keeping the ledger honest.
     */
    mapping(address => mapping(string => bool)) private credentialExists;

  
    event CredentialIssued(address to,string title, uint8 level, uint256 issuedAt);

  
    /**
     *      Captures the deployer as the permanent admin.
     *      Because admin is immutable, this assignment is the only time it
     *      can ever be written.
     */
    constructor() {
        admin = msg.sender;
    }

  
    ///  Reverts if the caller is not the admin.
    ///  Applied to any state-changing function that should be admin-only.
    modifier onlyAdmin() {
        require(msg.sender == admin, "caller is not the admin");
        _;
    }

  
    /// Issue a credential to a member wallet address.
    
    function issueCredential(address to, string memory title, uint8 level) public onlyAdmin {
        require(to != address(0),             "cannot issue to zero address");
        require(bytes(title).length > 0,      "title cannot be empty");
        require(level >= 1 && level <= 3,     "level must be 1, 2, or 3");
        require(!credentialExists[to][title], "credential title already issued to this address");

        // Mark this title as issued before pushing to the array .
        credentialExists[to][title] = true;

        // Append the new credential to the recipient's credential list.
        credentials[to].push(Credential({
            title:    title,
            level:    level,
            issuedAt: block.timestamp
        }));

        emit CredentialIssued(to, title, level, block.timestamp);
    }

    /**
     *  Returns the full credential list for any wallet address.
     *  Public and view — anyone can query any address's history.
     *  The transparency is what makes the proof
     *  meaningful to third parties (recruiters, DAOs, etc.).
     */
    function getCredentials(address member) public view returns (Credential[] memory) {
        return credentials[member];
    }

    /**
     * Computes a trust score for any wallet address.
     *
     * TRUST SCORE FORMULA
     *   score = Sum(level²)  +  floor(count / 3) × 3
     *
     * Component 1 : Sum(level²)
     *   Each credential contributes the square of its level to the score:
     *     Basic (1)        =>  1 point
     *     Intermediate (2) =>  4 points
     *     Advanced (3)     =>  9 points
     *   Squaring level means higher-tier credentials are disproportionately
     *   valuable. A single Advanced credential (9 pts) is worth five Basic
     *   ones. This discourages spamming low-effort tasks.
     *
     * Component 2 : Consistency bonus: floor(count / 3) × 3
     *   Every third credential earned (regardless of level) adds a flat 3-point
     *   bonus. This rewards sustained involvement, someone who has contributed
     *   consistently over a long period gets recognition for that pattern of
     *   behaviour, not just the peak difficulty of any single achievement.
     *
     * Why this combination?
     *   Neither quality alone nor quantity alone should be sufficient.  An
     *   advanced one-time contributor and a persistent low-level participant
     *   both deserve recognition; the formula rewards the interaction between
     *   the two. It is also not trivially gameable: farming Basic credentials
     *   yields only 1 pt each (plus a slow consistency bonus), making it far
     *   less efficient than earning a genuine Advanced credential.
     *
     */
    function getTrustScore(address user) public view returns(uint256){
        uint256 score = 0;
        uint256 count = credentials[user].length;

        for (uint256 i = 0; i < count; i++) {
            uint256 lvl = credentials[user][i].level;
            score += lvl * lvl;   // level² contribution
        }

        score += (count / 3) * 3; 
        return score;
    }

    /**
     *         Checks whether the caller has sufficient trust score to be granted access.
     *
     *         The threshold of 20 was chosen so that at least two meaningful
     *         credentials (e.g. two Advanced, or a mixed set) are required.
     */
    function accessGranted() public view returns (bool) {
        require( getTrustScore(msg.sender) >= 20, "trust score below required threshold");
        return true;
    }


    // Returns the admin address.
    function getAdmin() external view returns (address) {
        return admin;
    }

    // Returns the number of credentials issued to a wallet.
    function getCredentialCount(address member) external view returns (uint256) {
        return credentials[member].length;
    }
}

