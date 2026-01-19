# Public DNS Zones Configuration for Global Shared
# Manages DNS zones for Alef Education domains
#
# Currently configured for A and CNAME records only.
# Other record types (MX, TXT, CAA, AAAA, PTR, SRV, NS) are available
# in the module but not used. Can be enabled later by adding them to
# the module blocks below.

locals {
  tags = {
    Purpose     = "global-dns-management"
    Owner       = "DevOps Team"
    Build       = "IAC"
    Environment = "Global"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    ModifiedBy  = "Terraform"
    Project     = "Alef Education DNS"
  }
  # NPRD A Records
  nprd_a_records = {
           "bg-airflow" = "10.200.3.5"
           "content-ccl" = "10.200.3.5"
           "content-cheetahs" = "10.200.3.5"
           "content-e2e" = "10.200.3.5"
           "content-jackals" = "10.200.3.5"
           "content-ninjas" = "10.200.3.5"
           "content-pandas" = "10.200.3.5"
           "content-panthers" = "10.200.3.5"
           "content-rc" = "10.200.3.5"
           "content-storks" = "10.200.3.5"
           "content-turtles" = "10.200.3.5"
           "content-unicorns" = "10.200.3.5"
           "content-wolves" = "10.200.3.5"
           # "pusher" moved to CNAME

           # Newly added A records
           "admin-be-jackals" = "10.200.3.5"
           "alef-storybook-jackals" = "10.200.3.5"
           "artifactory-jackals" = "10.200.3.5"
           "assignment-e2e" = "10.200.3.5"
           "assignment-jackals" = "10.200.3.5"
           "ccl-test" = "35.158.95.59"
           "ci" = "20.174.144.185"
           "kafka-topics-ui-jackals" = "10.200.3.5"
           "microsoft-teams-template-jackals" = "10.200.3.5"
           "rabbitmq-jackals" = "10.200.3.5"
           "school-service-jackals" = "10.200.3.5"
           "sis-service-jackals" = "10.200.3.5"
           #"super-admin-jackals" = "10.200.3.5"
           
           # Additional A records from DNS export
           "kafka" = "52.59.234.101"
           "ccl-e2e" = "10.200.3.5"
           "e2e" = "10.200.3.5"
           "login-e2e" = "10.200.3.5"
           "skooner-az" = "10.200.3.5"
           "kafka-ccl-e2e" = "10.205.1.11"
           "kafka-e2e" = "10.205.1.11"
           "*.stingrays.k3d" = "100.64.10.232"
           "*.storks.k3d" = "100.64.10.232"
           "stingrays.k3d" = "100.64.10.232"
           "storks.k3d" = "100.64.43.232"
           "*.turtles.k3d" = "100.64.12.21"
           "turtles.k3d" = "100.64.12.21"
           "*.sharks.k3d" = "100.64.16.32"
           "sharks.k3d" = "100.64.16.32"
           "pandas.k3d" = "100.64.21.228"
           "wolves.k3d" = "100.64.22.98"
           "*.jackals.k3d" = "100.64.3.122"
           "jackals.k3d" = "10.200.3.5"
           "zookeeper-e2e" = "100.64.40.138"
           "kafka-new" = "100.64.0.87"
           "singlestore" = "10.200.3.5"
           "singlestore-db" = "10.200.3.5"
           "*.unicorns.k3d" = "100.64.5.174"
           "unicorns.k3d" = "100.64.5.174"
           "stg-content" = "127.0.0.1"
           "rs" = "172.22.32.143"
           "nprd-content-new" = "18.184.134.227"
           "poc" = "18.185.177.176"
           "db-k8" = "192.168.16.176"
           "ccl-content-e2e" = "192.168.16.78"
           "ccl-content-rc" = "192.168.16.78"
           "ccl-dev2" = "192.168.17.11"
           "alef-base-neo4j" = "192.168.18.198"
           "ccl-tst-content" = "192.168.18.201"
           "test-content" = "192.168.18.212"
           "prod" = "192.168.18.84"
           "prom" = "192.168.18.84"
           "stage-content" = "192.168.19.43"
           "hls-streamer" = "3.120.173.126"
           "httpd" = "3.123.47.170"
           "bg-redshift" = "3.72.95.139"
           
           # Additional RC environment records
         }

  # NPRD CNAME Records
  nprd_cname_records = {
    # Updated AWS CloudFront and ELB records
    "alef-release-content" = "d3dd2vhop7srb0.cloudfront.net"
    "alef-static-content" = "d37zpzpqtka14c.cloudfront.net"
    "assignments" = "d32jeity2l4rvf.cloudfront.net"
    "authoring-audit-trail-frontend" = "d3l7b06zt0hf5n.cloudfront.net"
    "content-new" = "ec2-18-185-60-83.eu-central-1.compute.amazonaws.com"
    "fileservice" = "d33nwmyuoki9gr.cloudfront.net"
    "fileshare" = "d1gtcmm7jdrxl8.cloudfront.net"
    "intermediate-content" = "dt1td0yu6ggmu.cloudfront.net"
    "preprod-content" = "d3qhynqn0jfmxv.cloudfront.net"
    "pusher" = "pusher-webhook-d5f1bada089c43b6.elb.eu-central-1.amazonaws.com"
    "qa-content" = "doxb97osi7dk4.cloudfront.net"
    "tcp2" = "internal-a5416f532add44a108ea9c3c73c42958-1911948287.eu-central-1.elb.amazonaws.com"
    
    "sso-wolves" = "alef-wolves-cd-kplpigjvfclad53l.edge.tenants.eu.auth0.com"
    "assignment-test-0001-001.cache" = "redis-cache-nprd.redis.cache.windows.net"
    "assignment-test-0001-002.cache" = "redis-cache-nprd.redis.cache.windows.net"
    "assignment-test-0001-003.cache" = "redis-cache-nprd.redis.cache.windows.net"
    "assignment-test-0002-001.cache" = "redis-cache-nprd.redis.cache.windows.net"
    "assignment-test-0002-002.cache" = "redis-cache-nprd.redis.cache.windows.net"
    "assignment-test-0002-003.cache" = "redis-cache-nprd.redis.cache.windows.net"
    "assignment-test-0003-001.cache" = "redis-cache-nprd.redis.cache.windows.net"
    "assignment-test-0003-002.cache" = "redis-cache-nprd.redis.cache.windows.net"
    "assignment-test-0003-003.cache" = "redis-cache-nprd.redis.cache.windows.net"
    "ccl-stage" = "ccl-stage-k8.nprd.alefed.com"
    "httpd-1" = "httpd.nprd.alefed.com"
    "shared-s3" = "nprdsaapplication.blob.core.windows.net"
    "kafka-bigdata" = "kafka-new.nprd.alefed.com"
    "kafka-ccl-pandas" = "kafka-new.nprd.alefed.com"
    "kafka-ccl-panthers" = "kafka-new.nprd.alefed.com"
    "kafka-ccl-rc" = "kafka-new.nprd.alefed.com"
    "kafka-ccl-stage" = "kafka-new.nprd.alefed.com"
    "kafka-ccl-storks" = "kafka-new.nprd.alefed.com"
    "kafka-ccl-turtles" = "kafka-new.nprd.alefed.com"
    "kafka-ccl-unicorns" = "kafka-new.nprd.alefed.com"
    "kafka-cheetahs" = "kafka-new.nprd.alefed.com"
    "kafka-jackals" = "kafka-new.nprd.alefed.com"
    "kafka-ninjas" = "kafka-new.nprd.alefed.com"
    "kafka-octopus" = "kafka-new.nprd.alefed.com"
    "kafka-pandas" = "kafka-new.nprd.alefed.com"
    "kafka-panthers" = "kafka-new.nprd.alefed.com"
    "kafka-rc" = "kafka-new.nprd.alefed.com"
    "kafka-sharks" = "kafka-new.nprd.alefed.com"
    "kafka-staging" = "kafka-new.nprd.alefed.com"
    "kafka-storks" = "kafka-new.nprd.alefed.com"
    "kafka-turtles" = "kafka-new.nprd.alefed.com"
    "kafka-unicorns" = "kafka-new.nprd.alefed.com"
    "kafka-wolves" = "kafka-new.nprd.alefed.com"
    "kafka-ccl-stingrays" = "kafka-new.nprd.alefed.com"
    "nprd-mysql" = "nprd-mysql-cluster-upgraded-cluster.cluster-cahcwj8yqu7y.eu-central-1.rds.amazonaws.com"
    "nprd-mysql-cluster.rds" = "nprd-mysql-cluster-upgraded-cluster.cluster-cahcwj8yqu7y.eu-central-1.rds.amazonaws.com"
    "nprd-postgres-cluster.rds" = "nprd-postgres-cluster.cluster-cahcwj8yqu7y.eu-central-1.rds.amazonaws.com"
    "sg-nprdmongocluster-39646.mongod" = "SG-nprdmongocluster-39646.servers.mongodirector.com"
    "sg-nprdmongocluster-39647.mongod" = "SG-nprdmongocluster-39647.servers.mongodirector.com"
    "sg-nprdmongocluster-39648.mongod" = "SG-nprdmongocluster-39648.servers.mongodirector.com"
    "sg-nprdmongocluster-39649.mongod" = "SG-nprdmongocluster-39649.servers.mongodirector.com"
    "sg-nprdmongocluster-39650.mongod" = "SG-nprdmongocluster-39650.servers.mongodirector.com"
    "ecr-poc" = "alefnprdcr.azurecr.io"
    "styleguide" = "s3-website.eu-central-1.amazonaws.com."
    
    # Newly added CNAME records
    "alef-eye" = "internal-k8s-kubesyst-nginxing-49a17ffae7-601471147.eu-central-1.elb.amazonaws.com"
    "ccl-unicorns-external-az" = "fd-global-endpoint-gtesbxhxhva8ewab.a02.azurefd.net"
    "ccl-unicorns-external" = "k8s-kubesyst-nginxing-7bfac9f595-1571185957.eu-central-1.elb.amazonaws.com"
    "kafka-ui-preprod" = "internal-k8s-kubesyst-nginxing-49a17ffae7-601471147.eu-central-1.elb.amazonaws.com"
    "kubecost" = "internal-k8s-kubesyst-nginxing-49a17ffae7-601471147.eu-central-1.elb.amazonaws.com"
    "preprod" = "internal-k8s-kubesyst-nginxing-49a17ffae7-601471147.eu-central-1.elb.amazonaws.com"
    "skooner" = "internal-k8s-kubesyst-nginxing-49a17ffae7-601471147.eu-central-1.elb.amazonaws.com"
    "timesheets-manager" = "internal-k8s-kubesyst-nginxing-49a17ffae7-601471147.eu-central-1.elb.amazonaws.com"
    "unleash-feature-toggle-preprod" = "internal-k8s-kubesyst-nginxing-49a17ffae7-601471147.eu-central-1.elb.amazonaws.com"
    
    # Additional RC environment CNAME records
    # Temporarily disabled due to migration
    #"content-rc" = "internal-content-nprd-int-71094679.eu-central-1.elb.amazonaws.com"
    "kafka-ccl-rc" = "k8s-cclrc-kafkaext-5baf1c379a-b2fc2dead7f4da06.elb.eu-central-1.amazonaws.com"
    "kafka-rc" = "kafka-new.nprd.alefed.com"

    "guardian-management-service-rc" = "dualstack.internal-k8s-kubesyst-nginxing-49a17ffae7-601471147.eu-central-1.elb.amazonaws.com"
    "kafka-ui-ccl-rc" = "dualstack.internal-k8s-kubesyst-nginxing-49a17ffae7-601471147.eu-central-1.elb.amazonaws.com"
    "kafka-ui-rc" = "dualstack.internal-k8s-kubesyst-nginxing-49a17ffae7-601471147.eu-central-1.elb.amazonaws.com"
    "multi-tenant-proxy-rc" = "dualstack.internal-k8s-kubesyst-nginxing-49a17ffae7-601471147.eu-central-1.elb.amazonaws.com"
    "ccl-rc" = "dualstack.k8s-kubesyst-nginxing-7bfac9f595-1571185957.eu-central-1.elb.amazonaws.com"
    "rc" = "dualstack.k8s-kubesyst-nginxing-7bfac9f595-1571185957.eu-central-1.elb.amazonaws.com"
    "alef-base-neo4j-rc" = "internal-307d913f-kubesystem-nginxi-4c50-54841814.eu-central-1.elb.amazonaws.com"
    "alef-knowledge-graph-neo4j-rc" = "internal-307d913f-kubesystem-nginxi-4c50-54841814.eu-central-1.elb.amazonaws.com"
    "unleash-feature-toggle-ccl-rc" = "internal-307d913f-kubesystem-nginxi-4c50-54841814.eu-central-1.elb.amazonaws.com"
    "alef-base-database-rc" = "internal-k8s-kubesyst-nginxing-49a17ffae7-601471147.eu-central-1.elb.amazonaws.com"
    "allure-report-rc" = "internal-k8s-kubesyst-nginxing-49a17ffae7-601471147.eu-central-1.elb.amazonaws.com"
    "assignment-rc" = "internal-k8s-kubesyst-nginxing-49a17ffae7-601471147.eu-central-1.elb.amazonaws.com"
    "auth-emarking-rc" = "internal-k8s-kubesyst-nginxing-49a17ffae7-601471147.eu-central-1.elb.amazonaws.com"
    "auth-rc" = "internal-k8s-kubesyst-nginxing-49a17ffae7-601471147.eu-central-1.elb.amazonaws.com"
    "circleci-dashboard-storks" = "internal-k8s-kubesyst-nginxing-49a17ffae7-601471147.eu-central-1.elb.amazonaws.com"
    "emarking-rc" = "internal-k8s-kubesyst-nginxing-49a17ffae7-601471147.eu-central-1.elb.amazonaws.com"
    "guardian-service-rc" = "internal-k8s-kubesyst-nginxing-49a17ffae7-601471147.eu-central-1.elb.amazonaws.com"
    "kong-dash-rc" = "internal-k8s-kubesyst-nginxing-49a17ffae7-601471147.eu-central-1.elb.amazonaws.com"
    "learning-rc" = "internal-k8s-kubesyst-nginxing-49a17ffae7-601471147.eu-central-1.elb.amazonaws.com"
    "rabbitmq-rc" = "internal-k8s-kubesyst-nginxing-49a17ffae7-601471147.eu-central-1.elb.amazonaws.com"
    "rc-content" = "internal-k8s-kubesyst-nginxing-49a17ffae7-601471147.eu-central-1.elb.amazonaws.com"
    "super-admin-rc" = "internal-k8s-kubesyst-nginxing-49a17ffae7-601471147.eu-central-1.elb.amazonaws.com"
    "unleash-feature-toggle-rc" = "internal-k8s-kubesyst-nginxing-49a17ffae7-601471147.eu-central-1.elb.amazonaws.com"
    "assessment-in-class-game-aggregator-rc" = "k8s-kubesyst-nginxing-7bfac9f595-1571185957.eu-central-1.elb.amazonaws.com"
    "login-rc" = "k8s-kubesyst-nginxing-7bfac9f595-1571185957.eu-central-1.elb.amazonaws.com"

  }

  old_a_records = {
    "k8-jumpbox" = "127.0.0.1"
    "ccl-db"     = "192.168.18.108"
  }

  old_cname_records = {
    "alertmanager-k8"                     = "1f947145-kubesystem-nginxi-8589-126681098.eu-central-1.elb.amazonaws.com"
    "auth-qa"                             = "1f947145-kubesystem-nginxi-8589-126681098.eu-central-1.elb.amazonaws.com"
    "grafana-k8"                          = "1f947145-kubesystem-nginxi-8589-126681098.eu-central-1.elb.amazonaws.com"
    "k8-dash"                             = "1f947145-kubesystem-nginxi-8589-126681098.eu-central-1.elb.amazonaws.com"
    "k8dash"                              = "1f947145-kubesystem-nginxi-8589-126681098.eu-central-1.elb.amazonaws.com"
    "kong-dash-qa"                        = "1f947145-kubesystem-nginxi-8589-126681098.eu-central-1.elb.amazonaws.com"
    "learning-qa"                         = "1f947145-kubesystem-nginxi-8589-126681098.eu-central-1.elb.amazonaws.com"
    "nginx-dash"                          = "1f947145-kubesystem-nginxi-8589-126681098.eu-central-1.elb.amazonaws.com"
    "prom-aiven"                          = "1f947145-kubesystem-nginxi-8589-126681098.eu-central-1.elb.amazonaws.com"
    "prom-qa"                             = "1f947145-kubesystem-nginxi-8589-126681098.eu-central-1.elb.amazonaws.com"
    "prom-sidecar"                        = "1f947145-kubesystem-nginxi-8589-126681098.eu-central-1.elb.amazonaws.com"
    "prometheus-k8"                       = "1f947145-kubesystem-nginxi-8589-126681098.eu-central-1.elb.amazonaws.com"
    "prometheus-sidecar"                  = "1f947145-kubesystem-nginxi-8589-126681098.eu-central-1.elb.amazonaws.com"
    "redis-commander"                     = "1f947145-kubesystem-nginxi-8589-126681098.eu-central-1.elb.amazonaws.com"
    "thanos-sidecar"                      = "1f947145-kubesystem-nginxi-8589-126681098.eu-central-1.elb.amazonaws.com"
    "thanos-storagegateway"               = "1f947145-kubesystem-nginxi-8589-126681098.eu-central-1.elb.amazonaws.com"
    "thanos-ui"                           = "1f947145-kubesystem-nginxi-8589-126681098.eu-central-1.elb.amazonaws.com"
    "thanos"                              = "1f947145-kubesystem-nginxi-8589-126681098.eu-central-1.elb.amazonaws.com"
    "assessment-in-class-game-aggregator-qa" = "a4318c051c8fb43b6b53a281239431df-1380688590.eu-central-1.elb.amazonaws.com"
    "kafka-ui-qa"                         = "a4318c051c8fb43b6b53a281239431df-1380688590.eu-central-1.elb.amazonaws.com"
    "kong-dash-upd"                       = "a4318c051c8fb43b6b53a281239431df-1380688590.eu-central-1.elb.amazonaws.com"
    "mlo-uploader-qa"                     = "a4318c051c8fb43b6b53a281239431df-1380688590.eu-central-1.elb.amazonaws.com"
    "unleash-feature-toggle-qa"           = "a4318c051c8fb43b6b53a281239431df-1380688590.eu-central-1.elb.amazonaws.com"
    "auth"                                = "aed0b6126e9324837adc7d7e47bf693f-1382028214.eu-central-1.elb.amazonaws.com"
    "grafana"                             = "aed0b6126e9324837adc7d7e47bf693f-1382028214.eu-central-1.elb.amazonaws.com"
    "prometheus"                          = "aed0b6126e9324837adc7d7e47bf693f-1382028214.eu-central-1.elb.amazonaws.com"
    "multi-tenant-proxy-qa"               = "dualstack.1f947145-kubesystem-nginxi-8589-126681098.eu-central-1.elb.amazonaws.com"
    "origin"                              = "dualstack.1f947145-kubesystem-nginxi-8589-126681098.eu-central-1.elb.amazonaws.com"
    "sg-qa"                               = "dualstack.f7d57162-cclperf-cclperflb-3522-931050336.eu-central-1.elb.amazonaws.com"
    "linkerd-dashboard-fr"                = "dualstack.internal-k8s-kubesyst-nginxing-d485d781b7-1770207645.eu-central-1.elb.amazonaws.com"
    "skoonerfr"                           = "dualstack.internal-k8s-kubesyst-nginxing-d485d781b7-1770207645.eu-central-1.elb.amazonaws.com"
    "grafana-thanos"                      = "dualstack.internal-k8s-kubesyst-nginxing-ed7bf0cbb6-1705500036.eu-central-1.elb.amazonaws.com"
    "super-admin-perf"                    = "dualstack.internal-k8s-kubesyst-nginxing-ed7bf0cbb6-1705500036.eu-central-1.elb.amazonaws.com"
    "unleash-feature-toggle-ccl-perf"     = "dualstack.internal-k8s-kubesyst-nginxing-ed7bf0cbb6-1705500036.eu-central-1.elb.amazonaws.com"
    "auth-emarking-perf"                  = "internal-k8s-kubesyst-nginxing-ed7bf0cbb6-1705500036.eu-central-1.elb.amazonaws.com"
    "ccl-perf-internal"                   = "internal-k8s-kubesyst-nginxing-ed7bf0cbb6-1705500036.eu-central-1.elb.amazonaws.com"
    "emarking-perf"                       = "internal-k8s-kubesyst-nginxing-ed7bf0cbb6-1705500036.eu-central-1.elb.amazonaws.com"
    "grafana-ccl-perf"                    = "internal-k8s-kubesyst-nginxing-ed7bf0cbb6-1705500036.eu-central-1.elb.amazonaws.com"
    "prom-ccl-perf-eu"                    = "internal-k8s-kubesyst-nginxing-ed7bf0cbb6-1705500036.eu-central-1.elb.amazonaws.com"
    "skooner-ccl-perf"                    = "internal-k8s-kubesyst-nginxing-ed7bf0cbb6-1705500036.eu-central-1.elb.amazonaws.com"
    "login"                               = "dualstack.journey-router-qa-745161891.eu-central-1.elb.amazonaws.com"
    "gs-qa"                               = "dualstack.k8s-guardianalbsg-091ba950c9-1587107949.eu-central-1.elb.amazonaws.com"
    "guardian-management-service-qa"      = "dualstack.k8s-guardianalbsg-091ba950c9-1587107949.eu-central-1.elb.amazonaws.com"
    "guardian-service-qa"                 = "dualstack.k8s-guardianalbsg-091ba950c9-1587107949.eu-central-1.elb.amazonaws.com"
    "grafana-ccl2"                        = "f7d57162-kubesystem-nginxi-4bad-1210910125.eu-central-1.elb.amazonaws.com"
    "alert-qa"                            = "internal-1f947145-kubesystem-nginxi-24dc-1399856136.eu-central-1.elb.amazonaws.com"
    "linkerd-dashboard"                   = "internal-1f947145-kubesystem-nginxi-24dc-1399856136.eu-central-1.elb.amazonaws.com"
    "linkerd-grafana"                     = "internal-1f947145-kubesystem-nginxi-24dc-1399856136.eu-central-1.elb.amazonaws.com"
    "tcp-chaos-spot"                      = "internal-a99fbecc657b741f19b33b62ad8b6738-862291557.eu-central-1.elb.amazonaws.com"
    "tcp-chaos"                           = "internal-aee39c1aac4fe11eaa03d06f6cc45fd8-131034161.eu-central-1.elb.amazonaws.com"
    "tcp"                                 = "internal-aee39c1aac4fe11eaa03d06f6cc45fd8-131034161.eu-central-1.elb.amazonaws.com"
    "grafana-ccl"                         = "internal-f7d57162-kubesystem-nginxi-3dde-2130149157.eu-central-1.elb.amazonaws.com"
    "query-frontend"                      = "internal-f7d57162-kubesystem-nginxi-3dde-2130149157.eu-central-1.elb.amazonaws.com"
    "skill-graph"                         = "internal-f7d57162-kubesystem-nginxi-3dde-2130149157.eu-central-1.elb.amazonaws.com"
    "prom-qa-fr"                          = "internal-k8s-kubesyst-nginxing-5dfdaeb21d-380834741.eu-central-1.elb.amazonaws.com"
    "ccl-perf-fr-sidecar"                 = "internal-k8s-kubesyst-nginxing-b09c2a2353-1644313007.eu-central-1.elb.amazonaws.com"
    "kong-dash-ccl-perf"                  = "internal-k8s-kubesyst-nginxing-b09c2a2353-1644313007.eu-central-1.elb.amazonaws.com"
    "kong-dash-file-service-qa"           = "internal-k8s-kubesyst-nginxing-b09c2a2353-1644313007.eu-central-1.elb.amazonaws.com"
    "linkerd-dashboard-ccl-fr"            = "internal-k8s-kubesyst-nginxing-b09c2a2353-1644313007.eu-central-1.elb.amazonaws.com"
    "prom-ccl-perf-fr"                    = "internal-k8s-kubesyst-nginxing-b09c2a2353-1644313007.eu-central-1.elb.amazonaws.com"
    "queryfe-thanos"                      = "internal-k8s-kubesyst-nginxing-b09c2a2353-1644313007.eu-central-1.elb.amazonaws.com"
    "prom-ccl-pref-fr"                    = "internal-k8s-kubesyst-nginxing-b8fe196272-1403681202.eu-central-1.elb.amazonaws.com"
    "qa-mon-fr-sidecar-0"                 = "internal-k8s-monitori-thanossi-0b9437780b-705048486.eu-central-1.elb.amazonaws.com"
    "qa-mon-fr-sidecar-1"                 = "internal-k8s-monitori-thanossi-0b9437780b-705048486.eu-central-1.elb.amazonaws.com"
    "ccl-perf-fr-sidecar-0"               = "internal-k8s-monitori-thanossi-60585dfc16-961631329.eu-central-1.elb.amazonaws.com"
    "ccl-perf-fr-sidecar-1"               = "internal-k8s-monitori-thanossi-60585dfc16-961631329.eu-central-1.elb.amazonaws.com"
    "ccl-perf-eu-sidecar-0"               = "internal-k8s-monitori-thanossi-cb2911f090-1830711290.eu-central-1.elb.amazonaws.com"
    "ccl-perf-eu-sidecar-1"               = "internal-k8s-monitori-thanossi-cb2911f090-1830711290.eu-central-1.elb.amazonaws.com"
    "qa-sidecar"                          = "k8s-monitori-promethe-44de49b4b8-1110952082.eu-central-1.elb.amazonaws.com"
    "multi-tenant-proxy"                  = "multi-tenant-proxy-qa-2017880691.eu-central-1.elb.amazonaws.com"
    "sso"                                 = "qa-alefed-cd-rgz8ypzl1imoaszu.edge.tenants.eu.auth0.com"
    "redis-qa"                            = "qa-redis-cluster.enxazo.0001.euc1.cache.amazonaws.com"
    "session-store"                       = "qa-session-store.enxazo.0001.euc1.cache.amazonaws.com"
    "kibana"                              = "search-qa-logs-5rfepxrtojfx2fcddxg3osknbq.eu-central-1.es.amazonaws.com"
  }

  int_a_records = {
    "assessment-in-class-game-aggregator-qa" = "172.20.174.73"
    "auth-qa"                                = "172.20.174.73"
    "linkerd-dashboard"                      = "172.20.174.73"
    "prom-qa-int"                            = "172.20.174.73"
    "singlestore-db-qa"                      = "10.42.30.230"
  }

  int_cname_records = {
    "learning-qa"                 = "qa.int.alefed.com"
    "maintenance"                 = "dualstack.k8s-kubesyst-nginxing-b67778881e-707137608.me-central-1.elb.amazonaws.com"
    "skooner-dashboard"           = "dualstack.internal-k8s-kubesyst-nginxing-a407afeeb2-1117316652.me-central-1.elb.amazonaws.com"
    "gatling-dashboard"           = "internal-k8s-kubesyst-nginxing-a407afeeb2-1117316652.me-central-1.elb.amazonaws.com"
    "kafka-ui-qa"                 = "internal-k8s-kubesyst-nginxing-a407afeeb2-1117316652.me-central-1.elb.amazonaws.com"
    "linkerd-dashboard-qa-uae"    = "internal-de2121be-kubesystem-nginxi-d071-1875357382.me-central-1.elb.amazonaws.com"
    "linkerd-dashboard-qa"        = "internal-k8s-kubesyst-nginxing-a407afeeb2-1117316652.me-central-1.elb.amazonaws.com"
    "prom-qa-uae"                 = "de2121be-kubesystem-nginxi-6e7e-888008449.me-central-1.elb.amazonaws.com"
    "qa-int-sidecar-0"            = "internal-k8s-monitori-thanossi-3e02b6c575-414045322.me-central-1.elb.amazonaws.com"
    "qa-int-sidecar-1"            = "internal-k8s-monitori-thanossi-3e02b6c575-414045322.me-central-1.elb.amazonaws.com"
    "qa-int-sidecar"              = "k8s-monitori-promethe-985b8bc0fc-367158680.me-central-1.elb.amazonaws.com"
    "qa-uae-sidecar"              = "internal-k8s-monitori-promethe-17b42a7f97-1255513906.me-central-1.elb.amazonaws.com"
    "skooner-uae.qa"              = "internal-k8s-kubesyst-nginxing-a407afeeb2-2061488874.me-central-1.elb.amazonaws.com"
    "singlestore-studio-qa"       = "internal-k8s-kubesyst-nginxing-a407afeeb2-1117316652.me-central-1.elb.amazonaws.com"
    "skooner-uae"                 = "internal-k8s-kubesyst-nginxing-a407afeeb2-1117316652.me-central-1.elb.amazonaws.com"
    "skooner"                     = "internal-de2121be-kubesystem-nginxi-d071-1875357382.me-central-1.elb.amazonaws.com"
    "unleash-feature-toggle-qa"   = "internal-k8s-kubesyst-nginxing-a407afeeb2-1117316652.me-central-1.elb.amazonaws.com"
  }

  int_additional_cname_records = {
    "content" = "doxb97osi7dk4.cloudfront.net"
    "qa"      = "di1z9kazczzz8.cloudfront.net"
  }

  old_additional_cname_records = {
    "authoring-audit-trail-frontend" = "d2o49loav6n4lx.cloudfront.net"
    "file-service-qa"                = "d1ya0x38vambd6.cloudfront.net"
    "fileservice"                    = "d3joh28djw9aiw.cloudfront.net"
    "assignment"                     = "d3ha3jb05n1lx.cloudfront.net"
    "ccl-perf"                       = "d1ya0x38vambd6.cloudfront.net"
    "content"                        = "doxb97osi7dk4.cloudfront.net"
    "static-content-qa"              = "d33x1azhqm44wf.cloudfront.net"
  }

  # GCC A Records - All records managed by external-dns
  gcc_a_records = {}

  # GCC CNAME Records - All records managed by external-dns
  gcc_cname_records = {}

}

