#!/bin/bash

sed -i 's/CiliumAgentImageTag = "1.19.4-ck1"/CiliumAgentImageTag = "573485ab7567dfce88f48011ca87e09512c93bdfab9ad954e5a62774b8cfc736-amd64"/' pkg/k8sd/features/cilium/chart.go
grep -F '573485ab7567dfce88f48011ca87e09512c93bdfab9ad954e5a62774b8cfc736-amd64' pkg/k8sd/features/cilium/chart.go
