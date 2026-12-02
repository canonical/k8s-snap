#!/bin/bash

sed -i 's/CiliumAgentImageTag = "1.20.0-ck0"/CiliumAgentImageTag = "8b2fda05c432e6e0494ae38993ac24560798c1539f74d7511efe9cdc90eb576b-amd64"/' pkg/k8sd/features/cilium/chart.go
grep -F '8b2fda05c432e6e0494ae38993ac24560798c1539f74d7511efe9cdc90eb576b-amd64' pkg/k8sd/features/cilium/chart.go
