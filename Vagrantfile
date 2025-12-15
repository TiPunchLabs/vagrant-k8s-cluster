# -*- mode: ruby -*-
# vi: set ft=ruby :
# =============================================================================
# Vagrantfile - Cluster Kubernetes Local
# =============================================================================
# Ce Vagrantfile deploie un cluster Kubernetes multi-noeuds avec:
# - 1 noeud Control Plane
# - N noeuds Workers (configurable)
#
# Configuration: Copiez vagrant.yaml.example en vagrant.yaml pour personnaliser
# Documentation: https://developer.hashicorp.com/vagrant/docs/vagrantfile
# =============================================================================

VAGRANTFILE_API_VERSION = "2"

# -----------------------------------------------------------------------------
# Gestion des locales (evite les erreurs de locale sur certains systemes)
# -----------------------------------------------------------------------------
ENV["LC_ALL"] = "en_US.UTF-8"
ENV["LANG"] = "en_US.UTF-8"

# -----------------------------------------------------------------------------
# Chargement de la configuration externe (vagrant.yaml)
# -----------------------------------------------------------------------------
require 'yaml'

CONFIG_FILE = File.join(File.dirname(__FILE__), 'vagrant.yaml')

if File.exist?(CONFIG_FILE)
  user_config = YAML.load_file(CONFIG_FILE)
else
  user_config = {}
end

# -----------------------------------------------------------------------------
# Configuration par defaut (fusionnee avec vagrant.yaml si present)
# -----------------------------------------------------------------------------
DEFAULT_CONFIG = {
  'cluster' => {
    'box' => 'bento/ubuntu-24.04',
    'box_check_update' => true,
    'network_prefix' => '192.168.122',
    'libvirt_network' => 'default'
  },
  'controlplan' => {
    'hostname' => 'k8s-controlplan',
    'ip_suffix' => 70,
    'memory' => 6144,
    'cpus' => 3
  },
  'workers' => [
    { 'hostname' => 'k8s-node1', 'ip_suffix' => 71, 'memory' => 4096, 'cpus' => 3 },
    { 'hostname' => 'k8s-node2', 'ip_suffix' => 72, 'memory' => 4096, 'cpus' => 3 }
  ],
  'ansible' => {
    'playbook' => 'playbook.yml',
    'verbose' => ''
  },
  'advanced' => {
    'boot_timeout' => 600,
    'graceful_halt_timeout' => 120,
    'ssh_forward_agent' => true,
    'nested_virtualization' => true
  }
}

# Fusion recursive de la configuration
def deep_merge(default, override)
  return default if override.nil?
  return override unless default.is_a?(Hash) && override.is_a?(Hash)

  default.merge(override) do |_key, old_val, new_val|
    deep_merge(old_val, new_val)
  end
end

CONFIG = deep_merge(DEFAULT_CONFIG, user_config)

# Extraction des configurations
cluster_config = CONFIG['cluster']
controlplan_config = CONFIG['controlplan']
workers_config = CONFIG['workers']
ansible_config = CONFIG['ansible']
advanced_config = CONFIG['advanced']

# Construction de la liste des noeuds
nodes = []

# Ajout du Control Plane
nodes << {
  hostname: controlplan_config['hostname'],
  ip: "#{cluster_config['network_prefix']}.#{controlplan_config['ip_suffix']}",
  memory: controlplan_config['memory'],
  cpus: controlplan_config['cpus'],
  primary: true
}

# Ajout des Workers
workers_config.each do |worker|
  nodes << {
    hostname: worker['hostname'],
    ip: "#{cluster_config['network_prefix']}.#{worker['ip_suffix']}",
    memory: worker['memory'],
    cpus: worker['cpus'],
    primary: false
  }
end

# -----------------------------------------------------------------------------
# Validation des prerequis
# -----------------------------------------------------------------------------
def check_prerequisites
  # Verification du plugin vagrant-libvirt
  unless Vagrant.has_plugin?('vagrant-libvirt')
    warn "\n" + "=" * 70
    warn "ERREUR: Le plugin 'vagrant-libvirt' est requis mais non installe."
    warn "=" * 70
    warn "\nPour l'installer, executez:"
    warn "  vagrant plugin install vagrant-libvirt"
    warn "\nPrerequis systeme (Ubuntu/Debian):"
    warn "  sudo apt install -y qemu-kvm libvirt-daemon-system libvirt-dev"
    warn "  sudo usermod -aG libvirt $USER"
    warn "=" * 70 + "\n"
    exit 1
  end