# Data source for global-shared resource group
data "azurerm_resource_group" "global_shared" {
  name = "global-shared"
}

# Parent DNS Zone: alefed.com
module "parent_dns_zone" {
  source = "../../../../module/azure/public-dns"

  dns_zone_name       = "alefed.com"
  resource_group_name = data.azurerm_resource_group.global_shared.name

  # Root domain A records
  a_records = {
    "atlantis-az" = {
      ttl     = 300
      records = ["10.200.3.5"]
    }
  }

  tags = merge(local.tags, {
    Zone   = "Parent"
    Domain = "alefed.com"
  })
}

# Child DNS Zone: nprd.alefed.com
module "child_dns_zone" {
  source = "../../../../module/azure/public-dns"

  dns_zone_name       = "nprd.alefed.com"
  resource_group_name = data.azurerm_resource_group.global_shared.name

  # Non-Production Environment A records
  a_records = merge(
    {},
    # Additional A records for NPRD environment from locals
    {
      for name, ip in local.nprd_a_records : name => {
        ttl     = 300
        records = [ip]
      }
    },
    # Special handling for records with multiple IPs
    {
           "test" = {
             ttl     = 300
             records = ["100.64.11.150", "100.64.17.87", "100.64.45.178", "100.64.9.136"]
           }
           "kafka-jumpbox" = {
             ttl     = 300
             records = ["18.184.87.12", "18.197.30.103"]
           }
         }
  )

