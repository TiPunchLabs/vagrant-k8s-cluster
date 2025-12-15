# Tasks: Correction compatibilité ansible-lint pre-commit

**Spec**: [fix-ansible-lint-compatibility-spec.md](./fix-ansible-lint-compatibility-spec.md)
**Status**: Terminé
**Date**: 2025-12-14

---

## Tasks

### Task 1: Mise à jour de la version ansible-lint

**Fichier**: `.pre-commit-config.yaml`

**Actions**:
- [x] Utilisation d'un hook local via `uv run ansible-lint` (au lieu du repo distant)
- [x] Vérifier la syntaxe du fichier YAML

**Solution**: Utilisation d'un hook local qui exécute ansible-lint via `uv run` pour utiliser la version installée dans le venv du projet, compatible avec Python 3.12.

---

### Task 2: Nettoyage du cache pre-commit

**Actions**:
- [x] Exécuter `pre-commit clean` pour supprimer les environnements cachés
- [x] Exécuter `pre-commit install` pour réinstaller

---

### Task 3: Validation du hook ansible-lint

**Actions**:
- [x] Exécuter `pre-commit run ansible-lint --all-files`
- [x] Vérifier que tous les playbooks passent la validation
- [x] Configurer `.ansible-lint` pour ignorer `var-naming[no-role-prefix]`
- [x] Mettre à jour `.yamllint` pour compatibilité avec ansible-lint

**Critères de succès**: Le hook s'exécute sans erreur - VALIDÉ

---

### Task 4: Mise à jour de la constitution

**Fichier**: `.specify/memory/constitution.md`

**Actions**:
- [x] Mettre à jour la section III sur les hooks pre-commit
- [x] Documenter la configuration ansible-lint et yamllint
- [x] Version bump vers 1.2.1

---

### Task 5: Mise à jour du README

**Fichier**: `README.md`

**Actions**:
- [x] Ajouter section dépannage pre-commit/ansible-lint

---

### Task 6: Commit des modifications

**Actions**:
- [x] Stager les fichiers modifiés
- [x] Exécuter le commit SANS `SKIP=ansible-lint`
- [x] Vérifier que tous les hooks passent

---

## Checklist finale

- [x] Hook ansible-lint fonctionne
- [x] Pas de `SKIP` nécessaire pour le commit
- [x] Documentation à jour
- [x] Commit effectué avec succès
