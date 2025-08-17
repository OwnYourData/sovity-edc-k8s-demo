# Sovity Dataspace Connector (EDC-CE) – Kubernetes Deployment Demo

This repository provides a fully YAML-based Kubernetes deployment setup for **two Sovity Dataspace Connector Community Edition (EDC-CE)** instances:

- 📦 [**Provider instance** setup instructions](blob/main/edc-provider/README.md)
- 📦 [**Consumer instance** setup instructions](blob/main/edc-consumer/README.md)

Each instance includes a Control Plane and an integrated Data Plane and is deployed using manifests only.

## 💡 Project Overview

This repository is based on:

- Sovity Docs: [Walkthrough Guide](https://edc-ce.docs.sovity.de/frontend/walkthrough-guide)
- Sovity GitHub: [Production CP with Integrated DP](https://github.com/sovity/edc-ce/blob/main/docs/deployment-guide/goals/production-ce/cp-with-integrated-dp.md)

A Deployment includes:
- TLS-secured Ingress using Cert-Manager + Let's Encrypt
- PostgreSQL backend
- Namespaced secrets and configmaps
- Exposed management APIs for connector operation


&nbsp;    

## Issues

Please report bugs and suggestions for new features using the [GitHub Issue-Tracker](https://github.com/OwnYourData/sovity-edc-k8s-demo/issues) and follow the [Contributor Guidelines](https://github.com/twbs/ratchet/blob/master/CONTRIBUTING.md).

If you want to contribute, please follow these steps:

1. Fork it!
2. Create a feature branch: `git checkout -b my-new-feature`
3. Commit changes: `git commit -am 'Add some feature'`
4. Push into branch: `git push origin my-new-feature`
5. Send a Pull Request

## License

[MIT License 2025 - OwnYourData.eu](https://raw.githubusercontent.com/OwnYourData/sovity-edc-k8s-demo/main/LICENSE)
