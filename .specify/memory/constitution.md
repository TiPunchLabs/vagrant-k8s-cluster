# Vagrant K8s Cluster Constitution

## Vision du Projet

Fournir une solution **clé en main** pour déployer un cluster Kubernetes local multi-nœuds en quelques minutes, avec une automatisation complète basée sur **Vagrant**, **Ansible** et **kubeadm**.

## Core Principles

### I. Infrastructure as Code (IaC)

- Toute l'infrastructure est définie en code versionné (Vagrantfile, playbooks Ansible)
- Les configurations doivent être reproductibles et idempotentes
- Pas de configuration manuelle sur les VMs - tout passe par Ansible

### II. Modularité et Rôles Ansible

- Chaque composant est isolé dans un rôle Ansible indépendant
- Les rôles doivent être réutilisables et bien documentés
- Structure standard : `tasks/`, `vars/`, avec tags pour exécution sélective
- Nomenclature des rôles : `cfg_*` (configuration), `inst_*` (installation), `init_*` (initialisation)

### III. Qualité du Code (NON-NÉGOCIABLE)

- **Pre-commit hooks obligatoires** avant tout commit :
  - `ansible-lint` (local via `uv run`) pour valider les playbooks
  - `yamllint` pour le formatage YAML (config compatible ansible-lint)
  - `shellcheck` et `shfmt` pour les scripts shell
  - `terraform_fmt/validate/tflint` pour Terraform
- **Configuration ansible-lint** (`.ansible-lint`) :
  - Règles désactivées : `no-changed-when`, `line-length`, `var-naming[no-role-prefix]`
  - Chemins exclus : `.cache/`, `.venv/`, `complements/`
- **Configuration yamllint** (`.yamllint`) compatible avec ansible-lint
- Aucun commit ne doit contenir de clés privées (hook `detect-private-key`)
- Tous les fichiers YAML doivent commencer par `---`

### IV. Reproductibilité et Idempotence

- Les playbooks doivent être idempotents (exécutables plusieurs fois sans effet de bord)
- Utilisation de conditions `when:` pour éviter les réexécutions inutiles
- Vérification de l'état avant action (ex: `stat`, `service_facts`)

### V. Documentation Intégrée

- README complet avec instructions de démarrage rapide
- Variables documentées dans `group_vars/` et `vars/` des rôles
- Commentaires dans le code pour les parties complexes

### VI. Bonnes Pratiques Vagrant (HashiCorp)

- **Configuration externalisée** : Fichier `vagrant.yaml` pour personnaliser sans modifier le Vagrantfile
- **Validation des prérequis** : Vérification automatique des plugins et ressources avant démarrage
- **Messages post-up** : Affichage des informations utiles (IPs, commandes SSH, URLs)
- **Gestion des locales** : `LC_ALL=en_US.UTF-8` pour éviter les erreurs
- **Timeouts explicites** : `boot_timeout` et `graceful_halt_timeout` configurés
- **SSH agent forwarding** : Activé pour faciliter les opérations Git
- **Boxes officielles** : Utilisation exclusive des boxes Bento (recommandées HashiCorp)

### VII. Gestion des Dépendances Python (uv)

- **uv** comme gestionnaire de paquets (ultra-rapide, écrit en Rust)
- **pyproject.toml** pour la définition moderne des dépendances
- **uv.lock** versionné pour la reproductibilité exacte
- **requirements.txt** maintenu pour rétrocompatibilité (généré via `uv export`)
- **direnv** pour activation automatique du venv

## Architecture Technique

### Cluster Kubernetes

| Composant | Version | Description |
|-----------|---------|-------------|
| Kubernetes | 1.33.x | Orchestration de conteneurs |
| containerd | latest | Runtime de conteneurs |
| runc | latest | Runtime OCI |
| Calico | 3.29.3 | CNI (réseau des pods) |
| Dashboard | 2.7.0 | Interface web Kubernetes |
| Metrics Server | latest | Métriques des ressources |

