#!/bin/sh

set -eux

ansible-playbook -i clab-arista-ansible-lab/ansible-inventory.yml configure_lab.yml  
# ansible-playbook -i clab-arista-ansible-lab/ansible-inventory.yml cache_lab.yml  
# ansible-playbook -i clab-arista-ansible-lab/ansible-inventory.yml configure_lab_second_vni.yml  