  # CNAME Records for non-prod services
  cname_records = merge(
    {
      "jenkins" = {
        ttl    = 300
        record = "jenkins.internal.alefed.com"
      }
      "gitlab" = {
        ttl    = 300
        record = "gitlab.internal.alefed.com"
      }
      "monitoring" = {
        ttl    = 300
        record = "grafana.internal.alefed.com"
      }
    },
    # Additional CNAME records for NPRD environment from locals
    {
      for name, target in local.nprd_cname_records : name => {
        ttl    = 300
        record = target
      }
    }
  )

  tags = merge(local.tags, {
    Environment = "Non-Production"
    Zone        = "Child"
    Domain      = "nprd.alefed.com"
    Purpose     = "Development and Testing"
  })
}

# Legacy DNS Zone: old.alefed.com
module "old_dns_zone" {
  source = "../../../../module/azure/public-dns"

  dns_zone_name       = "old.alefed.com"
  resource_group_name = data.azurerm_resource_group.global_shared.name

  a_records = {
    for name, ip in local.old_a_records : name => {
      ttl     = 300
      records = [ip]
    }
  }

  cname_records = {
    for name, target in merge(local.old_cname_records, local.old_additional_cname_records) : name => {
      ttl    = 300
      record = target
    }
  }

  tags = merge(local.tags, {
    Zone   = "Legacy"
    Domain = "old.alefed.com"
  })
}

