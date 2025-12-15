# Tasks: Vagrant Best Practices

**Input**: spec.md - Appliquer les bonnes pratiques Vagrant
**Created**: 2025-12-14

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (US1, US2, US3, US4)

---

## Phase 1: Setup

**Purpose**: Préparation des fichiers de configuration

- [x] T001 [P] Créer le fichier vagrant.yaml.example avec la structure de configuration
- [x] T002 [P] Ajouter vagrant.yaml au .gitignore

---

## Phase 2: User Story 1 - Configuration Externalisée (Priority: P1)

**Goal**: Permettre la personnalisation du cluster via vagrant.yaml

- [x] T003 [US1] Ajouter le chargement YAML au début du Vagrantfile
- [x] T004 [US1] Refactorer la définition des nodes pour utiliser la config externe
- [x] T005 [US1] Implémenter le fallback vers les valeurs par défaut
- [x] T006 [US1] Externaliser la configuration de la box

**Checkpoint**: Configuration externalisée fonctionnelle

---

## Phase 3: User Story 2 - Validation des Prérequis (Priority: P2)

**Goal**: Vérifier les prérequis avant le démarrage

- [x] T007 [US2] Ajouter la validation du plugin vagrant-libvirt
- [x] T008 [US2] Ajouter un avertissement sur les ressources système
- [x] T009 [US2] Déclarer les plugins requis avec config.vagrant.plugins

**Checkpoint**: Validation des prérequis fonctionnelle

---

## Phase 4: User Story 3 - Messages Post-Démarrage (Priority: P2)

**Goal**: Afficher les informations utiles après le démarrage

- [x] T010 [US3] Ajouter config.vm.post_up_message avec les infos du cluster
- [x] T011 [US3] Inclure les IPs, commandes SSH et URLs utiles

**Checkpoint**: Messages post-up informatifs

---

## Phase 5: User Story 4 - Sécurité et Robustesse (Priority: P3)

**Goal**: Appliquer les bonnes pratiques de sécurité

- [x] T012 [US4] Configurer les timeouts (boot_timeout, graceful_halt_timeout)
- [x] T013 [US4] Ajouter la gestion des locales (LC_ALL)
- [x] T014 [US4] Activer SSH agent forwarding
- [x] T015 [US4] Améliorer les commentaires de documentation

**Checkpoint**: Sécurité et robustesse appliquées

---

## Phase 6: Documentation

**Purpose**: Mise à jour de la documentation

- [x] T016 [P] Mettre à jour constitution.md avec les nouvelles pratiques
- [x] T017 [P] Mettre à jour README.md avec la section configuration

---

## Dependencies & Execution Order

1. **Phase 1 (Setup)**: T001, T002 en parallèle
2. **Phase 2 (US1)**: T003 → T004 → T005 → T006 (séquentiel)
3. **Phase 3 (US2)**: T007, T008, T009 (peut être parallélisé)
4. **Phase 4 (US3)**: T010 → T011
5. **Phase 5 (US4)**: T012, T013, T014, T015 en parallèle
6. **Phase 6 (Doc)**: T016, T017 en parallèle (après implémentation)
