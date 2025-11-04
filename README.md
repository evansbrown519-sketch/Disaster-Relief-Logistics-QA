# Disaster-Relief-Logistics-QA

Assure quality and timeliness of relief supply chains with verifiable evidence on-chain. This Clarinet project provides two Clarity smart contracts to track delivery audits and corrective actions (CAPA) for humanitarian shipments.

## Goals
- Tamper-evident delivery records per shipment ID
- Verifiable audit evidence: ETA adherence, condition, completeness, and geotagged proof
- Corrective action plans with clear accountability and outcome checks
- Simple, auditable on-chain state without cross-contract calls

## Contracts

### 1) delivery-audit
Tracks shipment lifecycle evidence.
- Register shipments with ETA and recipient
- Record audits: condition notes, completeness status, and geotagged proof
- Update ETA (e.g., reroutes) with justification
- Read-only helpers to fetch shipment and audit data

Data highlights:
- Shipment ID: uint
- ETA: uint (block height or epoch seconds depending on process policy)
- Condition: short ASCII notes (bounded)
- Completeness: bool
- Geotagged proof: latitude/longitude (scaled int) and optional ASCII ref (e.g., IPFS CID)

### 2) relief-capa
Implements corrective and preventive actions linked to a shipment ID.
- Record bottleneck causes and reroute plans
- Assign accountability to a principal
- Mark outcome checks and store verification notes

Data highlights:
- Cause, plan, and notes as bounded ASCII strings
- Accountability principal
- Status flags for tracking CAPA closure

## Roles
- Contract owner (admin): may manage allowed auditors and perform sensitive updates
- Auditors: principals permitted to write audit records
- Public read-only functions for transparency

## Development
- Stack: Clarinet + Vitest environment for testing
- No cross-contract calls; each contract manages its own state

## Commands
- Create new contract: `clarinet contract new <name>`
- Check syntax: `clarinet check`
- Run tests: `npm run test`

## Project Structure
- `contracts/`: Clarity contracts (`.clar`)
- `tests/`: TypeScript unit tests powered by `vitest-environment-clarinet`
- `Clarinet.toml`: Project configuration
- `settings/*`: Network settings

## Security & Limits
- Bounded ASCII/buffer fields to prevent oversized writes
- Basic access control for mutation functions
- No external calls; upgrades require on-chain deployment flow

## License
MIT