### Infrastructure VMs

| Nœud | IP | RAM | CPU | Rôle |
|------|-----|-----|-----|------|
| k8s-controlplan | 192.168.122.70 | 6 Go | 3 | Control Plane |
| k8s-node1 | 192.168.122.71 | 4 Go | 3 | Worker |
| k8s-node2 | 192.168.122.72 | 4 Go | 3 | Worker |

### Stack Technologique

| Outil | Version | Usage |
|-------|---------|-------|
| Vagrant | ≥ 2.3 | Provisioning des VMs |
| libvirt/KVM | - | Hyperviseur |
| Ansible | ≥ 2.14 | Automatisation |
| Python | ≥ 3.10 | Dépendances Ansible |
| uv | latest | Gestionnaire de paquets Python |
| Terraform | ≥ 1.11 | Gestion GitHub (optionnel) |

## Structure du Projet

```
.
├── Vagrantfile                 # Définition des VMs (libvirt)
├── vagrant.yaml.example        # Template de configuration Vagrant
├── pyproject.toml              # Dépendances Python (uv)
├── uv.lock                     # Lock file pour reproductibilité
├── requirements.txt            # Rétrocompatibilité pip
├── playbook.yml                # Playbook principal Ansible
├── group_vars/all/main.yml     # Variables globales du cluster
├── roles/                      # Rôles Ansible modulaires
│   ├── cfg_nodes/              # Configuration de base
│   ├── cfg_containerd/         # Installation containerd
│   ├── cfg_kubeadm_kubelet_kubectl/  # Outils K8s
│   ├── inst_runc/              # Runtime runc
│   ├── inst_cni/               # Plugins CNI
│   ├── inst_cri_tools/         # Outils CRI
│   ├── init_kubeadm/           # Initialisation cluster
│   ├── join_workers/           # Jointure workers
│   └── kubectl_cheat_sheet/    # Config kubectl
├── terraform/                  # Module Terraform GitHub
├── complements/                # Manifests K8s additionnels
├── .pre-commit-config.yaml     # Hooks de qualité
├── .ansible-lint               # Config ansible-lint
├── .yamllint                   # Config yamllint
└── vagrant_manager.sh          # Script de gestion VMs
```

## Workflow de Développement

### Avant de Contribuer

```bash
# Avec uv (recommandé)
uv sync
uv run pre-commit install

# Ou avec pip (rétrocompatibilité)
pip install -r requirements.txt
pre-commit install
```

### Ajout d'un Nouveau Rôle

1. Créer la structure : `roles/<nom_role>/{tasks,vars}/main.yml`
2. Définir les variables avec valeurs par défaut
3. Ajouter les tags appropriés
4. Intégrer au `playbook.yml`
5. Documenter l'usage

### Validation des Changements

```bash
# Linting Ansible
ansible-lint playbook.yml

# Validation complète pre-commit
pre-commit run --all-files

# Test du provisioning
vagrant provision --debug
```

## Contraintes de Sécurité

- **Aucune clé privée** dans le repository (hook de détection)
- **Vault Ansible** obligatoire pour les secrets (`vault/`)
- Désactivation du swap sur les nœuds
- Configuration systemd sécurisée pour containerd et kubelet
- Isolation réseau avec Calico

## Roadmap

- [ ] Intégration Helm
- [ ] Monitoring Prometheus/Grafana
- [ ] Support LoadBalancer (MetalLB)
- [ ] Automatisation GitOps (ArgoCD)

## Governance

- Cette constitution définit les standards du projet
- Toute modification des principes core nécessite une revue et approbation
- Les PRs doivent respecter les hooks pre-commit
- La complexité ajoutée doit être justifiée

**Version**: 1.2.1 | **Ratified**: 2025-12-14 | **Last Amended**: 2025-12-14 | **Author**: Xavier GUERET
