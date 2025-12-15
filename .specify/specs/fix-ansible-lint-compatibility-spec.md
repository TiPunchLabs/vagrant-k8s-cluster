# Spec: Correction compatibilité ansible-lint pre-commit

## Contexte

Le hook pre-commit `ansible-lint` échoue avec l'erreur suivante :

```
ModuleNotFoundError: No module named 'ansible.parsing.yaml.constructor'
```

Cette erreur indique une incompatibilité entre la version d'ansible-lint (v25.1.1) configurée dans le hook pre-commit et la version d'ansible-core utilisée dans l'environnement cache de pre-commit.

## Analyse du problème

1. **Cause racine** : Le module `ansible.parsing.yaml.constructor` a été déplacé/renommé dans les versions récentes d'ansible-core (2.19+)
2. **Version actuelle** : ansible-lint v25.1.1 dans `.pre-commit-config.yaml`
3. **Impact** : Le hook ansible-lint ne peut pas s'exécuter, forçant l'utilisation de `SKIP=ansible-lint`

## Solution proposée

Mettre à jour la configuration pre-commit pour utiliser une version compatible d'ansible-lint :

1. **Mettre à jour ansible-lint** vers la dernière version stable (v25.12.1) qui corrige ce problème
2. **Nettoyer le cache pre-commit** pour forcer la réinstallation des dépendances
3. **Valider** que le hook fonctionne correctement

## Fichiers impactés

- `.pre-commit-config.yaml` : mise à jour de la version ansible-lint
- `.specify/memory/constitution.md` : documentation de la version utilisée
- `README.md` : mise à jour si nécessaire

## Critères d'acceptation

- [ ] Le hook ansible-lint s'exécute sans erreur
- [ ] Les playbooks Ansible passent la validation
- [ ] Le commit peut être effectué sans `SKIP=ansible-lint`
- [ ] La constitution est mise à jour avec les bonnes versions

## Références

- [ansible-lint releases](https://github.com/ansible/ansible-lint/releases)
- [pre-commit documentation](https://pre-commit.com/)
