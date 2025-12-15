# Tasks: Migration vers uv

**Input**: uv-migration-spec.md
**Created**: 2025-12-14

## Format: `[ID] [P?] [Story] Description`

---

## Phase 1: Setup

- [x] T001 [P] Creer pyproject.toml avec metadata et dependances
- [x] T002 [P] Mettre a jour .gitignore pour uv

---

## Phase 2: User Story 1 & 2 - Installation et Lock (Priority: P1)

- [x] T003 [US1] Generer uv.lock avec `uv lock`
- [x] T004 [US2] Verifier que uv.lock est fonctionnel avec `uv sync`

**Checkpoint**: Installation uv fonctionnelle

---

## Phase 3: User Story 3 - Integration direnv (Priority: P2)

- [x] T005 [US3] Mettre a jour .envrc pour activer le venv uv automatiquement

**Checkpoint**: Integration direnv complete

---

## Phase 4: Retrocompatibilite

- [x] T006 [P] Conserver requirements.txt synchronise (via uv export)

---

## Phase 5: Documentation

- [x] T007 [P] Mettre a jour constitution.md avec principe uv
- [x] T008 [P] Mettre a jour README.md avec instructions uv

---

## Dependencies

1. T001, T002 → en parallele
2. T003 → depend de T001
3. T004 → depend de T003
4. T005 → depend de T004
5. T006 → depend de T003
6. T007, T008 → apres implementation
