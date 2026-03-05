#!/bin/sh

set -eux

ansible-playbook -i clab-arista-ansible-lab/ansible-inventory.yml configure_lab.yml  