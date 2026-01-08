# OurToken

A Foundry-based ERC20 token implementation using OpenZeppelin contracts.

## Overview

This project demonstrates a complete ERC20 token setup with deployment scripts and comprehensive testing, built using the Foundry framework.
This is a learning project. Created based on the first section of https://updraft.cyfrin.io/courses/advanced-foundry.

## Dependencies

- **Foundry**: Smart contract development framework
- **OpenZeppelin Contracts**: Battle-tested smart contract libraries including ERC20 implementation
- **Forge Standard Library**: Testing and utility functions for Foundry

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
