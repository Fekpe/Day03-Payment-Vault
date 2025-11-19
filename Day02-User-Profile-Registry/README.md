# UserProfileRegistry

A simple on-chain registry for department user profiles (name + registration number + status).

This repository contains a minimal Solidity contract that allows users to register, update, delete, and read their own profile.

## Contract

`UserProfileRegistry.sol` (in `src/`)

- Key features:
  - Create a profile (name + regNo)
  - Update your profile
  - Delete your profile
  - Read any user's profile (view)
  - Uses custom errors and events, with NatSpec documentation for public API

## Important types

- `UserProfile` struct: { name, regNo, status }
- `IsUserActive` enum: Active, Inactive, Deferred, Suspended, Rusticated

## Functions (public API)

- `createProfile(string name, string regNo)`
  - Creates a profile for `msg.sender`.
  - Reverts if already registered or inputs are empty.

- `updateProfile(string newName, string newRegNo)`
  - Updates the caller's profile. Caller must be the profile owner.

- `deleteProfile()`
  - Deletes the caller's profile. Caller must be the profile owner.

- `getProfile(address user) -> (name, regNo, status)`
  - Returns the stored profile for `user`. Reverts if profile not found.

## Events

- `ProfileCreated(address user, string name, string regNo)`
- `ProfileUpdated(address user, string newName, string newRegNo)`
- `ProfileDeleted(address user)`

## Errors

- `NotProfileOwner(address caller)` — caller is not the profile owner
- `UserAlreadyRegistered(address user)` — creating profile when one exists
- `ProfileNotFound(address user)` — profile not found for read/update/delete
- `InvalidInput(string message)` — empty name/regNo or invalid input

## Quick usage (Foundry)

This project is set up with Foundry-style layout. To compile and test (if you have Foundry installed):

```bash
forge build
forge test
```

Deployment / interaction: deploy `UserProfileRegistry` with your favorite tooling (Foundry scripts, Hardhat, Remix, etc.).

## Notes

- This is intentionally minimal and intended for small department registries. It stores arbitrary strings on-chain — consider privacy and gas costs.
- For production use, consider access control, off-chain indexing, and limits on string sizes.

## Contact

Author: ZerosAndOnes (as recorded in contract header)
## Foundry

**Foundry is a blazing fast, portable and modular toolkit for Ethereum application development written in Rust.**

Foundry consists of:

- **Forge**: Ethereum testing framework (like Truffle, Hardhat and DappTools).
- **Cast**: Swiss army knife for interacting with EVM smart contracts, sending transactions and getting chain data.
- **Anvil**: Local Ethereum node, akin to Ganache, Hardhat Network.
- **Chisel**: Fast, utilitarian, and verbose solidity REPL.

## Documentation

https://book.getfoundry.sh/

## Usage

### Build

```shell
$ forge build
```

### Test

```shell
$ forge test
```

### Format

```shell
$ forge fmt
```

### Gas Snapshots

```shell
$ forge snapshot
```

### Anvil

```shell
$ anvil
```

### Deploy

```shell
$ forge script script/Counter.s.sol:CounterScript --rpc-url <your_rpc_url> --private-key <your_private_key>
```

### Cast

```shell
$ cast <subcommand>
```

### Help

```shell
$ forge --help
$ anvil --help
$ cast --help
```
