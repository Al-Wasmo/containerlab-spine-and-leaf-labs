# Static VXLAN CLOS Lab

This directory contains the configuration and topology files for a **Static VXLAN CLOS architecture**. The goal of this lab is to demonstrate a functional Layer 2 overlay (VXLAN) over a Layer 3 underlay using static routing (static flooding).

This lab serves as a foundation that will be expanded later to integrate more advanced underlay protocols and dynamic control planes like BGP EVPN or MP-BGP EVPN.

## Topology Overview

The lab consists of a 2-Spine / 4-Leaf CLOS topology with 8 PC nodes connected to the Leafs.

- **Spines**: `router1`, `router2` (Arista cEOS)
- **Leafs (VTEPs)**: `router3`, `router4`, `router5`, `router6` (Arista cEOS)
- **Clients**: `pc1` through `pc8` (Linux containers)

### Network Segmentation

1.  **Underlay (L3)**:
    - **P2P Networks**: Each Spine is connected to each Leaf via dedicated `/24` subnets.
        - Spine 1 (`router1`) uses subnets: `11.0.0.0/24`, `21.0.0.0/24`, `31.0.0.0/24`, `41.0.0.0/24`.
        - Spine 2 (`router2`) uses subnets: `12.0.0.0/24`, `22.0.0.0/24`, `32.0.0.0/24`, `42.0.0.0/24`.
    - **Loopbacks**: Each Leaf (VTEP) has a unique Loopback0 IP (`1.1.1.3` to `1.1.1.6`) used as the VXLAN source interface.
    - **Routing**: Static routes are configured on both Spines and Leafs to ensure full reachability between all Loopback0 interfaces and P2P networks.

2.  **Overlay (VXLAN)**:
    - **VLAN 10**: All PCs are assigned to VLAN 10.
    - **VNI 1010**: VLAN 10 is mapped to VNI 1010 across the entire fabric.
    - **Flooding**: Uses **Static VTEP List** (Head-end replication) for BUM (Broadcast, Unknown Unicast, Multicast) traffic. This means each VTEP is manually configured with the IP addresses of all other VTEPs.

3.  **Client Subnet**:
    - All 8 PCs are in the same logical L2 subnet: `11.0.0.0/24`.
    - `pc1`: `11.0.0.3/24`
    - `pc2`: `11.0.0.4/24`
    - ...
    - `pc8`: `11.0.0.10/24`

## Ansible Configuration Breakdown

The `configure_lab.yml` playbook is divided into several sections, each responsible for a specific part of the network setup:

1.  **Configure All PCs**: Sets the IPv4 addresses on the Linux containers (`eth1`) to enable client-side connectivity.
2.  **Configure Leaf Loopbacks**: Assigns unique `/32` IP addresses to `Loopback0` on all Leaf switches. These act as the VTEP source interfaces.
3.  **Create VLAN 10**: Provisions `VLAN 10` on the Leafs and assigns the client-facing ports (`eth3`, `eth4`) to this VLAN.
4.  **Configure VXLAN & Static Flooding**: 
    - Sets `Vxlan1` as the tunnel interface.
    - Binds `VLAN 10` to `VNI 1010`.
    - Manually defines the list of remote VTEP IPs for BUM traffic (Head-end replication).
5.  **Enable Leaf L3 Interfaces**: Converts Leaf interfaces `eth1` and `eth2` to Layer 3 mode and assigns underlay IP addresses.
6.  **Enable Spine L3 Interfaces**: Converts Spine interfaces `eth1` through `eth4` to Layer 3 mode and assigns corresponding underlay IP addresses.
7.  **Leaf Static Routes**: Configures static routes on the Leafs to reach the Spine subnets and other Leaf Loopbacks.
8.  **Spine Static Routes**: Configures static routes on the Spines to reach all Leaf Loopbacks via the correct physical links.



