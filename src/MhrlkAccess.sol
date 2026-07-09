// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title MhrlkAccess
/// @notice Minimal role control for the MVP. Replace with OpenZeppelin AccessControl later if needed.
abstract contract MhrlkAccess {
    address public owner;

    mapping(address => bool) public protocolAdmins;
    mapping(address => bool) public verifiers;
    mapping(address => bool) public scoreOracles;

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event ProtocolAdminSet(address indexed account, bool allowed);
    event VerifierSet(address indexed account, bool allowed);
    event ScoreOracleSet(address indexed account, bool allowed);

    error Unauthorized();
    error ZeroAddress();

    constructor() {
        owner = msg.sender;
        protocolAdmins[msg.sender] = true;
        verifiers[msg.sender] = true;
        scoreOracles[msg.sender] = true;
        emit OwnershipTransferred(address(0), msg.sender);
        emit ProtocolAdminSet(msg.sender, true);
        emit VerifierSet(msg.sender, true);
        emit ScoreOracleSet(msg.sender, true);
    }

    modifier onlyOwner() {
        if (msg.sender != owner) revert Unauthorized();
        _;
    }

    modifier onlyProtocolAdmin() {
        if (!protocolAdmins[msg.sender]) revert Unauthorized();
        _;
    }

    modifier onlyVerifier() {
        if (!verifiers[msg.sender]) revert Unauthorized();
        _;
    }

    modifier onlyScoreOracle() {
        if (!scoreOracles[msg.sender]) revert Unauthorized();
        _;
    }

    function transferOwnership(address newOwner) external onlyOwner {
        if (newOwner == address(0)) revert ZeroAddress();
        address previousOwner = owner;
        owner = newOwner;
        protocolAdmins[newOwner] = true;
        emit OwnershipTransferred(previousOwner, newOwner);
        emit ProtocolAdminSet(newOwner, true);
    }

    function setProtocolAdmin(address account, bool allowed) external onlyOwner {
        if (account == address(0)) revert ZeroAddress();
        protocolAdmins[account] = allowed;
        emit ProtocolAdminSet(account, allowed);
    }

    function setVerifier(address account, bool allowed) external onlyProtocolAdmin {
        if (account == address(0)) revert ZeroAddress();
        verifiers[account] = allowed;
        emit VerifierSet(account, allowed);
    }

    function setScoreOracle(address account, bool allowed) external onlyProtocolAdmin {
        if (account == address(0)) revert ZeroAddress();
        scoreOracles[account] = allowed;
        emit ScoreOracleSet(account, allowed);
    }
}