end

# Execution de la validation uniquement pour les commandes qui en ont besoin
if ['up', 'provision', 'reload'].include?(ARGV[0])
  check_prerequisites
end

# -----------------------------------------------------------------------------
# Calcul des ressources totales pour l'avertissement
# -----------------------------------------------------------------------------
total_memory = nodes.sum { |n| n[:memory] }
total_cpus = nodes.sum { |n| n[:cpus] }

# -----------------------------------------------------------------------------
# Configuration Vagrant
# -----------------------------------------------------------------------------
Vagrant.configure(VAGRANTFILE_API_VERSION) do |config|

  # ---------------------------------------------------------------------------
  # Configuration globale
  # ---------------------------------------------------------------------------

  # Box a utiliser
  config.vm.box = cluster_config['box']
  config.vm.box_check_update = cluster_config['box_check_update']

  # Timeouts
  config.vm.boot_timeout = advanced_config['boot_timeout']
  config.vm.graceful_halt_timeout = advanced_config['graceful_halt_timeout']

  # SSH Configuration
  config.ssh.forward_agent = advanced_config['ssh_forward_agent']

  # Synced folder avec NFS (TCP pour meilleure compatibilite)
  config.vm.synced_folder ".", "/vagrant", type: "nfs", nfs_udp: false

  # ---------------------------------------------------------------------------
  # Definition des machines
  # ---------------------------------------------------------------------------
  nodes.each do |node|
    config.vm.define node[:hostname], primary: node[:primary] do |node_config|

      node_config.vm.hostname = node[:hostname]

      # Configuration reseau (libvirt NAT)
      node_config.vm.network "private_network",
        ip: node[:ip],
        libvirt__network_name: cluster_config['libvirt_network']

      # Configuration du provider libvirt
      node_config.vm.provider "libvirt" do |lv|
        lv.memory = node[:memory]
        lv.cpus = node[:cpus]
        lv.driver = "kvm"
        lv.nested = advanced_config['nested_virtualization']

        # Nom de la VM dans libvirt (plus lisible)
        lv.default_prefix = ""
      end

      # Message post-demarrage (uniquement pour le control plane)
      if node[:primary]
        node_config.vm.post_up_message = <<-MESSAGE

================================================================================
  CLUSTER KUBERNETES DEMARRE AVEC SUCCES
================================================================================

  Control Plane: #{controlplan_config['hostname']}
    - IP: #{cluster_config['network_prefix']}.#{controlplan_config['ip_suffix']}
    - SSH: vagrant ssh #{controlplan_config['hostname']}

  Workers:
#{workers_config.map { |w| "    - #{w['hostname']}: #{cluster_config['network_prefix']}.#{w['ip_suffix']}" }.join("\n")}

  Commandes utiles:
    vagrant ssh #{controlplan_config['hostname']}    # Acceder au control plane
    kubectl get nodes                                # Verifier les noeuds
    kubectl get pods -A                              # Voir tous les pods

  Dashboard Kubernetes:
    kubectl proxy --address='0.0.0.0' --accept-hosts='^.*$'
    URL: http://#{cluster_config['network_prefix']}.#{controlplan_config['ip_suffix']}:8001/api/v1/namespaces/kubernetes-dashboard/services/https:kubernetes-dashboard:/proxy/

  Ressources utilisees:
    - RAM totale: #{total_memory / 1024} Go
    - CPUs totaux: #{total_cpus}

================================================================================
        MESSAGE
      end
    end
  end

  # ---------------------------------------------------------------------------
  # Provisioning Ansible (execute une seule fois a la fin)
  # ---------------------------------------------------------------------------
  config.vm.provision "ansible" do |ansible|
    ansible.playbook = ansible_config['playbook']
    ansible.verbose = ansible_config['verbose'] unless ansible_config['verbose'].empty?

    # Groupes d'inventaire Ansible
    worker_hostnames = workers_config.map { |w| w['hostname'] }
    ansible.groups = {
      "kube_controlplan" => [controlplan_config['hostname']],
      "kube_workers" => worker_hostnames,
      "kube_cluster:children" => ["kube_controlplan", "kube_workers"]
    }
  end

end
