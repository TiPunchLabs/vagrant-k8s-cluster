# 🚀 Cluster Kubernetes Local avec Vagrant et Ansible

![Stars](https://img.shields.io/github/stars/xgueret/vagrant-k8s-cluster?style=social) ![Last Commit](https://img.shields.io/github/last-commit/xgueret/vagrant-k8s-cluster) ![Status](https://img.shields.io/badge/Status-Active-brightgreen) ![License](https://img.shields.io/badge/License-MIT-blue)
![Terraform](https://img.shields.io/badge/Terraform-≥1.11.0-623CE4) ![Ansible](https://img.shields.io/badge/Ansible-2.14+-EE0000)

Déployez un cluster Kubernetes complet en quelques minutes avec une automatisation complète basée sur **Vagrant**, **Ansible**, et **kubeadm**.

## 📋 Vue d'ensemble

Ce projet vous permet de créer un cluster Kubernetes local multi-nœuds avec :

- **1 nœud de contrôle** (k8s-controlplan)
- **2 nœuds workers** (k8s-node1, k8s-node2)
- Runtime **containerd**
- Réseau **Calico** (CNI)
- **Dashboard Kubernetes** et **Metrics Server** préinstallés

## ✨ Fonctionnalités

- 🔧 **Automatisation complète** avec Ansible (rôles modulaires)
- 🌐 **Réseau bridgé** pour un accès direct aux VMs
- 📊 **Monitoring** avec Dashboard et Metrics Server
- 🛡️ **Sécurité** avec configuration des groupes systemd
- 📚 **Ideal pour l'apprentissage** de Kubernetes et de l'IaC
- 🔄 **CI/CD ready** avec hooks pre-commit et linting

## 🛠️ Prérequis

### Logiciels requis

- [Vagrant](https://www.vagrantup.com/) ≥ 2.3
- [libvirt/KVM](https://libvirt.org/) avec le plugin vagrant-libvirt
- [uv](https://docs.astral.sh/uv/) (gestionnaire de paquets Python recommande)
- [Ansible](https://docs.ansible.com/) ≥ 2.14
- Python ≥ 3.10

### Installation de libvirt (Ubuntu/Debian)

```bash
# Installer libvirt et ses dependances
sudo apt install -y qemu-kvm libvirt-daemon-system libvirt-dev

# Ajouter l'utilisateur au groupe libvirt
sudo usermod -aG libvirt $USER

# Installer le plugin Vagrant
vagrant plugin install vagrant-libvirt
```

### Ressources système

- **RAM** : 8 Go minimum (16 Go recommandés)
- **CPU** : 4 cœurs minimum
- **Stockage** : 20 Go d'espace libre

## 🚀 Installation et démarrage

### 1. Cloner le projet

```bash
git clone <votre-repo>/vagrant-k8s-cluster.git
cd vagrant-k8s-cluster
```

### 2. Installation des dependances

```bash
# Avec uv (recommande - ultra-rapide)
uv sync
uv run pre-commit install

# Ou avec pip (retrocompatibilite)
pip install -r requirements.txt
pre-commit install
```

### 3. Configuration personnalisee (optionnel)

Pour personnaliser les ressources du cluster sans modifier le Vagrantfile :

```bash
# Copier le fichier exemple
cp vagrant.yaml.example vagrant.yaml

# Editer selon vos besoins
vim vagrant.yaml
```

Exemple de personnalisation :

```yaml
# vagrant.yaml
controlplan:
  memory: 8192    # Augmenter la RAM du control plane
  cpus: 4

workers:
  - hostname: "k8s-node1"
    ip_suffix: 71
    memory: 6144  # Plus de RAM pour les workers
    cpus: 4
```

### 4. Demarrage du cluster

```bash
vagrant up
```

⌛️ Le processus prend environ 10-15 minutes...

## 🔧 Configuration

### Configuration Vagrant (`vagrant.yaml`)

Le cluster peut etre entierement configure via un fichier `vagrant.yaml` :

| Section | Description |
|---------|-------------|
| `cluster` | Box, reseau, timeouts |
| `controlplan` | Hostname, IP, RAM, CPUs du control plane |
| `workers` | Liste des workers avec leurs ressources |
| `ansible` | Playbook et verbosity |
| `advanced` | Timeouts, SSH forwarding, nested virt |

### Variables Kubernetes (`group_vars/all/main.yml`)

```yaml
k8s_release: "1.33"          # Version majeure de Kubernetes
k8s_version: "1.33.0"        # Version complete
home_dir: "/home/vagrant"    # Repertoire utilisateur
```

### Adresses IP par defaut

| Noeud           | IP             | RAM    | CPU | Role          |
|-----------------|----------------|--------|-----|---------------|
| k8s-controlplan | 192.168.122.70 | 6 Go   | 3   | Control Plane |
| k8s-node1       | 192.168.122.71 | 4 Go   | 3   | Worker        |
| k8s-node2       | 192.168.122.72 | 4 Go   | 3   | Worker        |

## 📁 Structure du projet

```
.
├── Vagrantfile                    # Configuration des VMs (libvirt)
├── vagrant.yaml.example           # Template de configuration
├── pyproject.toml                 # Dependances Python (uv)
├── uv.lock                        # Lock file reproductibilite
├── requirements.txt               # Retrocompatibilite pip
├── playbook.yml                   # Playbook principal Ansible
├── group_vars/all/main.yml        # Variables globales K8s
├── roles/                         # Roles Ansible modulaires
│   ├── cfg_nodes/                 # Configuration de base des noeuds
│   ├── cfg_containerd/            # Installation containerd
│   ├── cfg_kubeadm_kubelet_kubectl/ # Outils Kubernetes
│   ├── inst_runc/                 # Runtime runc
│   ├── inst_cni/                  # Plugins CNI
│   ├── inst_cri_tools/            # Outils CRI (crictl)
│   ├── init_kubeadm/              # Initialisation du cluster
│   ├── join_workers/              # Jointure des workers
│   └── kubectl_cheat_sheet/       # Configuration kubectl
├── terraform/                     # Module Terraform GitHub
├── complements/                   # Manifests K8s additionnels
├── .pre-commit-config.yaml        # Configuration qualite code
└── vagrant_manager.sh             # Script de gestion VMs
```

## 🎯 Utilisation

### Accès au cluster

```bash
# Se connecter au nœud maître
vagrant ssh k8s-controlplan

# Vérifier l'état du cluster
kubectl get nodes
kubectl get pods -A
```

### Commandes utiles

```bash
# Gestion des VMs
vagrant up                    # Démarrer toutes les VMs
vagrant up k8s-controlplan   # Démarrer une VM spécifique
vagrant halt                 # Arrêter toutes les VMs
vagrant destroy -f           # Supprimer toutes les VMs
vagrant provision           # Reprovisioner sans recréer

# Debugging
vagrant status              # État des VMs
vagrant ssh k8s-node1      # Se connecter à un worker
```

### Accès au Dashboard Kubernetes

1. Se connecter au nœud de contrôle :

```bash
vagrant ssh k8s-controlplan
```

2. Créer un tunnel pour accéder au dashboard :

```bash
kubectl proxy --address='0.0.0.0' --accept-hosts='^.*$'
```

3. Accéder via : `http://192.168.122.70:8001/api/v1/namespaces/kubernetes-dashboard/services/https:kubernetes-dashboard:/proxy/`

## 🔍 Monitoring et debugging

### Vérification de l'état du cluster

```bash
# État des nœuds
kubectl get nodes -o wide

# État des pods système
kubectl get pods -n kube-system

# Métriques des nœuds (nécessite metrics-server)
kubectl top nodes
kubectl top pods -A
```

### Logs et debugging

```bash
# Logs kubelet
sudo journalctl -u kubelet -f

# Logs containerd
sudo journalctl -u containerd -f

# État des services
sudo systemctl status kubelet
sudo systemctl status containerd
```

## 🛡️ Sécurité et bonnes pratiques

### Fonctionnalités de sécurité intégrées

- Configuration systemd pour containerd et kubelet
- Désactivation du swap
- Configuration réseau sécurisée
- Isolation des pods avec Calico

### Hooks de qualité de code

Le projet inclut des hooks pre-commit pour :

- Validation YAML/Ansible
- Linting du code shell
- Vérification des clés privées
- Formatage automatique

## 🚨 Dépannage

### Problèmes courants

#### 1. Échec de jointure des workers

```bash
# Régénérer le token de jointure
vagrant ssh k8s-controlplan
sudo kubeadm token create --print-join-command

# Reprovisioner un worker
vagrant provision k8s-node1
```

#### 2. Problèmes réseau

```bash
# Vérifier la connectivité
ping 192.168.122.70

# Redémarrer les services réseau
sudo systemctl restart containerd kubelet
```

#### 3. Pods en erreur

```bash
# Diagnostic complet
kubectl describe node k8s-controlplan
kubectl get events --sort-by='.lastTimestamp'
```

#### 4. Problemes pre-commit / ansible-lint

```bash
# Nettoyer le cache pre-commit (resout les problemes de compatibilite)
uv run pre-commit clean
uv run pre-commit install --install-hooks

# Tester un hook specifique
uv run pre-commit run ansible-lint --all-files
```

### Logs détaillés

```bash
# Logs d'installation Ansible
vagrant up --debug

# Provisioning avec verbosité
vagrant provision --debug
```

## Lister les VMs avec libvirt

Pour afficher toutes les VMs gérées par libvirt :

```bash
virsh list --all
```

Pour filtrer les VMs du projet (par nom) :

```bash
virsh list --all | grep k8s-
```

Pour obtenir plus d’informations sur une VM spécifique :

```bash
virsh dominfo k8s-controlplan
```

Pour afficher l’adresse IP d’une VM :

```bash
virsh domifaddr k8s-controlplan
```


## 🔄 Développement et contribution

### Tests locaux

```bash
# Validation des playbooks
ansible-lint playbook.yml

# Tests des hooks
pre-commit run --all-files
```

### Personnalisation

Pour modifier la configuration :

1. **Ressources VM** : Creez `vagrant.yaml` a partir de `vagrant.yaml.example`
2. **Versions Kubernetes** : Modifiez `group_vars/all/main.yml`
3. **Composants supplementaires** : Ajoutez des roles dans `roles/`
4. **Configuration avancee** : Modifiez la section `advanced` dans `vagrant.yaml`

## 📚 Documentation complémentaire

- [Documentation officielle Kubernetes](https://kubernetes.io/docs/)
- [Guide kubeadm](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/)
- [Documentation Calico](https://docs.projectcalico.org/)
- [Ansible best practices](https://docs.ansible.com/ansible/latest/user_guide/playbooks_best_practices.html)
- [Vagrant Tips & Tricks](https://developer.hashicorp.com/vagrant/docs/vagrantfile/tips)
- [uv Documentation](https://docs.astral.sh/uv/)

## 🎯 Roadmap

- [ ] Intégration Helm
- [ ] Monitoring avec Prometheus/Grafana
- [ ] Support LoadBalancer (MetalLB)
- [ ] Automatisation GitOps (ArgoCD)

## 👥 Contributors

- **Author**: Xavier GUERET
  [![GitHub followers](https://img.shields.io/github/followers/xgueret?style=social)](https://github.com/xgueret) [![Twitter Follow](https://img.shields.io/twitter/follow/xgueret?style=social)](https://x.com/hixmaster) [![LinkedIn](https://img.shields.io/badge/LinkedIn-Connect-blue?style=flat&logo=linkedin)](https://www.linkedin.com/in/xavier-gueret-47bb3019b/)

## ✨ Contributing

Contributions are welcome! Please feel free to submit a [Pull Request](https://github.com/xgueret/vagrant-k8s-cluster/pulls).

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
