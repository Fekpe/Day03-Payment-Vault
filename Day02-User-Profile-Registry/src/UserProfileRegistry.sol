// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

/**
 * @title UserProfileRegistry
 * @author ZerosAndOnes
 * @notice Simple on-chain registry for department user profiles. Users can create, update, delete and read their own profile.
 * @dev Uses a mapping of address => UserProfile. Designed to be gas-efficient and minimal. NatSpec added for public API.
 */
contract UserProfileRegistry {

    // Errors
    error NotProfileOwner(address caller);
    error UserAlreadyRegistered(address user);
    error ProfileNotFound(address user);
    error InvalidInput(string message);

    // Events
    /// @notice Emitted when a user creates a profile
    /// @param user The address of the profile owner
    /// @param name The display name stored in the profile
    /// @param regNo The registration number stored in the profile
    event ProfileCreated(address indexed user, string name, string regNo);

    /// @notice Emitted when a user updates their profile
    /// @param user The address of the profile owner
    /// @param newName The new display name
    /// @param newRegNo The new registration number
    event ProfileUpdated(address indexed user, string newName, string newRegNo);

    /// @notice Emitted when a user deletes their profile
    /// @param user The address of the profile owner
    event ProfileDeleted(address indexed user);

    /// @notice Emitted when a user updates their profile status
    /// @param user The address of the profile owner
    /// @param newStatus The new status of the user
    event ProfileStatusUpdated(address indexed user, IsUserActive newStatus);
    
    // State Variables

    /// @notice Status enum for a user
    enum IsUserActive { Active, Inactive, Deferred, Suspended, Rusticated }

    /// @notice Profile struct
    /// @param name Display name
    /// @param regNo Registration number
    /// @param status Current status from IsUserActive
    struct UserProfile {
        string name;
        string regNo;
        IsUserActive status;
    }

    mapping(address => UserProfile) private profiles;
    
    // Modifiers
    modifier onlyProfileOwner(address user) {
        if (msg.sender != user) {
            revert NotProfileOwner(msg.sender);
        }
        _;
    }

    // Functions

    /// @notice Create a profile for the caller
    /// @dev Reverts if a profile already exists or inputs are empty
    /// @param name The display name to store
    /// @param regNo The registration number to store
    function createProfile(string calldata name, string calldata regNo) external {
        if (bytes(profiles[msg.sender].name).length != 0) {
            revert UserAlreadyRegistered(msg.sender);
        }
        if (bytes(name).length == 0 || bytes(regNo).length == 0) {
            revert InvalidInput("Name and RegNo cannot be empty");
        }

        profiles[msg.sender] = UserProfile({
            name: name,
            regNo: regNo,
            status: IsUserActive.Active
        });

        emit ProfileCreated(msg.sender, name, regNo);
    }

    /// @notice Update the caller's profile
    /// @dev Caller must be profile owner and inputs must be non-empty
    /// @param newName New display name
    /// @param newRegNo New registration number
    function updateProfile(string calldata newName, string calldata newRegNo) external onlyProfileOwner(msg.sender) {
        UserProfile storage profile = profiles[msg.sender];
        if (bytes(profile.name).length == 0) {
            revert ProfileNotFound(msg.sender);
        }
        if (bytes(newName).length == 0 || bytes(newRegNo).length == 0) {
            revert InvalidInput("Name and RegNo cannot be empty");
        }

        profile.name = newName;
        profile.regNo = newRegNo;

        emit ProfileUpdated(msg.sender, newName, newRegNo);
    }

    /// @notice Delete the caller's profile
    /// @dev Caller must be profile owner
    function deleteProfile() external onlyProfileOwner(msg.sender) {
        UserProfile storage profile = profiles[msg.sender];
        if (bytes(profile.name).length == 0) {
            revert ProfileNotFound(msg.sender);
        }

        delete profiles[msg.sender];

        emit ProfileDeleted(msg.sender);
    }

    /// @notice Update user status
    /// @dev Caller must be profile owner
    /// @param newStatus New status from IsUserActive enum
    function updateStatus(IsUserActive newStatus) external onlyProfileOwner(msg.sender) {
        UserProfile storage profile = profiles[msg.sender];
        if (bytes(profile.name).length == 0) {
            revert ProfileNotFound(msg.sender);
        }
        profile.status = newStatus;
        emit ProfileStatusUpdated(msg.sender, newStatus);
    }


        /// @notice Read a user's profile
        /// @dev Returns name, regNo and status. Reverts if profile not found.
        /// @param user Address of the profile owner to read
        /// @return name Display name
        /// @return regNo Registration number
        /// @return status Current status
        function getProfile(address user) external view returns (string memory name, string memory regNo, IsUserActive status) {
            UserProfile storage profile = profiles[user];
            if (bytes(profile.name).length == 0) {
                revert ProfileNotFound(user);
            }

            return (profile.name, profile.regNo, profile.status);
        }

}
