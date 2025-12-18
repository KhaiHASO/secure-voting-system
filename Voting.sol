// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract Voting {
    // 1. Structs: Yêu cầu lưu id và voteCount [cite: 114]
    struct Candidate {
        uint id;
        uint voteCount;
    }

    Candidate[] public candidates;
    
    // 2. RBAC: ElectionOfficial role được thêm candidate [cite: 115]
    address public electionOfficial;
    
    // 3. Time-Lock: Chỉ được vote trong khung giờ [cite: 117]
    uint public votingStart;
    uint public votingEnd;

    // 4. One-Person-One-Vote: Dùng mapping để chặn bầu 2 lần [cite: 119]
    mapping(address => bool) public hasVoted;

    // Constructor thiết lập thời gian bầu cử (tính bằng phút)
    constructor(uint _durationMinutes) {
        electionOfficial = msg.sender;
        votingStart = block.timestamp;
        votingEnd = block.timestamp + (_durationMinutes * 1 minutes);
    }

    modifier onlyOfficial() {
        require(msg.sender == electionOfficial, "Not election official");
        _;
    }

    modifier onlyDuringVoting() {
        require(block.timestamp >= votingStart && block.timestamp <= votingEnd, "Voting is not active");
        _;
    }

    // Official thêm ứng cử viên
    function addCandidate(uint _id) external onlyOfficial {
        candidates.push(Candidate(_id, 0));
    }

    // Voter bỏ phiếu
    function vote(uint _candidateIndex) external onlyDuringVoting {
        // Kiểm tra (Unit Test sẽ cần trigger lỗi này) 
        require(!hasVoted[msg.sender], "Error: You have already voted"); 
        require(_candidateIndex < candidates.length, "Invalid candidate");

        // Cập nhật trạng thái
        hasVoted[msg.sender] = true;
        candidates[_candidateIndex].voteCount++;
    }
}