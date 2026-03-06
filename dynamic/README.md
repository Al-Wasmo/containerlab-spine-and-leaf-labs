# Dynamic BGP EVPN VXLAN CLOS Lab

This directory contains the configuration and topology files for a **Dynamic BGP EVPN VXLAN CLOS architecture**. Building upon the static foundation, this lab implements a modern data center fabric using **eBGP as the Underlay** and **BGP EVPN as the Overlay** control plane for dynamic VTEP discovery and MAC/IP reachability.

The use of EVPN eliminates the need for manual VTEP lists (Head-end replication) and provides a scalable, standards-based approach to network virtualization.

## Topology Overview

The lab consists of a 2-Spine / 4-Leaf CLOS topology with 8 PC nodes connected to the Leafs.

- **Spines**: `router1`, `router2` (Arista cEOS)
- **Leafs (VTEPs)**: `router3`, `router4`, `router5`, `router6` (Arista cEOS)
- **Clients**: `pc1` through `pc8` (Linux containers)

### Network Segmentation

1.  **Underlay (L3 - eBGP)**:
    - **P2P Networks**: Standard `/24` subnets (e.g., `11.0.0.0/24`, `21.0.0.0/24`) between Spines and Leafs.
    - **Loopbacks**: Each device has a unique `Loopback0` IP. Leafs use these as VXLAN VTEP sources.
    - **Routing**: **eBGP** is used to advertise Loopback reachability across the fabric.
        - Spines: AS 101, AS 102.
        - Leafs: Unique AS numbers (AS 203 through AS 206).

2.  **Overlay (VXLAN with BGP EVPN)**:
    - **Control Plane**: **BGP EVPN (Address Family EVPN)** is used to exchange MAC and IP information.
    - **VLAN 10**: All PCs are assigned to VLAN 10.
    - **VNI 1010**: VLAN 10 is mapped to VNI 1010.
    - **RD/RT**: Route Distinguishers (e.g., `1.1.1.x:10`) and Route Targets (e.g., `10:1010`) are used to manage EVPN route import/export.
    - **Learning**: Control-plane learning via BGP instead of data-plane flooding.

3.  **Client Subnet**:
    - All 8 PCs are in the same logical L2 subnet: `11.0.0.0/24`.

## Ansible Configuration Breakdown

The `configure_lab.yml` playbook performs an end-to-end automated setup of the fabric:

1.  **Configure All PCs**: Sets basic IPv4 connectivity on Linux containers.
2.  **Configure Leaf Loopbacks**: Provisions VTEP source interfaces.
3.  **VLAN & Layer 2 Setup**: Creates VLAN 10 and assigns client-facing ports.
4.  **VXLAN Interface**: Enables `Vxlan1` and binds it to Loopback0 and VNI 1010.
5.  **Multi-Agent Routing**: Enables the `multi-agent` protocol model on Arista EOS, which is required for EVPN operation.
6.  **Underlay BGP**:
    - Configures eBGP peering between Leafs and Spines.
    - Advertises Loopback0 interfaces into the Underlay.
7.  **Overlay BGP EVPN**:
    - Activates the `evpn` address family on all BGP neighbors.
    - Configures Extended Community sending (required for attributes like Route Targets).
    - Sets up RD/RT and redistribution for VLAN 10.
8.  **ECMP Optimization**: Enables multi-pathing (4 paths on Spines, 2 on Leafs) to utilize all available links in the CLOS topology.