# Internal DNS Zone: int.alefed.com
module "int_dns_zone" {
  source = "../../../../module/azure/public-dns"

  dns_zone_name       = "int.alefed.com"
  resource_group_name = data.azurerm_resource_group.global_shared.name

  a_records = {
    for name, ip in local.int_a_records : name => {
      ttl     = 300
      records = [ip]
    }
  }

  cname_records = {
    for name, target in merge(local.int_cname_records, local.int_additional_cname_records) : name => {
      ttl    = 300
      record = target
    }
  }

  tags = merge(local.tags, {
    Zone   = "Internal"
    Domain = "int.alefed.com"
  })
}

# NS Records - Delegation from parent to child zone (modular)
module "nprd_delegation" {
  source = "../../../../module/azure/public-dns-delegation"

  record_name                  = "nprd"
  parent_zone_name             = module.parent_dns_zone.dns_zone_name
  parent_resource_group_name   = data.azurerm_resource_group.global_shared.name
  name_servers                 = module.child_dns_zone.name_servers
  ttl                          = 3600
  tags                         = local.tags

  depends_on = [
    module.parent_dns_zone,
    module.child_dns_zone
  ]
}

locals {
  # Redis low TTL records - No longer needed as all GCC records are managed by external-dns
  redis_low_ttl_records = toset([])
}


