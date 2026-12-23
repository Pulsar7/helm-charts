# CHANGELOG for `charts/mosquitto`

## `0.2.0` to `0.3.0`

* Add missing `cafile` to mosquitto-config

## `0.1.0` to `0.2.0`

* Completely rewrite Helm chart without `t3n/helm-charts`

* Upgrade AppVersion to `2.1.4-alpine`

## `0.1.0`

- Copied the [https://github.com/t3n/helm-charts/tree/master/mosquitto](https://github.com/t3n/helm-charts/tree/master/mosquitto) Helm chart folder

- Downgraded the Helm chart Version from `2.4.1` to `0.1.0`

- Add `extraPodAnnotations`-Held-Value to add custom Pod-annotations to the Deployment-manifest 