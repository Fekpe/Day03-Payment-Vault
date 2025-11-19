// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

/**
 * @title Payment Vault
 * @author ZerosAndOnes
 * @notice A secure payment vault implementing pull payment pattern with reentrancy protection.
 * @dev Implements checks-effects-interactions pattern and custom reentrancy guard.
 */

contract PaymentVault {

    // Errors
    /// @notice Thrown when deposit amount is zero.
    error ZeroDeposit();
    /// @notice Thrown when withdrawal amount is zero
    error ZeroWithdrawal();
    /// @notice Thrown when withradawal amount exceeds balance
    error InsufficientBalance();
    /// @notice Thrown when ETH transfer fails.
    error TransferFailed();
    /// @notice Thrown when reentrant call is detected
    error ReentrancyDetected();

    // Events
    /// @notice Emitted when a deposit is made
    /// @param user The address of the user making the deposit
    /// @param amount The amount deposited
    event DepositMade(address indexed user, uint256 amount);

    /// @notice Emitted when a withdrawal is made
    /// @param user The address of the user making the withdrawal
    /// @param amount The amount withdrawn
    event WithdrawalMade(address indexed user, uint256 amount);

    // State Variables
    /// @notice Tracks each user's deposited balance
    /// @dev Maps user address to their ETH balance in wei
    mapping(address => uint256) private balances;

    /// @notice Reentrancy guard state variable
    /// @dev 1 = unlocked, 2 = locked
    uint256 private locked; 

    // Modifiers
    /**
     * @notice Modifier to prevent reentrant calls.
     * @dev Implements a simple reentrancy guard: 1 = unlocked, 2 = locked.
     */
    modifier nonReentrant() {
        if (locked == 2) {
            revert ReentrancyDetected();
        }
        locked = 2;
        _;
        locked = 1;
    }

    // Constructor
    /**
     * @notice Initializes the payment vault.
     * @dev Sets reentrancy lock to unlocked state.
     */
    constructor() {
        // Initialize reentrancy guard to unlocked state on deployment
        locked = 1;
    }

    // Receive & Fallback Functions
    /**
     * @notice Handles plain ETH transfers (no data).
     * @dev Automatically deposits ETH to sender's balance.
     */
    receive() external payable {
        if (msg.value == 0) {
            revert ZeroDeposit();
        }
        balances[msg.sender] += msg.value;
        emit DepositMade(msg.sender, msg.value);
    }
    
    /**
     * @notice Handles ETH transfers with data.
     * @dev Reverts to prevent accidental sends with calldata.
     */
    fallback() external payable {
        revert();
    }

    // External Functions
    /**
     * @notice Deposits ETH into the vault.
     * @dev Tracks balance in mapping, emits Deposited event.
     * @custom:security Uses checks-effects-interactions pattern.
     */
    function deposit() external payable {
        if (msg.value == 0) {
            revert ZeroDeposit();
        }
        balances[msg.sender] += msg.value;
        emit DepositMade(msg.sender, msg.value);
    }
    
    /**
     * @notice Withdraws specified amount from user's balance
     * @dev Implements pull payment pattern with reentrancy protection
     * @param amount Amount of ETH to withdraw in wei
     * @custom:security Protected by nonReentrant modifier
     * @custom:security Uses low-level call for ETH transfer
     */
    function withdraw(uint256 amount) external nonReentrant {
        if (amount == 0) {
            revert ZeroWithdrawal();
        }
        if (balances[msg.sender] < amount) {
            revert InsufficientBalance();
        }

        balances[msg.sender] -= amount;

        (bool sent, ) = msg.sender.call{value: amount}("");
        if (!sent) {
            revert TransferFailed();
        }

        emit WithdrawalMade(msg.sender, amount);
    }
    
    /**
     * @notice Withdraws entire balance of the caller
     * @dev Convenience function that calls withdraw with full balance
     * @custom:security Protected by nonReentrant modifier via withdraw()
     */
    function withdrawAll() external {
        uint2526 balance = balances[msg.sender];
        if (balance == 0) {
            revert InsufficientBalance();
        }
        withdraw(balance);
    }

    // View Functions
    /**
     * @notice Returns the balance of a specific user
     * @param user Address to query
     * @return The user's balance in wei
     */
    function getBalance(address user) external view returns (uint256) {
        return balances[user];
    }
    
    /**
     * @notice Returns the total ETH held in the vault
     * @return The contract's total ETH balance in wei
     */
    function getTotalVaultBalance() external view returns (uint256) {
        return address(this).balance
    }
}