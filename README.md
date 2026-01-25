# Zig Labs

A mini laboratory to learn and experiment with Zig.

## Prerequisites

You need to have Zig installed to run the labs locally.

### Installing Zig

#### macOS
Using Homebrew:
```bash
brew install zig
```

#### Linux
Download the tarball from [ziglang.org](https://ziglang.org/download/), extract it, and add it to your PATH.
Or use your package manager (e.g., `snap install zig --classic --beta` or `pacman -S zig`).

#### Windows
Download the zip from [ziglang.org](https://ziglang.org/download/), extract it, and add the folder to your PATH.
Or use `winget install zig.zig`.

## Lab Structure
All labs must be inside the `labs` directory.

Each lab is contained in its own directory following this naming convention:
`L-<number>.<variation_number>-<name>`

Example: `labs/L-01.0-hello_world`

## How to Run Labs

You can run labs either locally (requires Zig installed) or using Docker (requires Docker installed).

### Usage

We provide a utility script to run labs easily.

```bash
./run_lab.sh <lab-directory-name> [options]
```

**Options:**
- `--mode=local` (default): Runs using your local Zig installation.
- `--mode=docker`: Runs the lab inside a Docker container.

**Example:**
```bash

# Runs by defult in Docker
./run_lab.sh L-01.basic-hello_world

# Run locally (need Zig to be installed)
./run_lab.sh L-01.basic-hello_world --mode=local

# Run Tests (always runs in Docker)
./run_lab.sh L-01.basic-hello_world --test
```

## Lab Evolution

### L-01 Accountability Series (L-01.X-accountability)
This lab series builds a simple double entry ledger system to demonstrate Zig features progressively.

- **L-01.0**: Structs. Basic `Account` struct and direct field access.
- **L-01.1**: Functions. Adding a `new()` constructor function to the struct.
- **L-01.2**: Arrays & Logic. Using `ArrayList` and manual transfer logic in `main`.
- **L-01.3**: Methods & Errors. Encapsulating logic into `withdraw`/`transfer` methods and introducing `BankingError`.
- **L-01.4**: Testing. Adding in-file `test` blocks basic unit tests.
- **L-01.5**: Modules. Moving `Account` to a separate `account.zig` file.
- **L-01.6**: Advanced Testing. Testing specific scenarios and edge cases in separate test blocks.

