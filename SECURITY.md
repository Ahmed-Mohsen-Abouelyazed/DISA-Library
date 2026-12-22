# Security Policy

## Supported Versions

| Version | Supported |
|---------|-----------|
| 0.x.x   | ⚠️ Pre-release — security issues fixed on `main` |

## Reporting a Vulnerability

**Do not open public issues for security vulnerabilities.**

Email: **security@ahmed-mohsen-abouelyazed.github.io** (or GitHub Security Advisory)

Include:
- Affected block(s) / file(s)
- Description of the vulnerability
- Steps to reproduce (if applicable)
- Suggested fix (if known)

We will acknowledge within 48 hours and coordinate a fix timeline.

---

## Scope

This library is **industrial automation PLC code** (IEC 61131-3). Security considerations:

- **No network stack** — library runs on PLC, not exposed to internet
- **No authentication/authorization** — relies on PLC runtime security
- **Safety-critical** — faults must fail-safe (fault-first design enforced)
- **Deterministic** — no dynamic allocation, no unbounded loops

Report issues that could cause:
- Unsafe state on fault (violates fault-first pattern)
- Non-deterministic timing (violates scan cycle)
- State corruption (violates retentive strategy)
- Logic bypass (violates encapsulation)

---

## Disclosure

Coordinated disclosure preferred. Public disclosure after fix released.