# Feature Specification: Vagrant Best Practices

**Feature Branch**: `feature/002-vagrant-best-practices`
**Created**: 2025-12-14
**Status**: Approved
**Input**: Appliquer les bonnes pratiques Vagrant officielles HashiCorp au projet

## User Scenarios & Testing

### User Story 1 - Configuration Externalisée (Priority: P1)

En tant que développeur, je veux pouvoir personnaliser la configuration du cluster (RAM, CPU, IPs) sans modifier le Vagrantfile, afin de pouvoir adapter le cluster à mes ressources machine.

**Why this priority**: Flexibilité essentielle pour différentes machines de développement

**Independent Test**: Créer un fichier `vagrant.yaml` et vérifier que les valeurs sont prises en compte au `vagrant up`

**Acceptance Scenarios**:

1. **Given** un fichier `vagrant.yaml` avec `memory: 8192` pour le controlplan, **When** `vagrant up`, **Then** la VM est créée avec 8Go de RAM
2. **Given** aucun fichier `vagrant.yaml`, **When** `vagrant up`, **Then** les valeurs par défaut du Vagrantfile sont utilisées

---

### User Story 2 - Validation des Prérequis (Priority: P2)

En tant que développeur, je veux que Vagrant vérifie automatiquement les prérequis (plugins, ressources) avant le démarrage, afin d'éviter les erreurs en cours de provisioning.

**Why this priority**: Évite les erreurs frustrantes et le temps perdu

**Independent Test**: Lancer `vagrant up` sans le plugin vagrant-libvirt et voir le message d'erreur explicite

**Acceptance Scenarios**:

1. **Given** plugin vagrant-libvirt non installé, **When** `vagrant up`, **Then** message d'erreur explicite avec instructions d'installation
2. **Given** RAM insuffisante sur l'hôte, **When** `vagrant up`, **Then** avertissement affiché

---

### User Story 3 - Messages Post-Démarrage (Priority: P2)

En tant que développeur, je veux voir un résumé des informations utiles après le démarrage du cluster, afin de savoir comment accéder aux VMs et services.

**Why this priority**: Améliore l'expérience utilisateur et réduit la friction

**Independent Test**: Après `vagrant up`, vérifier que les IPs et commandes utiles s'affichent

**Acceptance Scenarios**:

1. **Given** cluster démarré, **When** provisioning terminé, **Then** affichage des IPs, commandes SSH, et URL dashboard

---

### User Story 4 - Sécurité et Robustesse (Priority: P3)

En tant que développeur, je veux que le Vagrantfile inclue les bonnes pratiques de sécurité et robustesse, afin d'avoir un environnement fiable.

**Why this priority**: Qualité et fiabilité du projet

**Independent Test**: Vérifier que le checksum de la box est validé, les timeouts configurés

**Acceptance Scenarios**:

1. **Given** téléchargement d'une box, **When** checksum incorrect, **Then** erreur et arrêt
2. **Given** VM qui ne démarre pas, **When** timeout atteint, **Then** message d'erreur explicite

---

### Edge Cases

- Que se passe-t-il si `vagrant.yaml` contient une syntaxe invalide ?
- Comment gérer les conflits d'IP si le réseau 192.168.122.x est déjà utilisé ?
- Que faire si libvirt n'est pas installé ?

## Requirements

### Functional Requirements

- **FR-001**: Le système DOIT supporter un fichier de configuration externe `vagrant.yaml`
- **FR-002**: Le système DOIT valider la présence du plugin vagrant-libvirt
- **FR-003**: Le système DOIT afficher un message post-up avec les informations du cluster
- **FR-004**: Le système DOIT configurer des timeouts explicites (boot, halt)
- **FR-005**: Le système DOIT gérer les locales pour éviter les erreurs
- **FR-006**: Le système DOIT supporter le SSH agent forwarding
- **FR-007**: Le système DOIT inclure des commentaires de documentation

### Configuration Externalisée (vagrant.yaml)

```yaml
# Exemple de structure vagrant.yaml
cluster:
  box: "bento/ubuntu-24.04"
  network_prefix: "192.168.122"

nodes:
  controlplan:
    hostname: "k8s-controlplan"
    ip_suffix: 70
    memory: 6144
    cpus: 3
  workers:
    - hostname: "k8s-node1"
      ip_suffix: 71
      memory: 4096
      cpus: 3
    - hostname: "k8s-node2"
      ip_suffix: 72
      memory: 4096
      cpus: 3
```

## Success Criteria

### Measurable Outcomes

- **SC-001**: Le Vagrantfile doit rester fonctionnel sans fichier vagrant.yaml (rétrocompatibilité)
- **SC-002**: Un développeur peut personnaliser le cluster en 30 secondes via vagrant.yaml
- **SC-003**: Les erreurs de prérequis sont détectées avant le premier `vagrant up`
- **SC-004**: Le message post-up contient toutes les informations nécessaires pour utiliser le cluster

## Sources

- [HashiCorp Vagrant Documentation](https://developer.hashicorp.com/vagrant/docs/vagrantfile)
- [Vagrantfile Tips & Tricks](https://developer.hashicorp.com/vagrant/docs/vagrantfile/tips)
- [Vagrant Settings](https://developer.hashicorp.com/vagrant/docs/vagrantfile/vagrant_settings)
