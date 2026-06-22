// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract EventTicketingPlatform {

    enum EventType {
        None,
        Conference,
        Workshop,
        Hackathon,
        Meetup,
        Webinar,
        Summit
    }

    enum TicketTier {
        Standard,
        Premium,
        VIP
    }

    struct Ticket {
        uint256 ticketId;
        address buyer;
        string eventName;
        uint256 purchaseAmount;
        uint256 purchaseTimestamp;
        uint256 eventTimestamp;
        EventType eventType;
        TicketTier ticketTier;
    }

    mapping(uint256 => Ticket) public tickets;

    mapping(uint256 => bool) public ticketUsed;

    uint256 public totalTicketsSold;

    address public owner;

    modifier onlyOwner() {
        require(msg.sender == owner, "Not Authorized");
        _;
    }

    event TicketPurchased(
        uint256 indexed ticketId,
        address indexed buyer,
        string eventName,
        uint256 amountPaid,
        EventType eventType
    );

    constructor() {
        owner = msg.sender;
    }
// functions 
    function purchaseTicket(
        uint256 _ticketId,
        string calldata _eventName,
        uint256 _eventTimestamp,
        EventType _eventType,
        TicketTier _ticketTier
    ) external payable {

        require(msg.value > 0, "Invalid Amount");

        require(
            _eventType != EventType.None,
            "Select Event Type"
        );

        require(
            _eventTimestamp > block.timestamp,
            "Invalid Event Date"
        );

        require(
            !ticketUsed[_ticketId],
            "Ticket Exists"
        );

        tickets[_ticketId] = Ticket({
            ticketId: _ticketId,
            buyer: msg.sender,
            eventName: _eventName,
            purchaseAmount: msg.value,
            purchaseTimestamp: block.timestamp,
            eventTimestamp: _eventTimestamp,
            eventType: _eventType,
            ticketTier: _ticketTier
        });

        ticketUsed[_ticketId] = true;

        totalTicketsSold++;

        emit TicketPurchased(
            _ticketId,
            msg.sender,
            _eventName,
            msg.value,
            _eventType
        );
    }

    function getDaysUntilEvent(
        uint256 _ticketId
    ) public view returns (uint256 daysRemaining) {

        require(
            ticketUsed[_ticketId],
            "Ticket does not exist"
        );

        Ticket memory ticket = tickets[_ticketId];

        return (
            ticket.eventTimestamp - block.timestamp
        ) / 1 days;
    }

    function calculateRefundAmount(
        uint256 _ticketId
    ) public view returns (uint256 refundAmount) {

        require(
            ticketUsed[_ticketId],
            "Ticket does not exist"
        );

        uint256 daysRemaining =
            getDaysUntilEvent(_ticketId);

        uint256 purchaseAmount =
            tickets[_ticketId].purchaseAmount;

        if (daysRemaining >= 30) {
            return (purchaseAmount * 80) / 100;
        }

        if (daysRemaining >= 15) {
            return (purchaseAmount * 50) / 100;
        }

        if (daysRemaining >= 7) {
            return (purchaseAmount * 25) / 100;
        }

        return 0;
    }

    function getTicketSummary(
        uint256 _ticketId
    )
        external
        view
        returns (
            address buyer,
            uint256 purchaseAmount,
            TicketTier tier
        )
    {
        require(
            ticketUsed[_ticketId],
            "Ticket does not exist"
        );

        Ticket memory ticket =
            tickets[_ticketId];

        return (
            ticket.buyer,
            ticket.purchaseAmount,
            ticket.ticketTier
        );
    }
}