# GCC DNS Zone: gcc.alefed.com
module "gcc_dns_zone" {
  source = "../../../../module/azure/public-dns"

  dns_zone_name       = "gcc.alefed.com"
  resource_group_name = data.azurerm_resource_group.global_shared.name

  # Enable SOA records
  # Note: Azure DNS manages SOA records automatically with default values
  # The email format uses dots instead of @ (e.g., admin.example.com = admin@example.com)
  enable_soa_records = true
  soa_email          = "awsdns-hostmaster.amazon.com"

  # A Records (only actual IP addresses)
  a_records = {
    for name, ip in local.gcc_a_records : name => {
      ttl     = 300
      records = [ip]
    }
  }

  # CNAME Records - All records managed by external-dns
  cname_records = {
    for name, target in local.gcc_cname_records : name => {
      ttl    = contains(local.redis_low_ttl_records, name) ? 123 : 300
      record = target
    }
  }

  # Note: NS records are automatically created by Azure DNS
  # The zone will have Azure's nameservers assigned automatically
  # If migrating from AWS Route53, update the parent zone delegation
  # to point to Azure's nameservers (available in module output: name_servers)

  tags = merge(local.tags, {
    Environment = "GCC"
    Zone        = "GCC"
    Domain      = "gcc.alefed.com"
    Purpose     = "GCC Production DNS"
  })
}
