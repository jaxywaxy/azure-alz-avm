targetScope = 'subscription'

@description('Location for platform resources')
param location string = 'australiaeast'

@description('Prefix for platform resource groups')
param prefix string = 'rg'

@description('Root management group prefix')
param mgPrefix string = 'mg'

var rgIdentityName     = '${prefix}-identity'
var rgConnectivityName = '${prefix}-connectivity'
var rgManagementName   = '${prefix}-management'
var rgSecurityName     = '${prefix}-security'

var mgPlatformName     = '${mgPrefix}-platform'
var mgLandingZonesName = '${mgPrefix}-landingzones'

module mg './mg.bicep' = {
  name: 'mg-deployment'
  scope: tenant()
  params: {
    prefix: mgPrefix
  }
}

module policy './policy.bicep' = {
  name: 'policy-deployment'
  scope: managementGroup(mgPlatformName)
  params: {
    tagName: 'env'
    tagValue: 'platform'
  }
}

resource rgIdentity 'Microsoft.Resources/resourceGroups@2021-04-01' = {
  name: rgIdentityName
  location: location
  tags: {
    env: 'platform'
    role: 'identity'
  }
}

resource rgConnectivity 'Microsoft.Resources/resourceGroups@2021-04-01' = {
  name: rgConnectivityName
  location: location
  tags: {
    env: 'platform'
    role: 'connectivity'
  }
}

resource rgManagement 'Microsoft.Resources/resourceGroups@2021-04-01' = {
  name: rgManagementName
  location: location
  tags: {
    env: 'platform'
    role: 'management'
  }
}

resource rgSecurity 'Microsoft.Resources/resourceGroups@2021-04-01' = {
  name: rgSecurityName
  location: location
  tags: {
    env: 'platform'
    role: 'security'
  }
}

// Hub VNet using published AVM module
module hubVnet 'br/public:avm/res/network/virtual-network:0.9.0' = {
  name: 'hub-vnet'
  params: {
    name: 'vnet-hub'
    location: location
    resourceGroupName: rgConnectivityName
    addressPrefixes: [
      '10.0.0.0/16'
    ]
    subnets: [
      {
        name: 'AzureFirewallSubnet'
        addressPrefix: '10.0.1.0/24'
      }
      {
        name: 'AzureBastionSubnet'
        addressPrefix: '10.0.2.0/24'
      }
    ]
  }
}

// Example native management resources (no AVM dependency)
resource law 'Microsoft.OperationalInsights/workspaces@2022-10-01' = {
  name: 'law-platform'
  location: location
  scope: rgManagement
  properties: {
    sku: {
      name: 'PerGB2018'
    }
    retentionInDays: 30
  }
}

resource uai 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' = {
  name: 'uai-platform'
  location: location
  scope: rgIdentity
}
