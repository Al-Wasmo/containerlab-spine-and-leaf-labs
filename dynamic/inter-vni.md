# Inter-VNI Communication (EVPN Symmetric IRB)

This guide matches your lab and explains how to make `VLAN10/VNI1010` talk to `VLAN2/VNI1002`.

## Goal
- Keep L2 separation between VLAN 10 and VLAN 2.
- Allow L3 routing between them (inter-VNI communication).

## Quick Definitions
- Tenant VRF: A dedicated routing table for one tenant/domain (here: `TENANT1`).
- L3 VNI: VXLAN identifier used for routed traffic in the VRF (here: `5000`).
- SVI: VLAN interface on the leaf switch/router (`interface Vlan10`, `interface Vlan2`). Hosts use SVI IP as default gateway.
- Default gateway on hosts: Needed so a host can send traffic to other subnets.

## Step-by-Step

1. Create two L2 VLAN/VNI segments
- VLAN 10 <-> VNI 1010 (existing user segment)
- VLAN 2 <-> VNI 1002 (isolated segment)

In this lab:
- `router3-5` use VLAN10/VNI1010
- `router6` uses VLAN2/VNI1002

2. Put access ports in the right VLAN
- `router3-5`: `eth3/eth4` in VLAN 10
- `router6`: `eth3/eth4` in VLAN 2

3. Create tenant VRF and L3 VNI
- Create `vrf instance TENANT1`
- Enable routing inside VRF: `ip routing vrf TENANT1`
- Add L3 VNI on `Vxlan1`: `vxlan vrf TENANT1 vni 5000`

4. Create SVIs (default gateway interfaces)
- On VLAN10 leafs (`router3-5`):
  - `interface Vlan10`
  - `vrf TENANT1`
  - `ip address virtual 11.0.0.1/24`
- On VLAN2 leaf (`router6`):
  - `interface Vlan2`
  - `vrf TENANT1`
  - `ip address virtual 12.0.0.1/24`

5. Configure host IPs and default gateways
- VLAN10 hosts (`pc1..pc6`): default gateway `11.0.0.1`
- VLAN2 hosts (`pc7..pc8`): default gateway `12.0.0.1`

Without default gateways, hosts can only reach their local subnet.

6. Advertise L2 and L3 EVPN routes in BGP
- L2 EVPN blocks:
  - `router3-5`: `router bgp <as> -> vlan 10` with RD/RT
  - `router6`: `router bgp <as> -> vlan 2` with RD/RT
- L3 EVPN block on all leafs in tenant VRF:
  - `router bgp <as> -> vrf TENANT1`
  - RD + `route-target import/export evpn 5000:5000`
  - `redistribute connected`

7. Validate
- Same VLAN should work (L2): `pc1 -> pc2`
- Cross VLAN should work (L3 inter-VNI): `pc1 -> pc8`
- Show route/MAC/EVPN state on leafs:
  - `show vxlan vni`
  - `show ip route vrf TENANT1`
  - `show bgp evpn summary`

## What changed in this repo
- Updated [configure_lab.yml](/home/t4k1/Main/coding/containerlab/clos/dynamic/configure_lab.yml) to:
  - move `pc7/pc8` to `12.0.0.0/24`
  - add host default gateways
  - keep `router6` off `VLAN10/VNI1010`
  - add `VLAN2/VNI1002` on `router6`
  - add tenant VRF `TENANT1` + L3 VNI `5000`
  - add SVI gateways and EVPN VRF advertisement
