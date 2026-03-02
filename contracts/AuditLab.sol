// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract AuditLab {
    // 진단 상태 정의 (부동산의 '판매중/완료'와 같은 원리)
    enum Status { Pending, Progress, Completed, Cancelled } 

    // 기업 진단 정보를 담는 바구니 (Struct)
    struct Audit {
        uint256 id;           // 진단 고유 번호
        address client;       // 의뢰 기업 주소 
        address expert;       // 담당 전문가 주소 
        uint256 fee;          // 수수료 (에스크로 금액) 
        string reportHash;    // 보고서 지문 (데이터 조작 방지) 
        Status status;        // 현재 진행 상태 
    }

    // 데이터 저장소 (Mapping)
    mapping(uint256 => Audit) public audits; 
    uint256 public auditCount; 


    //보안 및 검증용 모디파이어

    //1. 지정된 전문가만 통과
    modifier onlyExpert(uint256 _id){
        //이 진단의 담당 전문가가 함수를 누른 msg.sender인지 확인
        require(msg.sender == audits[_id].expert, "Only the assigned expert can submit");
        _; // 검사 통과했으면 함수 실행
    }

   // 2. 특정 상태일 때만 실행을 허용 (상태 검사)
    modifier inStatus(uint256 _id, Status _status) {
        // 현재 이 진단의 상태가 내가 원하는 상태(_status)인지 확인
        require(audits[_id].status == _status, "Invalid status for this action");
        _;
    }


    // 이벤트 (나중에 프론트엔드 팀원이 "진단 요청됐네!"라고 알 수 있게 신호를 보냅니다)
    event AuditRequested(uint256 indexed id, address indexed client, uint256 fee);

    //기업이 진단을 요청하며 수수료를 예치하는 함수
    function requestAudit(address _expert) public payable {
        // 보안 검증: 수수료가 0보다 커야 함
        require(msg.value > 0, "Fee must be greater than 0");
        // 보안 검증: 전문가는 주소가 있어야 함
        require(_expert != address(0), "Invalid expert address");

        auditCount++; // 새로운 진단 ID 생성

        // 데이터 저장 
        audits[auditCount] = Audit({
            id: auditCount,
            client: msg.sender,     // 함수를 호출한 기업의 주소
            expert: _expert,        // 선택된 전문가의 주소
            fee: msg.value,         // 보낸 ETH 금액 (에스크로 잠금)
            reportHash: "",         // 아직 보고서가 없으므로 빈값
            status: Status.Pending  // 초기 상태는 Pending(대기)
        });

        // 이벤트 발행 (프론트엔드 알림용)
        emit AuditRequested(auditCount, msg.sender, msg.value);
    }

    //보고서 제출 완료를 알리는 새로운 이벤트 정의
    event AuditCompleted(uint256 indexed id, string reportHash);

    //전문가가 보고서를 제출하고 수수료를 정산받는 함수
    
    function submitReport(uint256 _id, string memory _reportHash)
    public 
    onlyExpert(_id) 
    inStatus(_id, Status.Pending)
    {
        // [보안 검증 1] 이 진단 번호가 유효한지 확인, 공통은 모디파이러로
        require(_id > 0 && _id <= auditCount, "Invalid audit ID");

        // 2. 데이터 업데이트 (상태 변경 및 해시 기록)
        audits[_id].reportHash = _reportHash;
        audits[_id].status = Status.Completed;

        // 3. 자동 정산: 컨트랙트가 들고 있던 돈을 전문가에게 전송
        uint256 payment = audits[_id].fee;
        (bool success, ) = payable(msg.sender).call{value: payment}("");
        require(success, "Transfer failed");

        // 4. 이벤트 발행
        emit AuditCompleted(_id, _reportHash);
    }

    //특정 진단의 상세 정보를 조회할 수 있는 함수
    function getAudit(uint256 _id) public view returns(
        uint256 id,
        address client,
        address expert,
        uint256 fee,
        string memory reportHash,
        Status status
    ) {
        // 장부(audits)에서 해당 번호의 바구니를 꺼냅니다.
        Audit storage a = audits[_id];

        return(
            a.id,
            a.client,
            a.expert,
            a.fee,
            a.reportHash,
            a.status
        );
    }
}