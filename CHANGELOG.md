# Changelog

All notable changes to this project will be documented in this file. See [standard-version](https://github.com/conventional-changelog/standard-version) for commit guidelines.

### [0.0.4](https://github.com/vegito-app/docker-over-ssh-bridge/compare/v0.0.3...v0.0.4) (2026-12-28)


### Features

* **docker-compose:** ajouter le fichier .env pour le service ssh-server et réorganiser les variables d'environnement ([7acd3eb](https://github.com/vegito-app/docker-over-ssh-bridge/commit/7acd3ebe2bc46ec1d513fdd623c94931030937b7))
* **install:** ajouter des variables d'environnement pour la configuration Docker dans generate_ssh_env ([d836fca](https://github.com/vegito-app/docker-over-ssh-bridge/commit/d836fca1403ef6b7613e0a66924ecf3ac0b4db1f))
* **makefile:** ajouter LOCAL_DOTENV_FILE à la cible server-up et corriger la dépendance dans local.mk ([03e7f7d](https://github.com/vegito-app/docker-over-ssh-bridge/commit/03e7f7dbcd734a1018954e88d6f357201da4fb6a))
* **version:** mettre à jour le nom du projet par défaut dans dotenv.sh et ajouter une variable IMAGE dans le Makefile ([b5bfdcd](https://github.com/vegito-app/docker-over-ssh-bridge/commit/b5bfdcd840d80504b1ec75a498bccf779b7eedf6))

### [0.0.3](https://github.com/vegito-app/docker-over-ssh-bridge/compare/v0.0.2...v0.0.3) (2026-12-28)


### Features

* **dotenv:** ajouter un script dotenv.sh pour la génération de fichiers .env et un Makefile local.mk pour le développement local ([a189c86](https://github.com/vegito-app/docker-over-ssh-bridge/commit/a189c865aa7fbe30ea1ac78fcd7b00d4d18d7d94))
* **dotenv:** modifier le script dotenv.sh pour le rendre exécutable et mettre à jour la cible dotenv dans le Makefile ([76bb307](https://github.com/vegito-app/docker-over-ssh-bridge/commit/76bb30792b72038d28b4a15e0db79f08fbeed0eb))
* **gitignore:** ajouter .env* à la liste des fichiers ignorés ([d94db25](https://github.com/vegito-app/docker-over-ssh-bridge/commit/d94db255d2b98ca0779cb02e7897c1779e2b5292))
* **nestor:** ajouter la variable d'environnement NESTOR_SSH_BRIDGE dans les fichiers docker-compose ([4b2a8b7](https://github.com/vegito-app/docker-over-ssh-bridge/commit/4b2a8b7987d6b48f99022e83a641bd01f1c52f66))
* **trivy:** ajouter un fichier trivy.mk pour la gestion des scans d'images et mise à jour du docker-compose ([aa35ec2](https://github.com/vegito-app/docker-over-ssh-bridge/commit/aa35ec20deaad62a7d9f9a6c28e3e62f8d31a37a))

### [0.0.2](https://github.com/vegito-app/docker-over-ssh-bridge/compare/v0.0.1...v0.0.2) (2026-12-28)

### [0.0.1](https://github.com/vegito-app/docker-over-ssh-bridge/compare/v0.0.0...v0.0.1) (2026-12-26)


### Features

* ajouter la variable d'environnement NESTOR_GPU_MODE dans docker-compose et install.sh ([9aece96](https://github.com/vegito-app/docker-over-ssh-bridge/commit/9aece960699ea29b48b044a5abc1624d658fee56))
* **container:** ajouter la variable d'environnement NESTOR_CDI_PROVISION dans docker-compose et install.sh ([9591c24](https://github.com/vegito-app/docker-over-ssh-bridge/commit/9591c24fa1059177829593aacdfcb9b957ab7ec6))
* **devops:** add environment variables for Vegito and update VSCode server path ([ac0ed2e](https://github.com/vegito-app/docker-over-ssh-bridge/commit/ac0ed2e56514b8f658c0fd5f96039df53dc12d5f))
* **docker-compose, install.sh:** ajouter de nouvelles variables d'environnement pour la configuration GPU et l'affichage ([ebb621d](https://github.com/vegito-app/docker-over-ssh-bridge/commit/ebb621d2de534408b149e3d27dfc94b3ab0381cb))
* **docker-compose, install.sh:** ajouter la variable d'environnement KVM_GID pour la configuration ([0b3f5ad](https://github.com/vegito-app/docker-over-ssh-bridge/commit/0b3f5adb45e58e5029eff0600dd97d37506ae7f9))
* **docker-compose, install.sh:** ajouter la variable d'environnement VEGITO_DOCKER_HARDWARE_PROFILE et réorganiser les impressions d'environnement ([8092a58](https://github.com/vegito-app/docker-over-ssh-bridge/commit/8092a5887294819334988d429dab9bfcaf5b8fda))
* **docker-compose, install.sh:** ajouter la variable d'environnement VEGITO_DOCKER_SOCKET_PROFILE ([b081bc8](https://github.com/vegito-app/docker-over-ssh-bridge/commit/b081bc82af9a91fcb192f883f71dc7fe0b942f6e))
* **docker-compose, install.sh:** ajouter les variables d'environnement VEGITO_DOCKER_PRIVATE_REPOSITORY et VEGITO_DOCKER_CACHE_REPOSITORY ([0251179](https://github.com/vegito-app/docker-over-ssh-bridge/commit/02511799151cc66a37b4049b5ec27127fc8a08ec))
* **docker-compose,sshd:** ajouter la variable d'environnement VEGITO_DOCKER_BUILDX_NATIVE_DNS ([1866b02](https://github.com/vegito-app/docker-over-ssh-bridge/commit/1866b024046d4f2553d710a99470fb9b08f198e1))
* **docker-compose:** ajouter des variables d'environnement et supprimer les services obsolètes ([60cdacf](https://github.com/vegito-app/docker-over-ssh-bridge/commit/60cdacf882b3c98accfe9a1e2f998afc389abe0e))
* **docker-compose:** ajouter la variable d'environnement VEGITO_DOCKER_BUILDX_ARM_BUILDER_HOST ([b2adde2](https://github.com/vegito-app/docker-over-ssh-bridge/commit/b2adde24d735b39f8feceaeb4bd480703da1bf4d))
* **docker-compose:** ajouter la variable d'environnement VEGITO_DOCKER_PUBLIC_REPOSITORY ([7b52f92](https://github.com/vegito-app/docker-over-ssh-bridge/commit/7b52f92fd85183dda3051066dcd17d51eccb0979))
* **docker-compose:** ajouter le périphérique /dev/kvm pour le service ([281cdfb](https://github.com/vegito-app/docker-over-ssh-bridge/commit/281cdfb68e42748006d1ed10fc5f764c1750a84a))
* **docker-setup:** add volume check and refactor Dockerfile ([16aed17](https://github.com/vegito-app/docker-over-ssh-bridge/commit/16aed170fc88721d189eed5006471095a4ad843d))
* **docker:** add lazydocker installation and update Dockerfile structure ([a18bf4a](https://github.com/vegito-app/docker-over-ssh-bridge/commit/a18bf4ab4523bc909af167fa1f4ffa1568090a7a))
* **docker:** add VEGITO_DNS_SERVER and reorder environment variables ([05881bd](https://github.com/vegito-app/docker-over-ssh-bridge/commit/05881bdca8c94fa0e771f5598bc8ea5f69ff6681))
* **docker:** expose Docker API and add socat forwarding ([b1b5fd0](https://github.com/vegito-app/docker-over-ssh-bridge/commit/b1b5fd0cd21c6a7a051f59734e73d5954f21e97b))
* **docker:** mount /dev directory in docker-compose ([760cd41](https://github.com/vegito-app/docker-over-ssh-bridge/commit/760cd41134a8be4d6fc4a734b3ea7fddd5c1d1f3))
* **environment:** default to latest VSCode server commit ([ff6cadd](https://github.com/vegito-app/docker-over-ssh-bridge/commit/ff6cadd86f7c9874d80a5c0e1f79235888dfa816))
* **install.sh:** ajouter de nouvelles variables d'environnement pour la configuration de buildx ([e2c46cc](https://github.com/vegito-app/docker-over-ssh-bridge/commit/e2c46ccc03210d2dff0af740f63f6b4b6479bd49))
* **install.sh:** ajouter des variables d'environnement pour les clés Stripe ([f864e9b](https://github.com/vegito-app/docker-over-ssh-bridge/commit/f864e9b1ba69a5d12b29787b62eafe2bcd3b8733))
* **install.sh:** ajouter la variable d'environnement VEGITO_DNS_SERVER ([daba218](https://github.com/vegito-app/docker-over-ssh-bridge/commit/daba2185440fe606e8b7c9ee9e17de03371be7c3))
* **install.sh:** améliorer la gestion du cache local et la configuration SSH ([936f988](https://github.com/vegito-app/docker-over-ssh-bridge/commit/936f9888e7d5a41fa7f9b0c8a2c01b39bb1bb120))
* **install.sh:** réorganiser les variables d'environnement pour une meilleure lisibilité ([3d29ca5](https://github.com/vegito-app/docker-over-ssh-bridge/commit/3d29ca548e73f3b572139cb9ad7ecd040d62b503))
* **nestor:** ajouter le support de Docker rootless avec Nestor et des scripts associés ([ebc87bf](https://github.com/vegito-app/docker-over-ssh-bridge/commit/ebc87bf38354cbc81fdaf3d073ca243047c147ab))
* **vscode:** add installation of VS Code server in container setup ([067c1c2](https://github.com/vegito-app/docker-over-ssh-bridge/commit/067c1c2a268c08c6d6e8346dddef7faf679592ab))
* **vscode:** streamline VSCode server setup ([b17f35c](https://github.com/vegito-app/docker-over-ssh-bridge/commit/b17f35c7eae8471e4a893648dc79589da2e372fc))


### Bug Fixes

* **bake:** retain original Golang SSH bridge image and include Node.js variant in release groups ([832c8e4](https://github.com/vegito-app/docker-over-ssh-bridge/commit/832c8e4dc517c458b30e6f5b424da2f25f645269))
* **docker-compose, Dockerfile:** mettre à jour les versions des images de base et réorganiser les variables d'environnement ([60e0396](https://github.com/vegito-app/docker-over-ssh-bridge/commit/60e03969560951490b98bcd324b53015cfa262f7))
* **docker-compose:** corriger la définition de la variable d'environnement VEGITO_DNS_SERVER ([e74fef4](https://github.com/vegito-app/docker-over-ssh-bridge/commit/e74fef48ad2b043f625ed3382d86313ab6ee9ecb))
* **docker-compose:** corriger le nom de la variable VEGITO_DOCKER_BUILDX_ENABLE_ARM_BUILDER en VEGITO_DOCKER_BUILDX_ARM_ENABLE_BUILDER ([63301f7](https://github.com/vegito-app/docker-over-ssh-bridge/commit/63301f7b116274d254b555b1ac0b9cb3395c05f0))
* **Dockerfile, install.sh:** corriger l'utilisateur dans la configuration SSH et supprimer l'utilisateur non root ([7a32590](https://github.com/vegito-app/docker-over-ssh-bridge/commit/7a325908b54368c470137b2cf4ef5356bd13d8b7))
* **Dockerfile:** mettre à jour la version de lazydocker à v0.25.2 ([85f0a67](https://github.com/vegito-app/docker-over-ssh-bridge/commit/85f0a672d2687241328e6d6690bdb4597d81b69a))
* **Dockerfile:** mettre à jour les images de base vers les versions spécifiques ([ae912c2](https://github.com/vegito-app/docker-over-ssh-bridge/commit/ae912c27771e8d8ce679d9065b1e353dc4a579cb))
* **Dockerfile:** mettre à jour les versions de go et debian à v0.0.22 ([8ca117b](https://github.com/vegito-app/docker-over-ssh-bridge/commit/8ca117badac74f3c5fcbb2cfa2a054ac68e13a26))
* **Dockerfile:** mettre à jour les versions des images de base ([9bfc787](https://github.com/vegito-app/docker-over-ssh-bridge/commit/9bfc787ecdda3cf364df8d7c9577d818839f5166))
* **Dockerfile:** mettre à jour les versions des images de base et corriger les références aux variables d'environnement ([a164ebb](https://github.com/vegito-app/docker-over-ssh-bridge/commit/a164ebb4fc848a3ce6a4a1680759bf4191058637))
* **Dockerfile:** mettre à jour les versions des images de base pour go et debian ([beb3463](https://github.com/vegito-app/docker-over-ssh-bridge/commit/beb34633e238aa139ebd057ae8e3260d58812949))
* **Dockerfile:** mettre à jour les versions des images de base vers v0.0.58 ([c4a8320](https://github.com/vegito-app/docker-over-ssh-bridge/commit/c4a8320eae3b65589237d4c84806b9b1205ace4a))
* **Dockerfile:** mettre à jour les versions des images de base vers v0.0.60 ([8c802e7](https://github.com/vegito-app/docker-over-ssh-bridge/commit/8c802e7bcfac12c3dde5643a05ad4f7358127097))
* preserve historical Golang SSH bridge Dockerfile unchanged ([013b9a2](https://github.com/vegito-app/docker-over-ssh-bridge/commit/013b9a2da50c438e3bfc89a0b8fd63dd06207109))
* **run.sh:** ensure proper permissions for Docker socket ([37aa1a3](https://github.com/vegito-app/docker-over-ssh-bridge/commit/37aa1a32d7ca5d01e8af58a5ab4b98b1c414da26))
