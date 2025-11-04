# Disaster Relief Logistics: Delivery Audits and CAPA

This pull request introduces two Clarity contracts and project scaffolding to track humanitarian shipment audits and corrective actions.

What’s included

- delivery-audit: Register shipments, record audit evidence (condition, completeness, geotag, proof ref), and maintain ETA change history.
- relief-capa: Record bottleneck causes, reroute plans, accountability, and outcome checks; supports closing CAPA with timestamps.
- Access control: owner initialization and auditor allowlist (delivery-audit); owner-only writes in relief-capa.
- Clean separation: no cross-contract calls; each contract manages its own state.

Why

- Ensure tamper-evident records for last-mile delivery in disaster response.
- Provide verifiable evidence of timeliness and quality with minimal on-chain state.

How to test

- Initialize owners in each contract by calling init once.
- Use set-auditor in delivery-audit to permit writers.
- Register a shipment, record audits, and update ETA; read back counts and entries.
- Open a CAPA for the shipment, update plan/accountability, mark outcome, and close.

Notes

- Clarity version set via Clarinet.toml; contracts use bounded ASCII fields and simple counters for timestamps.
- Warnings about "potentially unchecked data" are expected for public args; they are validated via control flow.
