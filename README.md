# microsocks-arm-docker

Static, from-scratch arm64 build of [microsocks](https://github.com/rofl0r/microsocks) for the RouterOS container feature. Single-platform image, no manifest list, no shell, no libc inside.

Image: `ghcr.io/zumoshi/microsocks-arm-docker:arm64`

The upstream commit inside the image is recorded in the `org.opencontainers.image.revision` label.

## RouterOS quick start

Written for an hAP ax2, paths on internal flash since the board has no disk slot.

```
# one-time, needs physical reset-button confirmation
/system/device-mode/update container=yes

# network for the container
/interface/veth add name=veth1 address=172.17.0.2/24 gateway=172.17.0.1
/ip/address/add address=172.17.0.1/24 interface=veth1
/ip/firewall/nat/add chain=srcnat src-address=172.17.0.2/24 out-interface=ether1 action=masquerade
# reach the proxy at <router-ip>:1080 from the LAN
/ip/firewall/nat/add chain=dstnat protocol=tcp dst-port=1080 in-interface=bridge action=dst-nat to-addresses=172.17.0.2

# the container itself
/container/config/set registry-url=https://ghcr.io
/container/add remote-image=zumoshi/microsocks-arm-docker:arm64 interface=veth1 root-dir=containers/microsocks logging=yes start-on-boot=yes
/container/start number=0
```

The container refuses to start if the router has no DNS configured (`/ip/dns`).

## Changing port or enabling auth

The image bakes `-p 1080` into the entrypoint. Override the entrypoint to change anything; all flags are documented in the [upstream README](https://github.com/rofl0r/microsocks).

```
/container/add remote-image=zumoshi/microsocks-arm-docker:arm64 interface=veth1 root-dir=containers/microsocks \
  entrypoint="/microsocks -p 1080 -u someuser -P somepass"
```

Entrypoint and cmd values are not shell-parsed and are space-split only on RouterOS 7.20+.

## Gotchas

- As shipped the proxy is unauthenticated. A SOCKS listener reachable from untrusted networks is an open proxy. Restrict the dst-nat rule to trusted source addresses or use `-u`/`-P`.
- Since RouterOS 7.20 `check-certificate` defaults to yes. If pulls fail: `/certificate/settings/set builtin-trust-anchors=trusted`.
- Container output only reaches the log if the topic is enabled: `/system/logging add topics=container`.
- ghcr.io serves this image publicly, no registry credentials needed.

## Desktop

```
docker run -d -p 1080:1080 ghcr.io/zumoshi/microsocks-arm-docker:arm64
curl --socks5-hostname 127.0.0.1:1080 http://connectivitycheck.gstatic.com/generate_204 -o /dev/null -w '%{http_code}\n'
```
