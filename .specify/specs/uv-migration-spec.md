# Feature Specification: Migration vers uv

**Feature Branch**: `feature/003-uv-migration`
**Created**: 2025-12-14
**Status**: Approved
**Input**: Migrer la gestion des dependances Python de pip vers uv

## User Scenarios & Testing

### User Story 1 - Installation rapide des dependances (Priority: P1)

En tant que developpeur, je veux installer les dependances Python en moins de 2 secondes avec uv, afin de gagner du temps lors du setup initial.

**Why this priority**: Amelioration immediate de l'experience developpeur

**Independent Test**: Executer `uv sync` et verifier que toutes les dependances sont installees

**Acceptance Scenarios**:

1. **Given** un clone frais du projet, **When** `uv sync`, **Then** toutes les dependances sont installees en < 5s
2. **Given** un environnement existant, **When** `uv sync`, **Then** seules les dependances manquantes sont installees

---

### User Story 2 - Reproductibilite avec lock file (Priority: P1)

En tant que developpeur, je veux un fichier de lock pour garantir les memes versions sur toutes les machines.

**Why this priority**: Evite les bugs "works on my machine"

**Independent Test**: Verifier que `uv.lock` est genere et versionne

**Acceptance Scenarios**:

1. **Given** `pyproject.toml` defini, **When** `uv lock`, **Then** `uv.lock` est cree avec versions exactes
2. **Given** `uv.lock` existant, **When** `uv sync`, **Then** versions identiques installees

---

### User Story 3 - Integration direnv (Priority: P2)

En tant que developpeur utilisant direnv, je veux que l'environnement uv soit active automatiquement.

**Why this priority**: Seamless developer experience

**Independent Test**: Entrer dans le repertoire et verifier que le venv uv est actif

**Acceptance Scenarios**:

1. **Given** direnv configure, **When** `cd vagrant-k8s-cluster`, **Then** venv uv actif automatiquement

---

### Edge Cases

- Que se passe-t-il si uv n'est pas installe ? → Message d'erreur clair avec instructions
- Retrocompatibilite avec pip ? → requirements.txt conserve pour compatibilite

## Requirements

### Functional Requirements

- **FR-001**: Le projet DOIT avoir un `pyproject.toml` valide
- **FR-002**: Le projet DOIT generer un `uv.lock` pour la reproductibilite
- **FR-003**: Le `.envrc` DOIT activer automatiquement le venv uv
- **FR-004**: Le `requirements.txt` DOIT etre conserve pour retrocompatibilite
- **FR-005**: Le README DOIT documenter les deux methodes (uv et pip)

### Configuration pyproject.toml

```toml
[project]
name = "vagrant-k8s-cluster"
version = "1.0.0"
requires-python = ">=3.10"
dependencies = [
    "ansible>=2.14",
    "ansible-lint>=25.0",
    "pre-commit>=4.0",
]

[tool.uv]
dev-dependencies = []
```

## Success Criteria

- **SC-001**: `uv sync` installe toutes les dependances en < 5 secondes
- **SC-002**: `uv.lock` est present et versionne dans git
- **SC-003**: Documentation mise a jour avec instructions uv
- **SC-004**: Retrocompatibilite pip preservee
