# ADR-0009 — The default color scheme is monadnock

Status: **Accepted (2026-12-13, Larry's direction in session)** · Supersedes: the default
named in ADR-0007 decision 3 (`sunapee`). The four schemes, their values, and
`-colors=NAME` are unchanged.

## Context

ADR-0007 made `sunapee` the scheme you get when you do not pass `-colors`. Larry
uses the dark scheme and asked for it to be the default.

## Decision

`Palette.default` is `monadnock` on both hosts. `snarf -colors=sunapee` still
selects the previous default. The accept goldens that pin the default frame are
re-frozen against `monadnock`.

## Consequences

A start with no `-colors` flag is dark. Help, the README, and the usage line
name `monadnock` as the default. `sunapee` remains a selectable scheme.
