---
adr: NNNN
title: <Short imperative phrase — "Adopt X", "Move Y to Z">
status: Proposed   # Proposed | Accepted | Superseded by NNNN | Deprecated
date: YYYY-MM-DD
deciders: <comma-separated names or GitHub handles>
---

# NNNN — <Title>

## Context

_What is the problem? What forces are at play? What constraints exist?_

_Keep it factual. Avoid adjectives. Two short paragraphs max._

## Decision

_What did we decide to do? Use the active voice and the present tense:_

> _"We use PostgreSQL as the primary store."_  (not "We will use…", not "We chose…")

## Consequences

### Positive

- _What gets better?_

### Negative

- _What gets worse, or what new problems do we accept?_

### Neutral / follow-up

- _Things we now have to do, decisions we now have to make later._

## Alternatives considered

| Option | Why rejected |
|---|---|
| _e.g._ MongoDB | Lacked the transactional guarantees the billing module requires. |

## References

- _Linked issues, prior ADRs (`[[0003]]`), external docs._
