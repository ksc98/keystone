# Keystone Helm chart

Runs `ghcr.io/seearms/keystone-aio` (Keystone plus its bundled PostgreSQL) as a single-replica
StatefulSet with `/data` on a PersistentVolumeClaim.

Protect expects TCP 8080 (AI Key), 5432 (PostgreSQL) and 443 (AI Port) on one IP and discovers
Keystone over UDP 10001 broadcast, so the pod needs an address on Protect's LAN:

- `lan.multus` (default): a macvlan NetworkAttachmentDefinition with a static IP and pinned MAC.
  Needs [Multus](https://github.com/k8snetworkplumbingwg/multus-cni) on the node.
- `lan.service`: one LoadBalancer Service with every Protect port and
  `externalTrafficPolicy: Local`. Discovery then needs L2 reachability or `keystone announce`.

```sh
helm install keystone ./charts/keystone -n keystone --create-namespace \
  --set controller.host=192.0.2.1 \
  --set lan.multus.ip=192.0.2.50 \
  --set lan.multus.mac=02:00:00:00:00:50
```

The dashboard (`:8088`) has no login. Restrict it with `web.allowedClients` and expose it through
`httpRoute` or a port-forward. Any other setting goes in `env` as `KEYSTONE_*` variables.

The container starts as root to prepare `/data`, then runs PostgreSQL and Keystone as their own
users. It keeps `CHOWN`, `DAC_OVERRIDE`, `FOWNER`, `SETUID`, `SETGID` and `NET_BIND_SERVICE` (the
image's `python3` carries that file capability, and exec fails without it in the bounding set).
