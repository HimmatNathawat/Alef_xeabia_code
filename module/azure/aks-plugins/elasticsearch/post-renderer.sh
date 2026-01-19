#!/bin/sh
# Post-renderer script to fix PodDisruptionBudget API version from policy/v1beta1 to policy/v1
# This is required for Kubernetes 1.33+ compatibility
# Reads from stdin, processes YAML, and writes to stdout

cat /dev/stdin | sed 's|apiVersion: policy/v1beta1|apiVersion: policy/v1|g'

